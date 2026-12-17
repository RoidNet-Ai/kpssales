import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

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
  test('no bank carries a length cue outside the fleet band', () {
    final files =
        Directory('assets/questions')
            .listSync()
            .whereType<File>()
            .where(
              (f) => f.path.endsWith('.json') && !f.path.contains('manifest'),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final reds = <String>[];
    for (final f in files) {
      final qs = (jsonDecode(f.readAsStringSync())['questions'] as List);
      if (qs.isEmpty) continue;
      final line = judgeLengthCue(
        f.path.split(Platform.pathSeparator).last,
        qs,
        'choices',
        'answer',
      );
      // ignore: avoid_print
      print(line);
      if (line.startsWith('RED')) reds.add(line);
    }
    expect(files, isNotEmpty, reason: 'no bank files were read');
    expect(reds, isEmpty, reason: reds.join('\n'));
  });

  test('the band bites in both directions', bandControls);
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

/// The fleet length-cue band, per bank, against that bank's own chance.
///
/// Chance is (rows where one option is strictly the longest / rows) / options,
/// not a fixed share of the bank: a row whose maximum is tied gives the key no
/// chance of being the unique longest, and a bank of a few dozen rows cannot be
/// held to the same rate as one of ten thousand. A bank is red when the key is
/// the unique longest more often than
/// max(1.5 x chance, chance + 3 standard errors) - material and outside noise
/// at that bank's size - or, when ties are rare, less often than
/// min(0.5 x chance, chance - 3 standard errors), the inverted cue.
///
/// Every row prints, so a knife-edge is visible rather than inferred. A bank
/// under thirty unique-maximum rows says SMALL and does not fail: at that size
/// the band is wider than any cue worth acting on.
String judgeLengthCue(
  String label,
  List<dynamic> rows,
  String optKey,
  String ansKey,
) {
  final n = rows.length;
  if (n == 0) return 'NO-CUE $label: no rows';
  final slots = ((rows.first as Map<String, dynamic>)[optKey] as List).length;
  var uniq = 0;
  var longest = 0;
  for (final raw in rows) {
    final q = raw as Map<String, dynamic>;
    final lens = [for (final c in q[optKey] as List) (c as String).length];
    final mx = lens.reduce((a, b) => a > b ? a : b);
    if (lens.where((l) => l == mx).length != 1) continue;
    uniq++;
    if (lens[q[ansKey] as int] == mx) longest++;
  }
  if (uniq == 0) {
    return 'NO-CUE $label: every row ties for longest, so there is no cue to '
        'measure';
  }
  final u = uniq / n;
  final chance = u / slots;
  final sd = math.sqrt(chance * (1 - chance) / n);
  final ceiling = math.max(1.5 * chance, chance + 3 * sd);
  final floor = math.min(0.5 * chance, chance - 3 * sd);
  final obs = longest / n;
  final mult = obs / chance;
  final line =
      '$label n=$n uniq=$uniq slots=$slots '
      'chance=${(chance * 100).toStringAsFixed(1)}% '
      'ceiling=${(ceiling * 100).toStringAsFixed(1)}% '
      'floor=${(floor * 100).toStringAsFixed(1)}% '
      'observed=${(obs * 100).toStringAsFixed(1)}% '
      '= ${mult.toStringAsFixed(2)}x chance';
  if (uniq < 30) return 'SMALL $line: too few unique-maximum rows to judge';
  if (obs > ceiling) return 'RED $line';
  if (u >= 0.5 && obs < floor) return 'RED-FLOOR $line';
  return 'PASS $line';
}

/// The band must bite in both directions, or it proves nothing about the banks
/// it just judged. These two synthetic banks go through the same function.
void bandControls() {
  final hot = [
    for (var i = 0; i < 60; i++)
      {
        'choices': ['a', 'b', 'c', 'dddddddd'],
        'answer': 3,
      },
  ];
  expect(
    judgeLengthCue('planted-longest', hot, 'choices', 'answer'),
    startsWith('RED '),
  );
  final cold = [
    for (var i = 0; i < 60; i++)
      {
        'choices': ['dddddddd', 'b', 'c', 'd'],
        'answer': 3,
      },
  ];
  expect(
    judgeLengthCue('planted-shortest', cold, 'choices', 'answer'),
    startsWith('RED-FLOOR '),
  );
}
