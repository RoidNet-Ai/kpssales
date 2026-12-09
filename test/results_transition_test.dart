import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kpssales/app.dart';
import 'package:kpssales/core/models/question.dart';
import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/features/quiz/session.dart';

/// The path a phone takes when the last Next is tapped: /quiz -> /results, then
/// the result paywall 1.8 s later. A grey screen on the device means something
/// in that chain threw while building, so this test walks the whole chain in
/// Arabic and fails on any exception or on a frame with no text.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Question q(int i) => Question(
        id: 'q$i',
        categoryId: 'c',
        question: 'Soru $i?',
        choices: const ['A', 'B', 'C', 'D'],
        answerIndex: 0,
        explanation: 'Because.',
        source: 'test',
      );

  testWidgets('results and the result paywall paint in Arabic', (tester) async {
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
        'localeCode': 'ar',
        'onboarded': true,
        'track': 'sie',
        'disclaimerAccepted': true,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KpssAlesApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final config = QuizConfig(
      title: 'Deneme',
      questions: [q(0), q(1), q(2)],
      mode: QuizMode.practice,
      categoryId: 'c',
    );
    container.read(routerProvider).go('/quiz', extra: config);
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'quiz screen');

    final outcome = QuizOutcome(
      config: config,
      answers: {0: 0, 1: 1, 2: 2},
      secondsUsed: 42,
    );
    container.read(routerProvider).pushReplacement('/results', extra: outcome);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: 'results build');
    expect(find.byType(Text).evaluate(), isNotEmpty, reason: 'results text');

    // The result paywall fires 1.8 s later; past that the frame must still paint.
    await tester.pump(const Duration(milliseconds: 2200));
    expect(tester.takeException(), isNull, reason: 'after paywall push');
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull, reason: 'paywall settled');
    expect(find.byType(Text).evaluate(), isNotEmpty, reason: 'paywall text');
  });
}
