import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('correct answer slots are spread in every question file', () {
    final files = Directory('assets/questions')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && !f.path.contains('manifest'));
    for (final f in files) {
      final qs = (jsonDecode(f.readAsStringSync())['questions'] as List);
      final counts = List<int>.filled(5, 0);
      for (final q in qs) {
        counts[q['answer'] as int]++;
      }
      for (final c in counts) {
        expect(c / qs.length, lessThan(0.45), reason: '${f.path} $counts');
      }
    }
  });
}
