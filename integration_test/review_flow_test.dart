// Drives the typical user flow for the App Review screen recording.
// Run on an iOS simulator while `xcrun simctl io booted recordVideo` records:
// launch -> onboarding -> home/sections -> free questions -> locked paid ->
// paywall -> settings. Tolerant by design: missing optional elements are
// skipped so the recording always completes at a natural pace.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kpssales/main.dart' as app;

Future<void> _pause(WidgetTester tester, int seconds) async {
  await tester.pump(Duration(seconds: seconds));
  await Future<void>.delayed(Duration(seconds: seconds));
}

Future<bool> _tapFirst(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) return false;
  try {
    await tester.ensureVisible(finder.first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(finder.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 800));
    return true;
  } catch (_) {
    return false;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app review typical flow', (tester) async {
    await app.main();
    await _pause(tester, 5);

    // Onboarding: advance through the steps with the primary button.
    for (var i = 0; i < 5; i++) {
      final done = find.text('Build my plan').evaluate().isNotEmpty ||
          find.text('Planımı oluştur').evaluate().isNotEmpty ||
          find.text('أنشئ خطتي').evaluate().isNotEmpty;
      if (!await _tapFirst(tester, find.byType(FilledButton))) break;
      await _pause(tester, 2);
      if (done) break;
    }
    await _pause(tester, 4);

    // Home/sections: scroll to show the sections.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await _pause(tester, 3);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 500));
    await _pause(tester, 2);

    // Open practice/topics and answer free questions if reachable.
    await _tapFirst(tester, find.byIcon(Icons.play_arrow));
    await _pause(tester, 3);

    // Locked paid content -> paywall.
    if (!await _tapFirst(tester, find.byIcon(Icons.lock))) {
      await _tapFirst(tester, find.byIcon(Icons.workspace_premium));
    }
    await _pause(tester, 5);
    if (find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await _pause(tester, 4);
    }

    // Back, then settings.
    await _tapFirst(tester, find.byIcon(Icons.close));
    await _pause(tester, 2);
    await _tapFirst(tester, find.byIcon(Icons.settings));
    await _pause(tester, 4);
  });
}
