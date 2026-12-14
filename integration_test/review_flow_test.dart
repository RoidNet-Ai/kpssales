// Drives the typical user flow for the App Review screen recording:
// launch -> onboarding -> disclaimer -> (first paywall) -> home/sections ->
// free question -> locked/paid rows -> paywall -> settings.
// Robust by design: every step waits for its target, taps by visible text,
// and retries the disclaimer/paywall dismissals that previously stalled the
// recording on the disclaimer screen.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kpssales/main.dart' as app;

Future<void> _pause(WidgetTester tester, int seconds) async {
  await Future<void>.delayed(Duration(seconds: seconds));
  await tester.pump();
}

Future<bool> _waitFor(
  WidgetTester tester,
  Finder finder, {
  int seconds = 20,
}) async {
  for (var i = 0; i < seconds * 2; i++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (finder.evaluate().isNotEmpty) return true;
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  return finder.evaluate().isNotEmpty;
}

Future<bool> _tap(WidgetTester tester, Finder finder) async {
  if (!await _waitFor(tester, finder, seconds: 10)) return false;
  try {
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(finder.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 800));
    return true;
  } catch (_) {
    return false;
  }
}

Finder _anyText(List<String> texts) {
  return find.byWidgetPredicate(
    (w) => w is Text && w.data != null && texts.contains(w.data),
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app review typical flow', (tester) async {
    await app.main();
    await _pause(tester, 4);

    // Onboarding: three Continue steps, then Build my plan.
    for (var i = 0; i < 3; i++) {
      await _tap(tester, _anyText(['Continue', 'Devam', 'متابعة']));
      await _pause(tester, 2);
    }
    await _tap(
      tester,
      _anyText(['Build my plan', 'Planımı oluştur', 'أنشئ خطتي']),
    );
    await _pause(tester, 2);

    // Disclaimer: retry until the accept button is gone (home reached).
    for (var i = 0; i < 6; i++) {
      final accept = _anyText(['I understand', 'Anladım', 'فهمت']);
      if (accept.evaluate().isEmpty) break;
      await _tap(tester, accept);
      await _pause(tester, 2);
    }

    // First paywall (and its welcome-offer variant) may follow onboarding:
    // show it, scroll the plans, then close it. Twice at most.
    for (var i = 0; i < 2; i++) {
      if (!await _waitFor(tester, find.byIcon(Icons.close), seconds: 6)) {
        break;
      }
      await _pause(tester, 3);
      if (find.byType(Scrollable).evaluate().isNotEmpty) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 800));
      }
      await _pause(tester, 3);
      await _tap(tester, find.byIcon(Icons.close));
      await _pause(tester, 2);
    }

    // Home/sections: scroll through the section banks (free/paid rows with
    // lock icons are visible here), then back to the top.
    await _waitFor(tester, find.byIcon(Icons.play_arrow_rounded));
    await _pause(tester, 2);
    if (find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 800));
      await _pause(tester, 3);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
      await tester.pump(const Duration(milliseconds: 800));
      await _pause(tester, 2);
    }

    // Free question: hero Continue opens practice; answer one option so the
    // explanation shows.
    await _tap(tester, find.byIcon(Icons.play_arrow_rounded));
    await _pause(tester, 4);
    // Answer the first option by position (option cards are InkWells whose
    // index varies with app-bar actions, so index-based taps miss).
    final size = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.tapAt(Offset(size.width / 2, size.height * 0.58));
    await tester.pump(const Duration(milliseconds: 800));
    await _pause(tester, 4);
    // Back to home.
    if (find.byIcon(Icons.arrow_back).evaluate().isNotEmpty) {
      await _tap(tester, find.byIcon(Icons.arrow_back));
    } else {
      await tester.pageBack();
    }
    await _pause(tester, 2);
    // Leaving a quiz asks to confirm ending the session.
    await _tap(
      tester,
      _anyText(['End session', 'Oturumu bitir', 'أنهِ الجلسة']),
    );
    await _pause(tester, 3);

    // Locked/paid content: Practice tab shows bank rows with lock counts and
    // the rewarded-unlock row; then Settings -> Go Pro opens the paywall.
    await _tap(tester, find.byIcon(Icons.school_outlined));
    await _pause(tester, 3);
    if (find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 800));
      await _pause(tester, 3);
    }
    await _tap(tester, find.byIcon(Icons.settings_outlined));
    await _pause(tester, 3);
    await _tap(
      tester,
      _anyText(['Go Pro', "Pro'ya geç", 'الترقية إلى \u2066Pro\u2069']),
    );
    await _pause(tester, 4);
    if (find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await tester.pump(const Duration(milliseconds: 800));
      await _pause(tester, 4);
    }
  });
}
