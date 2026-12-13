# App Review notes (App Store Connect)

Source of truth for the notes sent with every iOS submission. Applied by
`.github/workflows/asc_review_notes.yml` (tools/ios/asc_review_notes.py),
which reads this file, strips this header, and PATCHes the version's
appStoreReviewDetails. Keep under Apple's 4000-character notes limit.
Answers Apple's Guideline 2.1 seven points explicitly.

---

1. SCREEN RECORDING: A screen recording captured on a physical/simulated device is attached to our Resolution Center reply. It begins with launching the app and shows the typical flow at natural pace: onboarding, home/sections, free questions, a locked paid question, the paywall with all purchase options, and settings.

2. PURPOSE, AUDIENCE, VALUE: KPSS & ALES Practice Tests is an exam-preparation app for the Turkish KPSS (public-service personnel selection) and ALES (academic entrance) exams. It contains 24,648 practice questions in 7 sections (Turkish, mathematics, history, geography, citizenship, ALES verbal, ALES quantitative), timed mock exams, flashcards and search. Target audience: adult exam candidates (18+). Problem solved/value: candidates otherwise juggle scattered PDF question banks; the app gives one structured bank with per-section practice, timed mocks, progress tracking and daily limits, in Turkish, English and Arabic.

3. SETUP AND ACCESS: No account, login, registration or demo account is needed; all functionality is open immediately on first launch after a short onboarding (exam choice, target date, daily goal). Free tier: 35% of each section's questions, capped at 100 open questions per section (623 free questions total), plus 25 practice answers per day and 1 full mock exam per day. Locked questions are visibly marked with a lock; tapping one opens the Pro paywall. Free users can optionally watch a rewarded ad to unlock 10 more questions in a section.

4. EXTERNAL SERVICES: Google AdMob (banner/interstitial/app-open/rewarded/native ads, free users only; UMP consent and the App Tracking Transparency prompt appear before ad personalization), Firebase/Firestore (read-only remote configuration and crash reporting; no user account, no user-generated content), RevenueCat (subscription purchase validation and entitlement management). No other external data services.

5. REGIONAL DIFFERENCES: None. The same content, features and free/paid structure are available in every region; only App Store prices are localized. No region-locked content or functionality.

6. REGULATED / PROTECTED MATERIAL: None. This is educational exam-preparation content from our own original question bank written for KPSS/ALES syllabus topics. It contains no protected third-party material, no official exam papers reproduced under copyright, and the app does not operate in a regulated industry (no finance, health, gambling or government services).

7. IN-APP PURCHASES: The paywall is reachable from any locked question or the Pro entry point. Please use a sandbox account. Every product unlocks the same Pro entitlement: the full 24,648-question bank, unlimited practice and mock exams, and removal of all ads.
- pro_weekly / pro_monthly / pro_yearly: auto-renewable subscriptions (weekly/monthly/yearly Pro).
- pro_yrdisc: discounted yearly auto-renewable subscription shown as a welcome offer.
- pro_lifetime: one-time purchase, lifetime Pro.
- pro_lifetime_discount: discounted one-time purchase, lifetime Pro, shown as a welcome offer.
