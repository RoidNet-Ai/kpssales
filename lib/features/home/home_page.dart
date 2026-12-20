import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/fullscreen_ads.dart';
import '../../core/config/free_tier.dart';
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
            tooltip: context.tr('flashcardsTitle'),
            onPressed: () => context.push('/flashcards'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/stats'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
                  child: Text(
                    context.tr('homeGreeting'),
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                _Hero(
                  progress: progress,
                  total: total,
                  onContinue: () {
                    final id = cats.any((c) => c.id == progress.lastCategory)
                        ? progress.lastCategory
                        : (cats.isNotEmpty ? cats.first.id : '');
                    if (id.isEmpty) return;
                    final c = cats.firstWhere((c) => c.id == id);
                    final qs =
                        ref.read(categoryQuestionsProvider(id)).value ??
                        const <Question>[];
                    if (qs.isEmpty) return;
                    context.push(
                      '/quiz',
                      extra: QuizConfig(
                        title: context.cat(c.id, c.title),
                        questions: List.of(qs)..shuffle(),
                        mode: QuizMode.practice,
                        categoryId: c.id,
                      ),
                    );
                  },
                ),
                if (readiness != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      '${context.tr('planReadiness')}: ${readiness.percent}%',
                      key: const Key('home_readiness'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.timer_outlined,
                        tint: const Color(0xFF8D6E63),
                        label: context.tr('homeQuickExam'),
                        onTap: () => context.go('/exam'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.replay_outlined,
                        tint: const Color(0xFFC0562F),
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
                        tint: const Color(0xFFB7791F),
                        label: context.tr('planTitle'),
                        onTap: () => context.push('/plan'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickAction(
                        icon: Icons.menu_book_outlined,
                        tint: const Color(0xFF2E7D6B),
                        label: context.tr('glossaryTitle'),
                        onTap: () => context.push('/glossary'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  context.tr('homeCategories'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final c in cats) ...[
                  _CategoryTile(category: c, icons: _icons),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          const BannerAdBar(),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tint,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: tint, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.progress,
    required this.total,
    required this.onContinue,
  });
  final ProgressData progress;
  final int total;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final frac = total == 0
        ? 0.0
        : (progress.answeredCount / total).clamp(0.0, 1.0);
    final pct = progress.answeredCount > 0
        ? (frac * 100).ceil().clamp(1, 100)
        : 0;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroA, AppColors.heroB],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 92,
                height: 92,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: frac,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white24,
                        color: AppColors.gold,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: t.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('homeReadiness'),
                      style: t.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      progress.answeredCount == 0
                          ? context.tr('homeOfBankNone')
                          : context.tr('homeOfBank', {
                              'done': '${progress.answeredCount}',
                              'total': '$total',
                            }),
                      style: t.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${context.tr('homeDailyProgress', {'done': '${progress.todayCount}', 'goal': '${progress.dailyGoal}'})}'
                      '${progress.streak == 0 ? '' : '  ·  ${context.tr('homeStreak', {'n': '${progress.streak}'})}'}',
                      style: t.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.heroA,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onContinue,
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: Text(
                context.tr('homeContinue'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends ConsumerStatefulWidget {
  const _CategoryTile({required this.category, required this.icons});
  final QuizCategory category;
  final Map<String, IconData> icons;

  @override
  ConsumerState<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends ConsumerState<_CategoryTile> {
  /// Videos still worth offering today for this bank. Zero hides the entry, so
  /// no ad ever plays for zero questions.
  int _videosLeft = BankUnlocks.kAdGrantsPerBankPerDay;
  int _unlocked = 0;

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    final v = await BankUnlocks.grantsLeft(widget.category.id);
    final u = await BankUnlocks.of(widget.category.id);
    if (mounted) {
      setState(() {
        _videosLeft = v;
        _unlocked = u;
      });
    }
  }

  /// Ten more questions in this bank for the rest of the day, from an
  /// explicit button tap. The reward is granted only when the SDK confirms it.
  Future<void> _watchForTen(BuildContext context, int paid) async {
    var earned = false;
    final shown = await FullScreenAds.showRewarded(
      onEarned: () => earned = true,
    );
    if (!shown || !earned) return;
    final granted = await BankUnlocks.grant(widget.category.id, 10, paid);
    await _loadVideos();
    if (!context.mounted || granted <= 0) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('bankUnlockDone', {'n': '$granted'}))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions =
        ref.watch(categoryQuestionsProvider(widget.category.id)).value ??
        const [];
    final progress = ref.watch(progressProvider);
    final answered = questions
        .where((q) => progress.attempts.containsKey(q.id))
        .length;
    final empty = questions.isEmpty;
    // The freemium model, stated in words on the first screen of every bank:
    // how many questions are free, how many need Pro, and a rewarded button
    // that opens ten more for the day. Before this the model only became
    // visible once the free part was already used up.
    final free = freeCountFor(questions.length);
    final paid = questions.length - free;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color:
                (empty
                        ? Theme.of(context).disabledColor
                        : Theme.of(context).colorScheme.primary)
                    .withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            widget.icons[widget.category.icon] ?? Icons.school,
            color: empty
                ? Theme.of(context).disabledColor
                : Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                context.cat(widget.category.id, widget.category.title),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              empty
                  ? context.tr('comingSoon')
                  : context.tr('questionsCount', {'n': '${questions.length}'}) +
                        (answered > 0
                            ? '  ·  ${context.tr('doneSuffix', {'n': '$answered'})}'
                            : ''),
            ),
            if (!empty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      paid <= 0
                          ? context.tr('bankFreePart', {'n': '$free'})
                          : '${context.tr('bankFreePart', {'n': '$free'})} · '
                                '${context.tr('bankPaidPart', {'n': '$paid'})}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              if (paid > 0 &&
                  _videosLeft > 0 &&
                  BankUnlocks.roomFor(paid, _unlocked) > 0)
                TextButton.icon(
                  onPressed: () => _watchForTen(context, paid),
                  icon: const Icon(Icons.ondemand_video_rounded, size: 16),
                  label: Text(context.tr('watchAdBonus')),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
              // The button used to vanish here, which reads as a broken screen.
              // Say the day's unlocks are used up instead.
              else if (paid > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    context.tr('bankUnlockSpent'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ],
        ),
        trailing: empty
            ? null
            : _AccuracyBadge(questions: questions, progress: progress),
        onTap: empty
            ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr('emptyCategoryBody'))),
              )
            : () {
                ref
                    .read(progressProvider.notifier)
                    .setLastCategory(widget.category.id);
                context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: context.cat(
                      widget.category.id,
                      widget.category.title,
                    ),
                    questions: List.of(questions)..shuffle(),
                    mode: QuizMode.practice,
                    categoryId: widget.category.id,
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
        Text(
          '$pct%',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        const Icon(Icons.chevron_right),
      ],
    );
  }
}
