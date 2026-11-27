# Store screenshots from the running app

Real renders of the Flutter web build in headless Chrome (390x844 dp at 3x = 1170x2532), no status bar or navigation bar, seeded demo progress (not a real user's data).
Build: `flutter create --platforms=web .` in a scratch copy, then `flutter build web --release`.
Serve `build/web` on port 8099 and run `node flow.js '<steps>'` (needs puppeteer-core and google-chrome). Steps are `[name, x, y]` taps or `[name, x, y, x2, y2]` drags in dp. The files in store/screenshots were made this way.
