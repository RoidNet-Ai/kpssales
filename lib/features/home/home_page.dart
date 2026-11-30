import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';
import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../plan/plan_page.dart';
import '../quiz/session.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const Map<String, IconData> _icons = {
    'menu_book': Icons.menu_book,
    'calculate': Icons.calculate,
    'history_edu': Icons.history_edu,
    'public': Icons.public,
    'gavel': Icons.gavel,
    'functions': Icons.functions,
    'psychology': Icons.psychology,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final readiness = ref.watch(readinessProvider).value;
    final cats = ref.watch(categoriesProvider).value ?? const <QuizCategory>[];
    final allAsync = ref.watch(allQuestionsProvider);
    final total = allAsync.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.style_outlined),
            tooltip: 'Bilgi kartları',
            onPressed: () => context.push('/flashcards'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/stats'),
          ),
        ],
      ),
      bottomNavigationBar: const BannerAdBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('homeGreeting'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.tr('homeReadiness'),
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Text(
                        total == 0
                            ? '0%'
                            : '${(progress.answeredCount / total * 100).round()}%',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : progress.answeredCount / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('homeOfBank',
                      {'done': '${progress.answeredCount}', 'total': '$total'})),
                  if (readiness != null)
                    Text('${context.tr('planReadiness')}: ${readiness.percent}%',
                        key: const Key('home_readiness'),
                        style: Theme.of(context).textTheme.bodySmall),
                  if (total > 0)
                    Builder(builder: (_) {
                      final all = allAsync.value ?? const <Question>[];
                      final gen = all.where((q) => q.generated).length;
                      return Text(
                          context.tr('homeBankSplit', {
                            'hand': '${total - gen}',
                            'gen': '$gen'
                          }),
                          style: Theme.of(context).textTheme.bodySmall);
                    }),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    children: [
                      Text(context.tr('homeDailyProgress', {
                        'done': '${progress.todayCount}',
                        'goal': '${progress.dailyGoal}'
                      })),
                      Text(context.tr('homeStreak', {'n': '${progress.streak}'})),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.timer_outlined,
                  label: context.tr('homeQuickExam'),
                  onTap: () => context.go('/exam'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.replay_outlined,
                  label: progress.dueToday.isEmpty
                      ? context.tr('homeQuickMissed')
                      : '${context.tr('homeQuickMissed')} (${progress.dueToday.length})',
                  onTap: () => context.go('/review'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.event_note_outlined,
                  label: context.tr('planTitle'),
                  onTap: () => context.push('/plan'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: context.tr('glossaryTitle'),
                  onTap: () => context.push('/glossary'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.tr('homeCategories'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final c in cats) _CategoryTile(category: c, icons: _icons),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.icons});
  final QuizCategory category;
  final Map<String, IconData> icons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions =
        ref.watch(categoryQuestionsProvider(category.id)).value ?? const [];
    final progress = ref.watch(progressProvider);
    final answered =
        questions.where((q) => progress.attempts.containsKey(q.id)).length;
    final empty = questions.isEmpty;

    return Card(
      child: ListTile(
        leading: Icon(icons[category.icon] ?? Icons.school,
            color: empty
                ? Theme.of(context).disabledColor
                : Theme.of(context).colorScheme.primary),
        title: Row(
          children: [
            Flexible(child: Text(context.cat(category.id, category.title))),
          ],
        ),
        subtitle: Text(empty
            ? context.tr('comingSoon')
            : context.tr('questionsCount', {'n': '${questions.length}'}) +
                (answered > 0 ? '  ·  ${context.tr('doneSuffix', {'n': '$answered'})}' : '')),
        trailing: empty
            ? null
            : _AccuracyBadge(questions: questions, progress: progress),
        onTap: empty
            ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.tr('emptyCategoryBody'))))
            : () {
                ref
                    .read(progressProvider.notifier)
                    .setLastCategory(category.id);
                context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: context.cat(category.id, category.title),
                    questions: List.of(questions)..shuffle(),
                    mode: QuizMode.practice,
                    categoryId: category.id,
                  ),
                );
              },
      ),
    );
  }
}

/// Per-category accuracy chip: icon + percent, so colour is never the only
/// signal. Hidden until at least one question was answered.
class _AccuracyBadge extends StatelessWidget {
  const _AccuracyBadge({required this.questions, required this.progress});
  final List<Question> questions;
  final ProgressData progress;

  @override
  Widget build(BuildContext context) {
    var attempts = 0;
    var correct = 0;
    for (final q in questions) {
      attempts += progress.attempts[q.id] ?? 0;
      correct += progress.correct[q.id] ?? 0;
    }
    if (attempts == 0) return const Icon(Icons.chevron_right);
    final pct = (correct / attempts * 100).round();
    final Color color;
    final IconData icon;
    if (pct >= 90) {
      color = AppColors.correct(context);
      icon = Icons.check_circle;
    } else if (pct >= 70) {
      color = AppColors.warning(context);
      icon = Icons.timelapse;
    } else {
      color = AppColors.wrong(context);
      icon = Icons.error_outline;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Text('$pct%',
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}
