import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The glossary is bundled data, so this reads the file the app ships rather
/// than a copy: every entry must carry text in every language the app shows,
/// and the English text must not be the source language passed through.
void main() {
  final entries = jsonDecode(
    File('assets/glossary.json').readAsStringSync(),
  ) as List<dynamic>;

  test('every glossary entry carries English text', () {
    for (final e in entries.cast<Map<String, dynamic>>()) {
      expect(
        (e['termEn'] as String?)?.trim().isNotEmpty,
        true,
        reason: 'termEn missing for ${e['term']}',
      );
      expect(
        (e['defEn'] as String?)?.trim().isNotEmpty,
        true,
        reason: 'defEn missing for ${e['term']}',
      );
    }
  });

  test('every glossary entry carries Arabic text', () {
    for (final e in entries.cast<Map<String, dynamic>>()) {
      expect(
        (e['termAr'] as String?)?.trim().isNotEmpty,
        true,
        reason: 'termAr missing for ${e['term']}',
      );
      expect(
        (e['defAr'] as String?)?.trim().isNotEmpty,
        true,
        reason: 'defAr missing for ${e['term']}',
      );
    }
  });

  test('the English text is a translation, not the source passed through', () {
    for (final e in entries.cast<Map<String, dynamic>>()) {
      expect(
        e['termEn'],
        isNot(e['term']),
        reason: 'termEn equals the source term for ${e['term']}',
      );
      expect(
        e['defEn'],
        isNot(e['def']),
        reason: 'defEn equals the source definition for ${e['term']}',
      );
    }
  });
}
