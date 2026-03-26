class ApiConstants {
  // Backend proxy URL - replace with your Firebase Functions URL
  static const String backendBaseUrl =
      'https://YOUR_REGION-YOUR_PROJECT.cloudfunctions.net/api';

  // AdMob IDs (test IDs for development)
  static const String admobAppId =
      'ca-app-pub-3940256099942544~3347511713'; // test
  static const String bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // test
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712'; // test

  static const int interstitialEvery = 3; // show interstitial every N searches
}
