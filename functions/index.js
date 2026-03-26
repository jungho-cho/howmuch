const express = require('express');
const cors = require('cors');
const axios = require('axios');

const app = express();
app.use(cors({ origin: true }));
app.use(express.json({ limit: '10mb' }));

// ── Rate limiting ──────────────────────────────────────────────────────────
const rateLimitMap = new Map(); // ip → { count, resetAt }
const RATE_LIMIT = 10;
const RATE_WINDOW_MS = 60 * 1000;

function rateLimit(req, res, next) {
  const ip = req.ip || req.headers['x-forwarded-for'] || 'unknown';
  const now = Date.now();
  const entry = rateLimitMap.get(ip);

  if (!entry || now > entry.resetAt) {
    rateLimitMap.set(ip, { count: 1, resetAt: now + RATE_WINDOW_MS });
    return next();
  }
  if (entry.count >= RATE_LIMIT) {
    return res.status(429).json({ error: '요청이 너무 많아요. 잠시 후 다시 시도해주세요.' });
  }
  entry.count++;
  return next();
}

// ── Cache ──────────────────────────────────────────────────────────────────
const cache = new Map(); // key → { data, expiresAt }
const CACHE_TTL_MS = 6 * 60 * 60 * 1000; // 6 hours

function normalizeQuery(query) {
  return query.toLowerCase().replace(/\s+/g, '');
}

function getCache(key) {
  const entry = cache.get(key);
  if (!entry) return null;
  if (Date.now() > entry.expiresAt) {
    cache.delete(key);
    return null;
  }
  return entry.data;
}

function setCache(key, data) {
  cache.set(key, { data, expiresAt: Date.now() + CACHE_TTL_MS });
}

// ── POST /ocr ──────────────────────────────────────────────────────────────
app.post('/ocr', rateLimit, async (req, res) => {
  const { image } = req.body;
  if (!image) {
    return res.status(400).json({ error: '이미지가 없어요.' });
  }

  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    return res.status(500).json({ error: 'API 키가 설정되지 않았어요.' });
  }

  try {
    const response = await axios.post(
      'https://api.anthropic.com/v1/messages',
      {
        model: 'claude-3-haiku-20240307',
        max_tokens: 256,
        messages: [
          {
            role: 'user',
            content: [
              {
                type: 'image',
                source: {
                  type: 'base64',
                  media_type: 'image/jpeg',
                  data: image,
                },
              },
              {
                type: 'text',
                text: '이 이미지는 중고거래 플랫폼의 상품 목록 스크린샷입니다. 상품명만 추출해서 JSON으로 응답해주세요. 형식: {"productName": "상품명"}. 상품명을 찾을 수 없으면 {"productName": null}.',
              },
            ],
          },
        ],
      },
      {
        headers: {
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
          'content-type': 'application/json',
        },
        timeout: 15000,
      }
    );

    const text = response.data.content[0].text;
    let productName = null;
    try {
      const jsonMatch = text.match(/\{.*\}/s);
      if (jsonMatch) {
        const parsed = JSON.parse(jsonMatch[0]);
        productName = parsed.productName || null;
      }
    } catch (_) {
      // Could not parse JSON from response
    }

    const confidence = productName ? 0.85 : 0.1;
    return res.json({ productName, confidence });
  } catch (err) {
    console.error('OCR error:', err.message);
    return res.status(500).json({ error: 'AI 분석에 실패했어요.' });
  }
});

