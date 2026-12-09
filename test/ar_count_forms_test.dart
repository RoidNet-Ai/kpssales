import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/l10n/strings.dart';

void main() {
  final ar = Strings('ar');

  test('homeOfBank uses the Arabic question forms on both counts', () {
    final one = ar.t('homeOfBank', {'done': '1', 'total': '1'});
    expect(one.contains('سؤال واحد'), isTrue, reason: one);
    final two = ar.t('homeOfBank', {'done': '2', 'total': '2'});
    expect(two.contains('سؤالين'), isTrue, reason: two);
    final few = ar.t('homeOfBank', {'done': '4', 'total': '40'});
    expect(few.contains('4 أسئلة'), isTrue, reason: few);
    expect(few.contains('40 سؤالًا'), isTrue, reason: few);
    expect(few.contains('سؤال سؤال'), isFalse, reason: few);
  });
}
