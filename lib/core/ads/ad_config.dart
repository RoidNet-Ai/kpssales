import 'package:flutter/foundation.dart';

/// AdMob IDs. Production banner unit ids are passed at build time
/// (`--dart-define=ADMOB_BANNER_ANDROID=...` and `ADMOB_BANNER_IOS=...`).
/// Without them release builds show no ads. Debug and profile builds always
/// use Google's official test ids, so development never counts as real
/// impressions. Only the banner format is used.
class AdConfig {
  AdConfig._();

  // Google's public test banner unit IDs.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';

  static const String _prodBannerAndroid =
      String.fromEnvironment('ADMOB_BANNER_ANDROID');
  static const String _prodBannerIos =
      String.fromEnvironment('ADMOB_BANNER_IOS');

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  /// Banner unit id for this build, or empty when ads are off.
  static String get bannerUnitId => kReleaseMode
      ? (_ios ? _prodBannerIos : _prodBannerAndroid)
      : (_ios ? _testBannerIos : _testBannerAndroid);

  static bool get enabled => bannerUnitId.isNotEmpty;
}
