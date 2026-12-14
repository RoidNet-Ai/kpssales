import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kpssales/core/data/topics.dart';
import 'package:kpssales/core/models/question.dart';

void main() {
  test('topic rules place most questions in a named topic', () {
    for (final f
        in Directory('assets/questions').listSync().whereType<File>().where(
          (f) => f.path.endsWith('.json') && !f.path.contains('manifest'),
        )) {
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final id = j['category'] as String;
      final qs = [
        for (final q in j['questions'] as List)
          Question.fromJson(id, q as Map<String, dynamic>),
      ];
      final general = qs.where((q) => topicOf(q) == 'Genel').length;
      // ignore: avoid_print
      print('$id: ${qs.length} questions, $general in Genel');
      expect(general / qs.length, lessThan(0.5), reason: id);
    }
  });
}
