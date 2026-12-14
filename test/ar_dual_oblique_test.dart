import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/l10n/strings.dart';

void main() {
  test('dual after preposition or idafa head uses oblique form', () {
    final ar = Strings('ar');
    final streak = ar.t('homeStreak', {'n': '2'});
    expect(streak.contains('يومين'), isTrue, reason: streak);
    final due = ar.t('homeDue', {'n': '2'});
    expect(due.contains('سؤالين'), isTrue, reason: due);
    final goal = ar.t('goalPlan', {'n': '5', 'total': '100', 'days': '2'});
    expect(goal.contains('يومين'), isTrue, reason: goal);
    final res = ar.t('examResumeBody', {
      'done': '3',
      'total': '10',
      'min': '2',
    });
    expect(res.contains('دقيقتين'), isTrue, reason: res);
  });
}
