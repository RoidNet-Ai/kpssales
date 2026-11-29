import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The free tier shows ads, and Pro must not be sold as removing them.
/// Scans user-facing text only: the string table, store listings, README.
void main() {
  final patterns = RegExp(
    r'ad[- ]?free|remove ads|without ads|no ads|hide (the )?banner|'
    r'reklams[ıi]z|reklam(lar[ıi])? (yok|kald[ıi]r)|reklam(lar[ıi])?\s*kald[ıi]r|reklams[ıi]z|'
    r'sin anuncios|quitar (los )?anuncios|eliminar (los )?anuncios|'
    r'بدون إعلانات|بدون اعلانات|إزالة الإعلانات|ازالة الاعلانات|حذف الإعلانات',
    caseSensitive: false,
  );

  test('no ad-free claims in strings, store listings or README', () {
    final files = <File>[
      File('lib/core/l10n/strings.dart'),
      File('README.md'),
      ...Directory('store')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.txt') || f.path.endsWith('.md')),
    ];
    for (final f in files) {
      final text = f.readAsStringSync();
      final m = patterns.firstMatch(text);
      expect(m, isNull, reason: '${f.path}: "${m?.group(0)}"');
    }
  });
}
