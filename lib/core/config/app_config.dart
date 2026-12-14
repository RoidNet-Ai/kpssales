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

  /// Legal pages. The privacy page URL is fixed; the terms page can be
  /// passed at build time (`--dart-define=TERMS_URL=...`), and when empty
  /// the in-app text is shown.
  static String get privacyUrl =>
      _withUtm('https://roidnet.com/links/app-privacy.html');
  static const String _termsRaw = String.fromEnvironment('TERMS_URL');
  static String get termsUrl => _withUtm(_termsRaw);

  static String _withUtm(String url) => url.isEmpty
      ? ''
      : '$url${url.contains('?') ? '&' : '?'}utm_source=$packageSuffix';

  /// App Store Connect app id (verified via asc_publish dry-run 2026-12-12).
  static const String appStoreId = '6844226315';

  /// App Store page.
  static const String appStoreUrl =
      'https://apps.apple.com/app/id$appStoreId?utm_source=$packageSuffix';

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

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String whatsappNumber = '+963933025098';
  static const String contactPhone = '+963 933 025 098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final waName = appName;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($waName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($waName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
