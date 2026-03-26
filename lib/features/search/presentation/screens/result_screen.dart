import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../application/search_notifier.dart';
import '../../data/models/price_result.dart';
import '../widgets/verdict_badge.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/services/ad_service.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  BannerAd? _bannerAd;
  bool _bannerAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = AdService.createBannerAd()
      ..load().then((_) {
        if (mounted) {
          setState(() => _bannerAdLoaded = true);
        }
      });
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchNotifierProvider);
    final result = state.result;

    if (result == null) {
      return const Scaffold(
        body: Center(child: Text('결과를 불러올 수 없어요')),
      );
    }

    final usedPrice = state.usedPrice ?? result.minPrice;
    final verdict = result.calcVerdict(usedPrice);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VerdictBadge(
                    verdict: verdict,
                    usedPrice: usedPrice,
                    newMinPrice: result.minPrice,
                    isPartial: result.isPartial,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildPriceRangeCard(result),
                        const SizedBox(height: 20),
                        _buildItemsList(result),
                        const SizedBox(height: 20),
                        _buildShareButton(state, result, usedPrice),
                        const SizedBox(height: 12),
                        _buildResetButton(context),
                        const SizedBox(height: 8),
                        Text(
                          PriceFormatter.timeAgo(result.fetchedAt),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_bannerAdLoaded && _bannerAd != null)
            SafeArea(
              child: SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPriceRangeCard(PriceResult result) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '새 상품 가격 범위',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('최저', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                    PriceFormatter.format(result.minPrice),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B6CA8),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('~', style: TextStyle(fontSize: 20, color: Colors.grey)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('최고', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                    PriceFormatter.format(result.maxPrice),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(PriceResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '판매처',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ...result.items.map((item) => _buildItemTile(item)),
      ],
    );
  }

  Widget _buildItemTile(PriceItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: item.imageUrl != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl!,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _sourceBadge(item.source),
                ),
              )
            : _sourceBadge(item.source),
        title: Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            PriceFormatter.format(item.price),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B6CA8),
            ),
          ),
        ),
        trailing: ElevatedButton(
          onPressed: () => _launchUrl(item.affiliateUrl),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
          child: const Text('구매하기', style: TextStyle(fontSize: 12)),
        ),
      ),
    );
  }

  Widget _sourceBadge(String source) {
    final isNaver = source == 'naver';
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: isNaver ? const Color(0xFF03C75A) : const Color(0xFFE8252E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          isNaver ? 'N' : 'C',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildShareButton(SearchState state, PriceResult result, int usedPrice) {
    return OutlinedButton.icon(
      onPressed: () => _share(state, result, usedPrice),
      icon: const Icon(Icons.share, size: 18),
      label: const Text('이 시세 공유하기'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: const BorderSide(color: Color(0xFF1B6CA8)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildResetButton(BuildContext context) {
    return TextButton(
      onPressed: () {
        ref.read(searchNotifierProvider.notifier).reset();
        Navigator.popUntil(context, (route) => route.isFirst);
      },
      child: const Text(
        '다시 검색',
        style: TextStyle(color: Colors.grey, fontSize: 15),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('링크를 열 수 없어요')),
        );
      }
    }
  }

  void _share(SearchState state, PriceResult result, int usedPrice) {
    final usedFormatted = PriceFormatter.format(usedPrice);
    final newFormatted = PriceFormatter.format(result.minPrice);
    final percent = ((usedPrice / result.minPrice) * 100).round();
    final text =
        '중고 $usedFormatted → 새상품 최저 $newFormatted ($percent% 수준) - RealPrice';

    // Simple share via clipboard snackbar (share_plus not included; use clipboard)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        action: SnackBarAction(
          label: '닫기',
          onPressed: () {},
        ),
      ),
    );
  }
}
