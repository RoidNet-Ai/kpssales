# KPSS ALES Deneme ve Soru: store visuals and AI prompts

Model stack: Nano Banana (Google Flow) for stills. Language of on-image text: Turkish. The app UI must come only from the real renders in `store/screenshots` (running app, see tools/screenshots/README.md). The old test goldens are not used. The model may only place the real image inside a device frame and add headline text. It must not redraw, restyle or invent UI. No rating stars, no "best" claims, no badges, no pass-rate or score claims.

## Inputs to prepare
- [ ] `Screenshot_01.png` to `Screenshot_05.png`: real renders from store/screenshots (home, quiz answered, explanation, exam, stats), status bar and navigation bar already absent.
- [ ] `Ref_Icon.png`: the app icon (assets/icon/icon.png).

## Brand tokens
```yaml
app_name: KPSS ALES Deneme ve Soru 2027
category: Education
device_type: phone
target_keywords: [kpss deneme, kpss soru, kpss net hesaplama, kpss tarih, ales deneme]
background_color: "#0F2A4A"
accent_color: "#F5B301"
text_color: "#FFFFFF"
headline_font: "Poppins ExtraBold"
text_language: tr
include_human: false
```
(Confirm the two colors against the app theme before generating; they are placeholders if the theme differs.)

## Screenshot prompt template (phone 1080x1920)
Attach: the matching `Screenshot_0N.png` as the only UI reference.
```text
Create a 1080x1920 portrait app store screenshot. Solid dark navy background (#0F2A4A) with a soft vignette. Place the attached screenshot unchanged, pixel-accurate, inside a neutral modern bezel-less phone frame: 70% of canvas height, top edge 17% from the top, centered. Do not redraw, crop, restyle or add any UI. Above the phone, a headline in Poppins ExtraBold, white, centered: "{HEADLINE}". Below the headline, one pill button (accent #F5B301, dark text) containing: "{KEYWORD}". No stars, no ratings, no badges, no logos other than the app icon if attached. No text on the phone other than what is in the attached screenshot.
```

| N | Headline | Keyword pill |
|---|---|---|
| 1 | Konu konu soru çöz | kpss soru |
| 2 | Anında açıklama | kpss soru çözme |
| 3 | Her sorunun açıklaması | kpss konuları |
| 4 | Süreli deneme, net hesabı | kpss deneme |
| 5 | Zayıf konunu gör | kpss net hesaplama |

Headlines are 2 to 4 words by the skill's rule; check the exact on-image text after generation, because image models misspell Turkish letters (ç, ğ, ı, ö, ş, ü).

## Feature graphic (1024x500)
Attach: `Screenshot_04.png` (exam) and `Ref_Icon.png`.
```text
Create a 1024x500 Google Play feature graphic. Left 40%: title "KPSS ALES Deneme ve Soru 2027" in bold white Poppins ExtraBold on dark navy, tagline "Soru, deneme, hata defteri" below it. Right 60%: the attached screenshot unchanged inside a neutral phone frame, slightly angled, with soft shadow, plus 3 simple floating shapes (a check mark, a clock, a notebook) with light motion blur. No stars, ratings, badges or claims. Use the attached icon only as the small brand mark.
```

## Not included
The skill's 30-second video trilogy asks for a staged crisis, explosion and a five-star end card. That conflicts with the rule against fake ratings and invented content, and it does not suit a study app, so it is left out.
