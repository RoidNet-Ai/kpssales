# KPSS ALES Deneme ve Soru (com.roidnet.kpssales)

KPSS (Genel Yetenek, Genel Kültür) and ALES preparation for Turkish users. Flutter, offline-first, Turkish.

- Topic banks: Türkçe, Matematik, Tarih, Coğrafya, Vatandaşlık, ALES Sayısal, ALES Sözel, each with study notes.
- Timed denemeler: GY, GK, ALES, mixed and per topic. Net score (doğru - yanlış/4).
- Hata defteri (missed questions), saved questions, and a spaced-repetition queue (1, 3, 7, 14, 30 day boxes).
- All questions are original, written for this app. No ÖSYM papers are copied.
- Keys by dart-define only: RC_ANDROID_KEY, ADMOB_BANNER_ANDROID, ADMOB_BANNER_IOS.
- CI: GitHub Actions (debug APK on push).

## Store products (create in Play Console, App Store Connect and RevenueCat)
Product ids end with: `pro_weekly`, `pro_monthly`, `pro_yearly` (auto-renewing subscriptions) and `pro_lifetime` (one-time purchase). Entitlement id: `pro`. Nothing is created or published from this repo.

## RevenueCat keys
Public RevenueCat SDK keys (not secrets) are in `revenuecat.dart_defines.json`. Build with `flutter build ... --dart-define-from-file=revenuecat.dart_defines.json`; the code reads `RC_IOS_KEY` / `RC_ANDROID_KEY` via `String.fromEnvironment`. For CI, pass the same two values as dart-defines.
