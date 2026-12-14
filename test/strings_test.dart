import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/l10n/strings.dart';

void main() {
  localeFallbackTest();
  test('every key used with tr() exists and no value is empty', () {
    final keys = Strings.trKeys;
    final used = <String>{};
    final re = RegExp(r"""\.tr\(\s*['"]([A-Za-z0-9_]+)['"]""");
    for (final f
        in Directory('lib')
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
  test('Arabic table covers every Turkish key with the same placeholders', () {
    final ar = Strings('ar');
    final tr = Strings('tr');
    const sameInBoth = {
      'resultsPct',
      'exam_ales',
      'langTr',
      'langAr',
      'pwColPro',
    }; // pwColPro: 'Pro' is a brand token, identical in every locale
    final ph = RegExp(r'\{[a-z]+\}');
    for (final k in Strings.trKeys) {
      expect(ar.t(k).trim(), isNotEmpty, reason: k);
      if (!sameInBoth.contains(k)) {
        expect(ar.t(k), isNot(tr.t(k)), reason: 'ar still Turkish: $k');
      }
      expect(
        ph.allMatches(ar.t(k)).map((m) => m.group(0)).toSet(),
        ph.allMatches(tr.t(k)).map((m) => m.group(0)).toSet(),
        reason: 'placeholders differ: $k',
      );
    }
  });

  test('English table covers every Turkish key with the same placeholders', () {
    final en = Strings('en');
    final tr = Strings('tr');
    // Names and brand tokens are the same words in both languages; everything
    // else being identical would mean English was never written.
    const sameInBoth = {
      // Names and brand tokens, the same words in every language.
      'appName',
      'exam_lisans',
      'exam_onlisans',
      'exam_ortaogretim',
      'exam_ales',
      'contactWhatsapp', 'pwColPro', 'langTr', 'langAr', 'resultsNet',
    };
    final ph = RegExp(r'\{[a-z]+\}');
    for (final k in Strings.trKeys) {
      expect(en.t(k).trim(), isNotEmpty, reason: k);
      if (!sameInBoth.contains(k)) {
        expect(en.t(k), isNot(tr.t(k)), reason: 'en still Turkish: $k');
      }
      expect(
        ph.allMatches(en.t(k)).map((m) => m.group(0)).toSet(),
        ph.allMatches(tr.t(k)).map((m) => m.group(0)).toSet(),
        reason: 'placeholders differ: $k',
      );
    }
  });

  test('unknown locale codes fall back to Turkish, never to raw keys', () {
    final tr = Strings('tr');
    for (final code in ['de', 'fr', '']) {
      final s = Strings(code);
      for (final k in Strings.trKeys) {
        expect(s.t(k), tr.t(k), reason: '$code/$k');
      }
    }
  });
}
