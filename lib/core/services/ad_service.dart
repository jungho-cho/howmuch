import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class AdService {
  static const String _counterKey = 'interstitial_search_count';

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  static BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: ApiConstants.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    );
  }

  static Future<void> maybeShowInterstitial() async {
    final prefs = await SharedPreferences.getInstance();
    int count = (prefs.getInt(_counterKey) ?? 0) + 1;
    await prefs.setInt(_counterKey, count);

    if (count % ApiConstants.interstitialEvery == 0) {
      await _loadAndShowInterstitial();
    }
  }

  static Future<void> _loadAndShowInterstitial() async {
    InterstitialAd? ad;
    await InterstitialAd.load(
      adUnitId: ApiConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (loadedAd) {
          ad = loadedAd;
          ad!.show();
        },
        onAdFailedToLoad: (error) {
          // Silently fail - ads are non-critical
        },
      ),
    );
  }
}
