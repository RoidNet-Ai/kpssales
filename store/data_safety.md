# Google Play Data Safety — decision record (2026-12-12)

Source of truth for the Play Console Data Safety form. The form itself is
filled in Play Console (the API cannot submit it); this file records exactly
what to declare so the form, the privacy policy and the code agree.

## What the app actually does

- No account, no sign-in. Progress, settings and unlocks stay on the device
  (SharedPreferences).
- Google AdMob ads (banner, interstitial, app open, rewarded, native) with
  UMP consent. AdMob receives the advertising ID, IP address and ad
  interaction data. Any purchase removes all ads.
- Firebase Analytics + Crashlytics (shared RoidNet project): app interaction
  events, device identifiers, crash logs/diagnostics.
- Firestore: only user-initiated feedback/suggestion submissions from
  Settings, plus a read of the remote `config/app_control` update document.
- RevenueCat: purchase history and an anonymous app user ID for entitlement
  checks.
- Local notifications only (daily reminder); nothing leaves the device.
- No location, contacts, photos, microphone, health or financial data
  (payments are handled by Google Play).

## Declare in Play Console

Collected and shared (third parties: Google AdMob, Firebase, RevenueCat):

| Data type | Collected | Shared | Purpose |
|---|---|---|---|
| Device or other IDs (advertising ID, Firebase IDs) | Yes | Yes | Advertising or marketing, Analytics, App functionality |
| App interactions | Yes | Yes | Analytics, Advertising or marketing |
| Crash logs / Diagnostics | Yes | Yes | App functionality (stability) |
| Purchase history | Yes | Yes (RevenueCat) | App functionality |
| User IDs (RevenueCat anonymous ID) | Yes | Yes | App functionality |
| Other user-generated content (feedback text, only if the user sends it) | Yes | No | App functionality |

- Data is encrypted in transit: Yes.
- Users can request deletion: progress is on-device (uninstall / clear data);
  feedback can be deleted on request via info@roidnet.com.
- No data collected for tracking across apps beyond AdMob advertising as
  declared above; no sale of personal data.

Privacy policy URL: https://roidnet.com/links/app-privacy.html?utm_source=kpssales
