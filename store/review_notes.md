# App Review notes (App Store Connect)

Source of truth for the notes sent with every iOS submission. Applied by
`.github/workflows/asc_review_notes.yml` (tools/ios/asc_review_notes.py),
which reads this file, strips this header, and PATCHes the version's
appStoreReviewDetails. Keep under Apple's 4000-character notes limit.

---

KPSS & ALES Practice Tests is an exam-preparation app for the Turkish KPSS and ALES public-service/academic entrance exams. It contains 24,648 practice questions in 7 sections (Turkish, mathematics, history, geography, citizenship, ALES verbal, ALES quantitative), with timed mock exams, flashcards and search. Audience: adult exam candidates (18+). UI languages: Turkish, English, Arabic.

HOW TO ACCESS FEATURES: No account, login or registration is needed; all functionality is open immediately on first launch. Free tier: 35% of each section's questions, capped at 100 open questions per section (623 free questions in total), plus 25 practice answers per day and 1 full mock exam per day. Locked questions are visibly marked with a lock and tapping one opens the Pro paywall. Free users can optionally watch a rewarded ad to unlock 10 more questions in a section.

PAID CONTENT: The paywall is reachable from any locked question or the Pro entry point in the app. Please use a sandbox account to purchase; every product below unlocks the same Pro entitlement: the full 24,648-question bank, unlimited practice and mock exams, and removal of all ads.
- pro_weekly, pro_monthly, pro_yearly: auto-renewable subscriptions (weekly/monthly/yearly Pro).
- pro_yrdisc: discounted yearly auto-renewable subscription, shown as a welcome offer.
- pro_lifetime: one-time purchase, lifetime Pro.
- pro_lifetime_discount: discounted one-time purchase, lifetime Pro, shown as a welcome offer.

EXTERNAL SERVICES: Google AdMob (banner/interstitial/app-open/rewarded/native ads for free users only; UMP consent form and App Tracking Transparency prompt are shown before ad personalization), Firebase/Firestore (read-only remote configuration; no user account or user-generated content), RevenueCat (subscription purchase validation and entitlement).

REGIONAL DIFFERENCES: None. The same content and features are available in all regions; only store prices are localized. No region-locked content, no gambling, no user-generated content, no account deletion flow because there are no accounts.
