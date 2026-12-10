import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kpssales/core/config/free_tier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a free user opens 35 percent of a bank, capped at 100 questions', () {
    // 35% of the bank, rounded to the nearest question, capped at 100.
    expect(freeCountFor(339), 100);
    expect(freeCountFor(400), 100);
    expect(freeCountFor(285), 100);
    expect(freeCountFor(284), 99);
    expect(freeCountFor(100), 35);
    expect(freeCountFor(66), 23);
    expect(freeCountFor(10), 4);
    expect(freeCountFor(0), 0);
  });

  test('a rewarded video grants 10 unlocks, three videos a day, last paid question locked',
      () async {
    SharedPreferences.setMockInitialValues({});
    expect(await BankUnlocks.of('c'), 0);
    expect(await BankUnlocks.grant('c', 10, 39), 10);
    expect(await BankUnlocks.of('c'), 10);
    expect(await BankUnlocks.grant('c', 10, 39), 10);
    expect(await BankUnlocks.of('c'), 20);
    // Three videos a day is the ceiling, so the third is the last one, and
    // even it stops one short of the 39 paid questions.
    expect(await BankUnlocks.grant('c', 10, 39), 10);
    expect(await BankUnlocks.of('c'), 30);
    expect(await BankUnlocks.grant('c', 10, 39), 0);
    expect(await BankUnlocks.of('c'), 30);
    expect(await BankUnlocks.of('other'), 0);
  });
}
