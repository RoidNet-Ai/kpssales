// Screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/*.png and are uploaded by CI.
// NOT part of the default test run (goldens are generated, not compared).
// The tag is what makes `flutter test --exclude-tags screenshots` skip it, so
// CI never compares against goldens that are not in git.

@Tags(['screenshots'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:kpssales/core/l10n/strings.dart';
import 'package:kpssales/features/exam/exam_page.dart';
import 'package:kpssales/features/home/home_page.dart';
import 'package:kpssales/features/quiz/quiz_page.dart';
import 'package:kpssales/features/quiz/session.dart';
import 'package:kpssales/features/stats/stats_page.dart';
import 'package:kpssales/features/practice/practice_page.dart';
import 'package:kpssales/features/review/review_page.dart';
import 'package:kpssales/features/search/search_page.dart';
import 'package:kpssales/core/data/question_repository.dart';
import 'package:kpssales/core/state/app_state.dart';
import 'package:kpssales/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lang = String.fromEnvironment('SHOT_LANG', defaultValue: 'tr');
final _dir = _lang == 'tr' ? 'screenshots' : 'screenshots/$_lang';

/// Frames this run wrote. Printed at the end, so a run that drew one
/// language or stopped halfway cannot read as a complete set.
var _frames = 0;

Future<void> _loadFonts() async {
  // Fonts bundled with the Flutter SDK, so renders are valid offline.
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> bytes(String n) async =>
      File('$dir/$n').readAsBytesSync().buffer.asByteData();
  final inter = FontLoader('Inter')
    ..addFont(
      Future.value(
        File('assets/fonts/Inter.ttf').readAsBytesSync().buffer.asByteData(),
      ),
    );
  await inter.load();
  Future<ByteData> f(String p) async =>
      File(p).readAsBytesSync().buffer.asByteData();
  final pts = FontLoader('PT Serif')
    ..addFont(f('assets/fonts/ptserif/PTSerif-Regular.ttf'))
    ..addFont(f('assets/fonts/ptserif/PTSerif-Bold.ttf'));
  await pts.load();
  final alm = FontLoader('Almarai')
    ..addFont(f('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(f('assets/fonts/almarai/Almarai-Bold.ttf'));
  await alm.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(bytes('MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs, {
  Brightness brightness = Brightness.light,
}) async {
  // Phone logical size (390x844 dp) at 3x so store-frame text reads
  // like a real phone, not a tablet.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(brightness),
        // These are the Turkish store screenshots. The test platform reports an
        // English locale, which is now a real app language, so the locale is
        // pinned here rather than left to the host machine.
        locale: Locale(_lang),
        supportedLocales: const [Locale('tr'), Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  // Asset loading is real async IO; give it time before settling.
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await tester.pumpAndSettle();
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 2)));
  await tester.pumpAndSettle();
}

Future<void> _snap(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs,
  String name, {
  Brightness brightness = Brightness.light,
}) async {
  await _pumpScreen(tester, child, prefs, brightness: brightness);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_dir/$name.png'),
  );
  _frames++;
}

/// What a string looks like once the app has rendered it. A Latin run inside an
/// RTL paragraph is wrapped in U+2066..U+2069 by the app's isolateRun, so the
/// rendered string is not the bank string and find.text cannot match it. Strip
/// the isolates and compare the words; an index tap would pass today and take
/// the wrong tile the first time the list reorders.
String _stripIsolates(String s) =>
    s.replaceAll(RegExp('[\u2066-\u2069\u200e\u200f]'), '');

Finder _text(String text) => find.byWidgetPredicate(
  (w) => w is Text && _stripIsolates(w.data ?? '') == text,
  description: 'text "$text"',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Eleven frames at software-renderer speed do not fit the ten-minute default:
  // the CI run was killed at exactly 10:00 with the first frame still not
  // written, while the harness's own sleeps account for only 55 seconds of it.
  testWidgets(
    'generate store screenshots',
    timeout: const Timeout(Duration(minutes: 25)),
    (tester) async {
      await _loadFonts();
      await _loadDeclaredFonts();
      // Seed realistic progress so the home screenshot shows a live app.
      final today = DateTime.now().toIso8601String().substring(0, 10);
      // The exam in the history row was taken on a past date, so it carries one.
      const examTaken = '2026-12-18';
      // The exam below says 42 of 50, and the app writes an attempt for every
      // question an exam asked before it writes the result. So 50 questions are
      // answered and 42 are right, spread across every section with the misses
      // where a learner would have them rather than in one block.
      final repo = QuestionRepository(debugShuffleSeed: 42);
      // runAsync, or the bank never loads: rootBundle reads real async, and a
      // widget test's own clock does not advance it, so the await below never
      // returns and the test hangs before the first frame. That is what killed
      // three CI dispatches at 25 minutes apiece with zero frames written.
      final bank = (await tester.runAsync(() => repo.allQuestions()))!;
      const attemptsPerSection = [8, 8, 8, 7, 7, 6, 6];
      // 34 of 50 correct: a weighted 68%, where a returning learner a
      // few days in actually sits. The previous [7, 8, 7, 6, 6, 5, 3]
      // scored 84%, and a demo that reads as near-perfect is a claim
      // about the app that the app does not make. Keep it in the
      // sixties or seventies; do not tune it upward.
      const rightPerSection = [6, 6, 5, 5, 5, 4, 3];
      final demoAttempts = <String, int>{};
      final demoCorrect = <String, int>{};
      final demoMissed = <String, int>{};
      final catIds = <String>[];
      for (final q in bank) {
        if (!catIds.contains(q.categoryId)) catIds.add(q.categoryId);
      }
      for (var c = 0; c < catIds.length; c++) {
        final qs = bank.where((q) => q.categoryId == catIds[c]).toList();
        final take = c < attemptsPerSection.length ? attemptsPerSection[c] : 6;
        final right = c < rightPerSection.length ? rightPerSection[c] : 4;
        for (var i = 0; i < take && i < qs.length; i++) {
          demoAttempts[qs[i].id] = 1;
          if (i < right) {
            demoCorrect[qs[i].id] = 1;
          } else {
            demoMissed[qs[i].id] = 0;
          }
        }
      }
      SharedPreferences.setMockInitialValues({
        'progress_v1': jsonEncode({
          'attempts': demoAttempts,
          'correct': demoCorrect,
          'missedStreak': demoMissed,
          'bookmarks': <String>[],
          'exams': <dynamic>[
            {
              'categoryId': 'mixed',
              'correct': 42,
              'total': 50,
              'passed': true,
              'secondsUsed': 1500,
              'dateIso': examTaken,
            },
          ],
          'daily': {today: 14},
          'themeCode': 'system',
          'dailyGoal': 20,
          'onboarded': true,
          'targetExam': 'lisans',
          'disclaimerAccepted': true,
          'lastCategory': 'matematik',
        }),
      });
      final prefs = await SharedPreferences.getInstance();

      await _snap(tester, const HomePage(), prefs, '01_home');

      final general = await repo.questionsFor('matematik');
      final qs = general.take(5).toList();
      final quiz = QuizConfig(
        title: 'Matematik',
        questions: qs,
        mode: QuizMode.practice,
        categoryId: 'matematik',
      );

      // Answered state: pick a wrong choice, check, green/red + explanation.
      await _pumpScreen(tester, QuizPage(config: quiz), prefs);
      final q = qs.first;
      final wrong = (q.answerIndex + 1) % q.choices.length;
      await tester.tap(_text(q.choices[wrong]));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_dir/02_quiz_answered.png'),
      );
      _frames++;

      // Second quiz: a Tarih question answered wrong (explanation + source).
      //
      // The Arabic set does not carry this frame. The chrome is Arabic and the
      // explanation underneath is Turkish, because the question bank is Turkish:
      // an Arabic listing that leads with a Turkish paragraph reads as a
      // half-translated app, while a question screen with Arabic chrome reads as
      // an exam app for a Turkish exam, which is what this is. The gap it hides -
      // an Arabic reader gets Arabic navigation and Turkish explanations - is
      // recorded rather than papered over.
      if (_lang != 'ar') {
        final tq = (await repo.questionsFor('tarih')).take(5).toList();
        final tquiz = QuizConfig(
          title: 'Tarih',
          questions: tq,
          mode: QuizMode.practice,
          categoryId: 'tarih',
        );
        await tester.pumpWidget(const SizedBox());
        await _pumpScreen(tester, QuizPage(config: tquiz), prefs);
        // The session skips already-attempted ids, so answer the question that
        // is actually on screen.
        final shown = tq.firstWhere(
          (x) => _text(x.question).evaluate().isNotEmpty,
        );
        await tester.tap(_text(shown.choices[(shown.answerIndex + 1) % 5]));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_dir/03_explanation.png'),
        );
        _frames++;
      }

      await _snap(tester, const ExamPage(), prefs, '04_exam');
      await _snap(tester, const StatsPage(), prefs, '05_stats');
      await _snap(tester, const PracticePage(), prefs, '06_practice');
      // Review tab: show the populated error notebook, not the empty today tab.
      await _pumpScreen(tester, const ReviewPage(), prefs);
      await tester.tap(find.textContaining(Strings(_lang).t('reviewMissed')));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_dir/07_review.png'),
      );
      _frames++;

      // Search with a real query so results lead the frame.
      await _pumpScreen(tester, const SearchPage(), prefs);
      await tester.enterText(find.byType(TextField), 'Anayasa');
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_dir/09_search.png'),
      );
      _frames++;

      await _snap(
        tester,
        const HomePage(),
        prefs,
        '10_home_dark',
        brightness: Brightness.dark,
      );

      print('store shots: lang=$_lang frames=$_frames dir=$_dir');
      // Nine frames a language is the set this app ships: the store listing
      // takes eight and the harness draws the extra dark home. Arabic writes
      // eight, because its explanation frame is deliberately not captured.
      // A run that writes fewer has stopped early and must not read as complete.
      final expected = _lang == 'ar' ? 8 : 9;
      expect(
        _frames,
        expected,
        reason:
            'the capture wrote $_frames frames for lang=$_lang, not '
            '$expected: a short run must not read as a complete set',
      );
    },
  );
}

/// Register every family the app declares in pubspec.yaml.
///
/// The loader above lists families by hand, so a family the theme names but that
/// list never mentions renders as Ahem in a headless capture: a solid block where
/// the text should be, with nothing failing. This walks pubspec instead.
Future<void> _loadDeclaredFonts() async {
  final lines = File('pubspec.yaml').readAsLinesSync();
  String? family;
  for (final line in lines) {
    final fam = RegExp(r'^\s*-\s*family:\s*(\S+)').firstMatch(line);
    if (fam != null) {
      family = fam.group(1);
      continue;
    }
    final asset = RegExp(r'^\s*-\s*asset:\s*(\S+)').firstMatch(line);
    if (asset != null && family != null) {
      final loader = FontLoader(family);
      loader.addFont(
        Future.value(
          File(asset.group(1)!).readAsBytesSync().buffer.asByteData(),
        ),
      );
      await loader.load();
    }
  }
}
