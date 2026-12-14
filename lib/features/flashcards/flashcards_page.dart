import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/config/free_tier.dart';
import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../../core/l10n/text_direction.dart';

/// Leitner schedule: days until a card is due again, per box.
const _intervals = [0, 1, 3, 7, 14, 30];
const _prefsKey = 'flashcards.v1';

class _CardState {
  _CardState(this.box, this.due);
  int box;
  int due; // epoch day
}

int _today() => DateTime.now().millisecondsSinceEpoch ~/ 86400000;

/// Flashcards built from the sourced (non-generated) questions: front is the
/// question, back is the correct answer with its explanation and source.
class FlashcardsPage extends ConsumerStatefulWidget {
  const FlashcardsPage({super.key});

  @override
  ConsumerState<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends ConsumerState<FlashcardsPage> {
  final Map<String, _CardState> _state = {};
  List<Question> _queue = const [];
  int _index = 0;
  bool _flipped = false;
  bool _ready = false;
  String _category = 'all';
  int _known = 0;
  Set<String>? _openIds;

  @override
  void initState() {
    super.initState();
    final raw = ref.read(prefsProvider).getString(_prefsKey);
    if (raw != null) {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      m.forEach((k, v) {
        final l = (v as List).cast<int>();
        _state[k] = _CardState(l[0], l[1]);
      });
    }
  }

  Future<void> _save() => ref
      .read(prefsProvider)
      .setString(
        _prefsKey,
        jsonEncode({
          for (final e in _state.entries) e.key: [e.value.box, e.value.due],
        }),
      );

  void _build(List<Question> all) {
    final today = _today();
    final pool =
        all
            .where((q) => _openIds == null || _openIds!.contains(q.id))
            .where((q) => !q.generated && !q.sample)
            .where((q) => _category == 'all' || q.categoryId == _category)
            .where((q) => (_state[q.id]?.due ?? 0) <= today)
            .toList()
          ..shuffle();
    _queue = pool.take(30).toList();
    _index = 0;
    _flipped = false;
    _known = 0;
    _ready = true;
  }

  void _rate(bool knew) {
    final q = _queue[_index];
    final s = _state.putIfAbsent(q.id, () => _CardState(0, 0));
    s.box = knew ? (s.box + 1).clamp(0, _intervals.length - 1) : 0;
    s.due = _today() + _intervals[s.box];
    if (knew) _known++;
    _save();
    setState(() {
      _index++;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(allQuestionsProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <QuizCategory>[];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('flashcardsTitle'))),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (qs) {
          // Free users only get the free slice of each bank (35%, max 100,
          // plus rewarded unlocks), exactly like practice.
          if (ref.watch(billingProvider).gating && _openIds == null) {
            openQuestionIds(qs).then((ids) {
              if (mounted) {
                setState(() {
                  _openIds = ids;
                  _build(qs);
                });
              }
            });
            return const Center(child: CircularProgressIndicator());
          }
          if (!_ready) _build(qs);
          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final c in [
                      ('all', context.tr('flashcardsAll')),
                      ...cats
                          .where(
                            (c) =>
                                c.id != 'matematik' && c.id != 'ales_sayisal',
                          )
                          .map((c) => (c.id, c.title)),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 8),
                        child: ChoiceChip(
                          label: Text(c.$2),
                          selected: _category == c.$1,
                          onSelected: (_) => setState(() {
                            _category = c.$1;
                            _build(qs);
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(child: _body(context, qs)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, List<Question> qs) {
    if (_index >= _queue.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _queue.isEmpty
                    ? context.tr('flashcardsEmpty')
                    : context.tr('flashcardsRoundDone', {
                        'known': '$_known',
                        'total': '${_queue.length}',
                      }),
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() => _build(qs)),
                child: Text(context.tr('flashcardsNewRound')),
              ),
            ],
          ),
        ),
      );
    }
    final q = _queue[_index];
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LinearProgressIndicator(value: _index / _queue.length),
          const SizedBox(height: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _flipped = true),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: _flipped
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isolateRun(
                                  q.choices[q.answerIndex],
                                  Directionality.of(context),
                                ),
                                style: t.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isolateRun(
                                  q.explanation,
                                  Directionality.of(context),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isolateRun(
                                  q.source,
                                  Directionality.of(context),
                                ),
                                style: t.bodySmall,
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Text(
                                isolateRun(
                                  q.question,
                                  Directionality.of(context),
                                ),
                                style: t.titleMedium,
                              ),
                              const SizedBox(height: 24),
                              Text(
                                context.tr('flashcardsTap'),
                                style: t.bodySmall,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_flipped)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _rate(false),
                    child: Text(context.tr('flashcardsAgain')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _rate(true),
                    child: Text(context.tr('flashcardsKnew')),
                  ),
                ),
              ],
            )
          else
            FilledButton(
              onPressed: () => setState(() => _flipped = true),
              child: Text(context.tr('flashcardsShowAnswer')),
            ),
        ],
      ),
    );
  }
}
