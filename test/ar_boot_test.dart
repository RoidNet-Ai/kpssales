import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kpssales/app.dart';
import 'package:kpssales/core/state/app_state.dart';

/// Boots the real app widget in Arabic from a cold start, the way a phone does
/// on first launch. If any string lookup or count form throws while the first
/// screen builds, this fails with that exception instead of a grey screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots to a real frame in Arabic', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const MaterialApp(
        locale: Locale('ar'),
        supportedLocales: [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: KpssAlesApp(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);
    // A cold install lands on onboarding through the router redirect; the point
    // is that it renders text, not an empty frame.
    debugPrint('widgets: ${tester.allWidgets.length} '
        'texts: ${find.byType(Text).evaluate().length}');
    expect(tester.allWidgets.length, greaterThan(5));
    expect(find.byType(Text).evaluate(), isNotEmpty);
  });
}
