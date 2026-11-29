import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/l10n/strings.dart';

void main() {
  localeFallbackTest();
  test('every key used with tr() exists and no value is empty', () {
    final keys = Strings.trKeys;
    final used = <String>{};
    final re = RegExp(r"""\.tr\(\s*['"]([A-Za-z0-9_]+)['"]""");
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      for (final m in re.allMatches(f.readAsStringSync())) {
        used.add(m.group(1)!);
      }
    }
    final missing = used.difference(keys);
    expect(missing, isEmpty, reason: 'missing keys: $missing');
    final s = Strings('tr');
    for (final k in keys) {
      expect(s.t(k).trim(), isNotEmpty, reason: k);
      expect(s.t(k), isNot(k), reason: 'key echoes itself: $k');
    }
  });
}

void localeFallbackTest() {
  test('unknown locale codes fall back to Turkish, never to raw keys', () {
    final tr = Strings('tr');
    for (final code in ['en', 'ar', 'de', '']) {
      final s = Strings(code);
      for (final k in Strings.trKeys) {
        expect(s.t(k), tr.t(k), reason: '$code/$k');
      }
    }
  });
}
