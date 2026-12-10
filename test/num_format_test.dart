import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/l10n/num_format.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a net keeps a whole number whole and a fraction to two places', () {
    expect(formatNet('tr', 13), '13');
    expect(formatNet('en', 13), '13');
    expect(formatNet('tr', 12.75), '12,75');
    expect(formatNet('ar', 12.75), '12,75');
    expect(formatNet('en', 12.75), '12.75');
  });

  test('an amount always shows its decimals, with the language separator', () {
    expect(formatDecimal('tr', 149.9), '149,90');
    expect(formatDecimal('ar', 149.9), '149,90');
    expect(formatDecimal('en', 149.9), '149.90');
  });

  testWidgets('the formatted score reaches the screen in every language',
      (tester) async {
    for (final c in {'tr': '12,75', 'ar': '12,75', 'en': '12.75'}.entries) {
      await tester.pumpWidget(MaterialApp(
        locale: Locale(c.key),
        home: Text(formatNet(c.key, 12.75)),
      ));
      expect(find.text(c.value), findsOneWidget, reason: 'locale ${c.key}');
    }
  });
}
