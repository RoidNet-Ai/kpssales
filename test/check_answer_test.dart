import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kpssales/core/models/question.dart';
import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/core/theme/app_theme.dart';
import 'package:kpssales/features/quiz/quiz_page.dart';
import 'package:kpssales/features/quiz/session.dart';

/// The exact tap that turned the screen grey on his phone: open a subject's
/// question page in Turkish, pick an option, press Kontrol et.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Question q(int i) => Question(
    id: 'q$i',
    categoryId: 'turkce',
    question: 'Soru $i?',
    choices: const ['A', 'B', 'C', 'D', 'E'],
    answerIndex: 2,
    explanation: 'Açıklama $i.',
    source: 'ÖSYM',
  );

  testWidgets('Kontrol et paints the explanation in Turkish', (tester) async {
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
          locale: const Locale('tr'),
          supportedLocales: const [Locale('tr'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: QuizPage(
            config: QuizConfig(
              title: 'Türkçe',
              questions: [for (var i = 0; i < 5; i++) q(i)],
              mode: QuizMode.practice,
              categoryId: 'turkce',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: 'quiz opened');

    await tester.tap(find.text('C').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull, reason: 'option picked');

    final check = find.text('Kontrol et');
    expect(check, findsOneWidget, reason: 'Kontrol et button');
    await tester.tap(check);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull, reason: 'after Kontrol et');
    await tester.pumpAndSettle(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull, reason: 'settled');
    expect(
      find.text('Açıklama 0.'),
      findsOneWidget,
      reason: 'explanation visible',
    );
    expect(find.byType(Text).evaluate(), isNotEmpty);
  });
}
