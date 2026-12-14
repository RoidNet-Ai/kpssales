import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/data/topics.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../quiz/session.dart';

/// Topic tracker: accuracy and coverage per topic, weakest first, with a
/// one-tap drill on any topic.
class TopicsPage extends ConsumerWidget {
  const TopicsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <QuizCategory>[];
    final all = ref.watch(allQuestionsProvider).value ?? const <Question>[];
    final stats = computeTopicStats(all, progress.attempts, progress.correct);

    String catTitle(String id) {
      for (final c in cats) {
        if (c.id == id) return context.cat(c.id, c.title);
      }
      return id;
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('topicsTitle'))),
      body: all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(context.tr('topicsHint')),
                const SizedBox(height: 12),
                for (final c in cats) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Text(
                      catTitle(c.id),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final s in _sorted(
                    stats.where((s) => s.categoryId == c.id),
                  ))
                    _TopicTile(
                      stat: s,
                      locale: progress.localeCode,
                      onDrill: () {
                        final pool =
                            all
                                .where(
                                  (q) =>
                                      q.categoryId == s.categoryId &&
                                      topicOf(q) == s.topic,
                                )
                                .toList()
                              ..shuffle();
                        context.push(
                          '/quiz',
                          extra: QuizConfig(
                            title: topicLabel(s.topic, progress.localeCode),
                            questions: pool.take(20).toList(),
                            mode: QuizMode.practice,
                            categoryId: s.categoryId,
                          ),
                        );
                      },
                    ),
                ],
              ],
            ),
    );
  }

  /// Weakest first; topics never attempted come after attempted ones.
  List<TopicStat> _sorted(Iterable<TopicStat> it) {
    final l = it.toList();
    l.sort((a, b) {
      if ((a.attempts == 0) != (b.attempts == 0)) {
        return a.attempts == 0 ? 1 : -1;
      }
      return a.accuracy.compareTo(b.accuracy);
    });
    return l;
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.stat,
    required this.onDrill,
    this.locale = 'tr',
  });
  final TopicStat stat;
  final VoidCallback onDrill;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final pct = stat.attempts == 0 ? '-' : '${(stat.accuracy * 100).round()}%';
    return Card(
      child: InkWell(
        onTap: onDrill,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(topicLabel(stat.topic, locale))),
                  Text(pct),
                  const SizedBox(width: 4),
                  const Icon(Icons.play_arrow, size: 18),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                context.tr('topicsCovered', {
                  'a': '${stat.answered}',
                  't': '${stat.total}',
                }),
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: stat.attempts == 0 ? 0 : stat.accuracy,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
