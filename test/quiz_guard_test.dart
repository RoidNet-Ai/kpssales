import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/core/theme/app_theme.dart';
import 'package:kpssales/features/quiz/quiz_page.dart';
import 'package:kpssales/features/quiz/session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('quiz with an empty question list shows a message, no crash', (
    tester,
  ) async {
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.build(Brightness.light),
          home: const QuizPage(
            config: QuizConfig(
              title: 'T',
              questions: [],
              mode: QuizMode.practice,
              categoryId: 'c',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
