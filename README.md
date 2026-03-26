# RealPrice

Korean used-goods price comparison app. Upload a screenshot from 당근마켓 or 번개장터, and the app extracts the product name via OCR/AI, then compares it against new product prices on Naver Shopping and Coupang.

## Setup

### 1. Firebase Functions backend

```bash
cd functions
cp .env.example .env
# Fill in your API keys in .env
npm install
firebase deploy --only functions
```

Required environment variables:

| Variable | Description |
|---|---|
| `ANTHROPIC_API_KEY` | Claude API key for Vision OCR fallback |
| `NAVER_CLIENT_ID` | Naver Developers app Client ID |
| `NAVER_CLIENT_SECRET` | Naver Developers app Client Secret |
| `COUPANG_ACCESS_KEY` | Coupang Partners API access key (optional) |
| `COUPANG_SECRET_KEY` | Coupang Partners API secret key (optional) |

Get Naver API credentials at: https://developers.naver.com/apps/#/register
Enable the **검색** API permission.

### 2. Flutter app configuration

Update `lib/core/constants/api_constants.dart`:

```dart
static const String backendBaseUrl =
    'https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/api';
```

Replace with your actual Firebase Functions URL after deployment.

### 3. Android setup

Add to `android/app/src/main/AndroidManifest.xml` inside `<application>`:

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-YOUR_ADMOB_APP_ID"/>
```

### 4. iOS setup

Add to `ios/Runner/Info.plist`:

```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-YOUR_ADMOB_APP_ID</string>
<key>NSCameraUsageDescription</key>
<string>상품 사진을 촬영하기 위해 카메라 접근이 필요해요</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>갤러리에서 상품 사진을 선택하기 위해 접근이 필요해요</string>
```

### 5. Run the app

```bash
flutter pub get
flutter run
```

## Architecture

- **State management**: Riverpod (NotifierProvider)
- **HTTP**: Dio with retry interceptor
- **OCR**: ML Kit Text Recognition (on-device) → Claude Vision fallback
- **Backend**: Firebase Functions (Node.js/Express)
- **Ads**: Google Mobile Ads (banner + interstitial every 3 searches)
- **Price sources**: Naver Shopping API + Coupang Partners API

## Verdict logic

| Ratio (used / new min) | Verdict |
|---|---|
| < 0.5 (< 50%) | 💚 저렴해요 |
| 0.5 – 0.8 (50–80%) | 🟡 적정해요 |
| > 0.8 (> 80%) | 🔴 비싸요 |
