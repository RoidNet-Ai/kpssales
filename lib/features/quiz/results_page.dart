import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/l10n/num_format.dart';
import '../../core/l10n/explanation_text.dart';
import '../../core/theme/app_theme.dart';
import '../paywall/paywall_page.dart';
import 'session.dart';
import '../../core/l10n/text_direction.dart';

class ResultsPage extends ConsumerWidget {
  const ResultsPage({super.key, required this.outcome});
  final QuizOutcome outcome;

  String _fmt(BuildContext context, int sec) =>
      context.tr('resultsDuration', {'m': '${sec ~/ 60}', 's': '${sec % 60}'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = outcome.config.questions.length;
    final correct = outcome.correctCount;
    final pct = total == 0 ? 0 : (correct / total * 100).round();
    final passed = correct >= (total * AppConfig.targetScore).ceil();
    final wrong = outcome.missedIndexes.length;
    final blank = total - correct - wrong;
    final net = correct - wrong / 4;
    // A comma was being written unconditionally here, so an English reader
    // saw "13,00" in an app that writes points everywhere else.
    final netText = formatNet(
      Localizations.localeOf(context).languageCode,
      net,
    );
    final isExam = outcome.config.mode == QuizMode.exam;

    return Scaffold(
      appBar: AppBar(
        title: Text(outcome.config.title),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const FirstResultPaywallTrigger(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    passed ? Icons.emoji_events : Icons.refresh,
                    size: 56,
                    color: passed
                        ? AppColors.correct(context)
                        : AppColors.warning(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isExam
                        ? context.tr(
                            passed ? 'resultsGoalMet' : 'resultsGoalMissed',
                          )
                        : context.tr('resultsScore', {
                            'correct': '$correct',
                            'total': '$total',
                          }),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${context.tr('resultsPct', {'pct': '$pct'})}  ·  ${context.tr('resultsScore', {'correct': '$correct', 'total': '$total'})}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  if (isExam) ...[
                    Text(
                      context.tr('resultsNet', {'net': netText}),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      context.tr('resultsBreakdown', {
                        'c': '$correct',
                        'w': '$wrong',
                        'b': '$blank',
                      }),
                    ),
                  ],
                  Text(
                    context.tr('resultsTime', {
                      'time': _fmt(context, outcome.secondsUsed),
                    }),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : correct / total,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                    color: passed
                        ? AppColors.correct(context)
                        : AppColors.wrong(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (outcome.missedIndexes.isNotEmpty) ...[
            Text(
              context.tr('resultsReview'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final i in outcome.missedIndexes)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isolateRun(
                          outcome.config.questions[i].question,
                          Directionality.of(context),
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isolateRun(
                          '✗ ${outcome.config.questions[i].choices[outcome.answers[i] ?? 0]}',
                          Directionality.of(context),
                        ),
                        style: TextStyle(color: AppColors.wrong(context)),
                      ),
                      Text(
                        isolateRun(
                          '✓ ${outcome.config.questions[i].choices[outcome.config.questions[i].answerIndex]}',
                          Directionality.of(context),
                        ),
                        style: TextStyle(color: AppColors.correct(context)),
                      ),
                      const SizedBox(height: 6),
                      ExplanationText(
                        outcome.config.questions[i],
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isolateRun(
                          '${context.tr('sourceLabel')}: ${outcome.config.questions[i].source}',
                          Directionality.of(context),
                        ),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.replay),
              label: Text(context.tr('resultsRetryMissed')),
              onPressed: () {
                final missed = [
                  for (final i in outcome.missedIndexes)
                    outcome.config.questions[i],
                ];
                context.pushReplacement(
                  '/quiz',
                  extra: QuizConfig(
                    title: outcome.config.title,
                    questions: missed..shuffle(),
                    mode: QuizMode.practice,
                    categoryId: outcome.config.categoryId,
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.go('/home'),
            child: Text(context.tr('resultsBackHome')),
          ),
        ],
      ),
    );
  }
}
