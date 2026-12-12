# App Store App Privacy — decision record (2026-12-12)

Source of truth for the App Store Connect App Privacy answers. The answers
are entered in App Store Connect (no API); this file and
`ios/Runner/PrivacyInfo.xcprivacy` record exactly what to declare.

## Data used to track you

- Identifiers → Device ID (IDFA via Google AdMob, only after ATT consent).
  Purpose: Third-Party Advertising. Any purchase removes all ads.

## Data linked to you

- None. The app has no account; RevenueCat uses an anonymous ID and
  progress stays on the device.

## Data not linked to you

| Data type | Purpose |
|---|---|
| Identifiers → Device ID (Firebase/AdMob) | Third-Party Advertising, Analytics |
| Usage Data → Product Interaction (Firebase Analytics) | Analytics |
| Diagnostics → Crash Data (Firebase Crashlytics) | App Functionality |
| Purchases → Purchase History (RevenueCat) | App Functionality |
| User Content → Other User Content (feedback, only if the user sends it) | App Functionality |

Privacy policy URL: https://roidnet.com/links/app-privacy.html?utm_source=kpssales
