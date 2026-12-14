import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/config/free_tier.dart';
import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../quiz/session.dart';
import '../../core/l10n/text_direction.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String _query = '';
  List<Question> _results = const [];
  bool _searching = false;

  Future<void> _run(String q) async {
    setState(() {
      _query = q;
      _searching = true;
    });
    var results = await ref.read(questionRepositoryProvider).search(q);
    // Search must not bypass the free limit: free users only see the free
    // slice of each bank (35%, max 100, plus rewarded unlocks).
    if (ref.read(billingProvider).gating) {
      final all = await ref.read(questionRepositoryProvider).allQuestions();
      final open = await openQuestionIds(all);
      results = results.where((x) => open.contains(x.id)).toList();
    }
    if (mounted) {
      setState(() {
        _results = results;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.tr('searchHint'),
            border: InputBorder.none,
          ),
          onChanged: _run,
        ),
      ),
      body: _searching
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
          ? Center(
              child: Text(_query.length < 2 ? '' : context.tr('searchEmpty')),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    '${context.tr('practiceStart')} (${_results.length})',
                  ),
                  onPressed: () => context.push(
                    '/quiz',
                    extra: QuizConfig(
                      title: '"$_query"',
                      questions: List.of(_results)..shuffle(),
                      mode: QuizMode.practice,
                      categoryId: 'search',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final q in _results)
                  Card(
                    child: ListTile(
                      title: Text(
                        isolateRun(q.question, Directionality.of(context)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        isolateRun(q.source, Directionality.of(context)),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
