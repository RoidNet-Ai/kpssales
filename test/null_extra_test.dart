import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kpssales/app.dart';
import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/features/home/home_page.dart';
import 'package:kpssales/features/quiz/quiz_page.dart';

/// The grey screen he hit: the quiz route was built with no extra, the builder
/// cast null to QuizConfig and threw before the page painted. The route must now
/// redirect to the subject list instead of throwing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> boot() async {
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'attempts': <String, int>{},
        'correct': <String, int>{},
        'missedStreak': <String, int>{},
        'bookmarks': <String>[],
        'exams': <dynamic>[],
        'daily': <String, int>{},
        'themeCode': 'system',
        'dailyGoal': 20,
        'localeCode': 'tr',
        'onboarded': true,
        'track': 'sie',
        'disclaimerAccepted': true,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    return container;
  }

  testWidgets('/quiz with no extra lands on home instead of throwing', (
    tester,
  ) async {
    final container = await boot();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KpssAlesApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    container.read(routerProvider).go('/quiz');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull, reason: 'no exception on /quiz');
    expect(find.byType(QuizPage), findsNothing, reason: 'quiz page not built');
    expect(find.byType(HomePage), findsOneWidget, reason: 'home is shown');
    expect(find.byType(Text).evaluate(), isNotEmpty, reason: 'frame paints');
  });

  testWidgets('/results with no extra lands on home instead of throwing', (
    tester,
  ) async {
    final container = await boot();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KpssAlesApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    container.read(routerProvider).go('/results');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull, reason: 'no exception on /results');
    expect(find.byType(HomePage), findsOneWidget, reason: 'home is shown');
  });
}
