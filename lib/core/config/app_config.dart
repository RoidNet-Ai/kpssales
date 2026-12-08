/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.kpssales';
  static const String packageSuffix = 'kpssales';
  static const String appName = 'KPSS ALES Deneme';
  static const String storeTitle = 'KPSS ALES Deneme ve Soru 2027';
  static const String developerName = 'RoidNet';

  /// Free tier: full mock exams per day. Applies only when billing is
  /// configured (RevenueCat keys passed at build time).
  static const int freeMocksPerDay = 1;

  /// Practice answers a free user can check per day. Pro is unlimited.
  static const int freePracticePerDay = 25;

  /// Banner ads only show when AdMob unit ids were passed at build time
  /// (see core/ads/ad_config.dart). Without ids the app shows no ads.
  static const bool iapEnabled = true;

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String whatsapp =
      'https://wa.me/963933025098?utm_source=$packageSuffix';
  /// Legal pages. Passed at build time (`--dart-define=PRIVACY_URL=...`,
  /// `--dart-define=TERMS_URL=...`); when empty the in-app text is shown.
  static const String _privacyRaw = String.fromEnvironment('PRIVACY_URL');
  static const String _termsRaw = String.fromEnvironment('TERMS_URL');
  static String get privacyUrl => _withUtm(_privacyRaw);
  static String get termsUrl => _withUtm(_termsRaw);

  static String _withUtm(String url) => url.isEmpty
      ? ''
      : '$url${url.contains('?') ? '&' : '?'}utm_source=$packageSuffix';

  /// App Store page; set once the iOS listing exists.
  static const String appStoreUrl = '';

  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Exams. Practice exams are original and not identical to the real
  // exam's length, so the time is a pace guide (72 seconds per question).
  /// Score at or above this share counts as "above your goal" in results.
  /// It is a study target, not a prediction of any real exam outcome.
  static const double targetScore = 0.7;
  static const int examTimePerQuestionSec = 72;

  // Daily goal options (questions/day)
  static const List<int> dailyGoalOptions = [10, 20, 30];
  static const int defaultDailyGoal = 20;

  /// Spaced repetition intervals in days, by Leitner box (0..4).
  static const List<int> reviewIntervalsDays = [1, 3, 7, 14, 30];
}