// ── POST /search ───────────────────────────────────────────────────────────
app.post('/search', rateLimit, async (req, res) => {
  const { query } = req.body;
  if (!query || !query.trim()) {
    return res.status(400).json({ error: '검색어가 없어요.' });
  }

  const cacheKey = normalizeQuery(query);
  const cached = getCache(cacheKey);
  if (cached) {
    return res.json(cached);
  }

  const naverClientId = process.env.NAVER_CLIENT_ID;
  const naverClientSecret = process.env.NAVER_CLIENT_SECRET;

  if (!naverClientId || !naverClientSecret) {
    return res.status(500).json({ error: 'Naver API 키가 설정되지 않았어요.' });
  }

  try {
    // Naver Shopping search
    const naverResponse = await axios.get(
      'https://openapi.naver.com/v1/search/shop.json',
      {
        params: { query: query.trim(), display: 10, sort: 'sim' },
        headers: {
          'X-Naver-Client-Id': naverClientId,
          'X-Naver-Client-Secret': naverClientSecret,
        },
        timeout: 8000,
      }
    );

    const naverItems = naverResponse.data.items || [];
    const items = naverItems
      .filter((item) => item.lprice && parseInt(item.lprice) > 0)
      .map((item) => ({
        title: item.title.replace(/<[^>]*>/g, ''), // strip HTML tags
        price: parseInt(item.lprice),
        affiliateUrl: item.link,
        source: 'naver',
        imageUrl: item.image || null,
      }));

    if (items.length === 0) {
      return res.status(404).json({ error: '가격 정보를 찾을 수 없어요.' });
    }

    const prices = items.map((i) => i.price);
    const minPrice = Math.min(...prices);
    const maxPrice = Math.max(...prices);

    // Try Coupang if credentials available
    let source = 'naver';
    let isPartial = false;
    const coupangAccessKey = process.env.COUPANG_ACCESS_KEY;
    const coupangSecretKey = process.env.COUPANG_SECRET_KEY;

    if (coupangAccessKey && coupangSecretKey) {
      try {
        const coupangItems = await searchCoupang(query.trim(), coupangAccessKey, coupangSecretKey);
        if (coupangItems.length > 0) {
          items.push(...coupangItems);
          source = 'both';
        } else {
          isPartial = true;
        }
      } catch (_) {
        isPartial = true;
      }
    } else {
      isPartial = true;
    }

    const result = {
      minPrice,
      maxPrice,
      source,
      isPartial,
      items: items.slice(0, 10),
      fetchedAt: new Date().toISOString(),
    };

    setCache(cacheKey, result);
    return res.json(result);
  } catch (err) {
    console.error('Search error:', err.message);
    if (err.response && err.response.status === 429) {
      return res.status(429).json({ error: 'API 요청 한도를 초과했어요.' });
    }
    return res.status(500).json({ error: '가격 검색에 실패했어요.' });
  }
});

async function searchCoupang(query, accessKey, secretKey) {
  // Coupang Partners API - HMAC-SHA256 auth
  const crypto = require('crypto');
  const method = 'GET';
  const path = '/v2/providers/affiliate_open_api/apis/openapi/v1/products/search';
  const datetime = new Date().toISOString().replace(/[:-]/g, '').slice(0, 15) + 'Z';
  const queryString = `keyword=${encodeURIComponent(query)}&limit=5`;
  const message = `${datetime}\n${method}\n${path}\n${queryString}`;
  const hmac = crypto.createHmac('sha256', secretKey).update(message).digest('hex');
  const authorization = `CEA algorithm=HmacSHA256, access-key=${accessKey}, signed-date=${datetime}, signature=${hmac}`;

  const response = await axios.get(
    `https://api-gateway.coupang.com${path}?${queryString}`,
    {
      headers: { Authorization: authorization },
      timeout: 8000,
    }
  );

  const data = response.data;
  if (!data.data || !data.data.productData) return [];

  return data.data.productData.map((p) => ({
    title: p.productName,
    price: p.productPrice,
    affiliateUrl: p.productUrl,
    source: 'coupang',
    imageUrl: p.productImage || null,
  }));
}

// ── Health check ───────────────────────────────────────────────────────────
app.get('/health', (req, res) => res.json({ status: 'ok' }));

// Export for Firebase Functions
const functions = require('firebase-functions');
exports.api = functions.https.onRequest(app);
