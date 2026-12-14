import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  duplicateStemGuard();
  longestAnswerGuard();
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

void longestAnswerGuard() {
  test('correct answer is not the longest choice in most questions', () {
    final files = Directory('assets/questions')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json') && !f.path.contains('manifest'));
    for (final f in files) {
      final qs = (jsonDecode(f.readAsStringSync())['questions'] as List);
      var longest = 0;
      for (final q in qs) {
        final lens = [
          for (final c in q['choices'] as List) (c as String).length,
        ];
        final a = lens[q['answer'] as int];
        final max = lens.reduce((x, y) => x > y ? x : y);
        if (a == max && lens.where((l) => l == a).length == 1) longest++;
      }
      expect(
        longest / qs.length,
        lessThan(0.45),
        reason: '${f.path}: $longest/${qs.length}',
      );
    }
  });
}

void duplicateStemGuard() {
  test('no duplicate question stems across the bank', () {
    final seen = <String, String>{};
    final files =
        Directory('assets/questions')
            .listSync()
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.json') && !f.path.contains('manifest'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final qs = (jsonDecode(f.readAsStringSync())['questions'] as List);
      for (final q in qs) {
        final key = (q['q'] as String)
            .toLowerCase()
            .replaceAll(RegExp(r'[^\wçğıöşüÇĞİÖŞÜ\s]'), '')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        final prev = seen[key];
        expect(prev, isNull, reason: '${q['id']} duplicates $prev');
        seen[key] = q['id'] as String;
      }
    }
  });
}
