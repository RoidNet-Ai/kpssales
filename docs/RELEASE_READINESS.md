# Release readiness (Nov 30 2026)

Checked locally, nothing published or submitted.

| Check | Result |
|---|---|
| flutter analyze | no issues |
| flutter test (all) | pass, except test/screenshot_test.dart which is a golden generator and passes with --update-goldens |
| Questions | 24,649 total: 2,148 hand-written/sourced (MEB material, own wording), 22,501 template-generated (Matematik 11,487, ALES Sayısal 11,014), all tagged `generated` and shown separately on the home card |
| Answer slots (A-E) | rebalanced; every file is now 19.5-21.2% per slot (was slot 2 at 30%). 54 questions with "hepsi / yukarıdakilerin" style choices keep their order |
| Longest-answer bias | 8.3% of questions have the longest choice as the answer (limit 45%) |
| Choices | 0 questions without 5 unique choices, 0 without a source, 0 duplicate ids |
| Random correctness sample | 30 hand-written items read against their cited MEB/Anayasa/MGM source line: no error found. Not a full audit |
| Store text | "all questions original" claims removed (store, fastlane, in-app about); no ad-free or pass claims; generated-question share stated |
| Arabic UI | present (strings, RTL test). Not reviewed by a native speaker (the app says so). Test renders show boxes for Arabic only because the test machine lacks the font |
| Performance (desktop VM, not a phone) | parse of all 24,649 questions 198 ms; one search over all questions 51 ms; largest file 4.3 MB |
| Icon | 1024x1024, KPSS ALES, readable at 256 px |
| Screenshots | 5 real renders, 1170x2532, regenerated from the current build. Data shown is seeded demo progress |

## Only the user can do
- Create the app records in Google Play Console and App Store Connect (APIs cannot), add the roidnet-ci service account.
- Provide AdMob app/unit IDs; Play data safety, content rating, content rights forms.
- Signing keys/secrets for the release build; run the signed build.
- Approve publishing and review submission.
- Test on a real phone: cold start, search, Arabic layout.
