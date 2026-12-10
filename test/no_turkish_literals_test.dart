import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The interface reads its words from the table in lib/core/l10n/strings.dart.
///
/// The content stays Turkish on purpose: the question bank, the topic names it
/// is filed under, and the option text the answer layout has to recognise. Those
/// files are exempt below, by name, and nothing else is.
const _exempt = <String, String>{
  'lib/core/data/topics.dart':
      'the subject and topic names label Turkish exam content, Turkish by design',
  'lib/core/models/question.dart':
      'the source reference is Turkish and the option pattern matches Turkish answer text',
};

final _turkishLetter = RegExp(r'[çğıöşüÇĞİÖŞÜ]');
final _literal = RegExp(r"""(['"])((?:\\.|(?!\1).){2,})\1""");

List<(int, String)> turkishLiterals(String source) {
  final out = <(int, String)>[];
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final t = lines[i].trimLeft();
    if (t.startsWith('//')) continue;
    for (final m in _literal.allMatches(lines[i])) {
      final text = m.group(2)!;
      if (text.startsWith('package:') || text.startsWith('assets/')) continue;
      if (_turkishLetter.hasMatch(text)) out.add((i + 1, text));
    }
  }
  return out;
}

void main() {
  test('no Turkish literal in the app outside the table', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.replaceAll('\\', '/');
      if (rel == 'lib/core/l10n/strings.dart') continue;
      if (_exempt.containsKey(rel)) continue;
      for (final (line, text) in turkishLiterals(f.readAsStringSync())) {
        offenders.add('$rel:$line  $text');
      }
    }
    expect(offenders, isEmpty,
        reason: 'Turkish text belongs in lib/core/l10n/strings.dart:\n'
            '${offenders.join('\n')}');
  });

  test('the exempt set is exactly the two content files, each with a reason', () {
    expect(_exempt.keys.toSet(),
        {'lib/core/data/topics.dart', 'lib/core/models/question.dart'});
    for (final e in _exempt.entries) {
      expect(File(e.key).existsSync(), isTrue, reason: '${e.key} is exempt but gone');
      expect(e.value.trim(), isNotEmpty, reason: '${e.key} has no reason');
    }
  });

  test('the guard sees a Turkish literal in a widget', () {
    expect(turkishLiterals("Text('Ayarları kaydet'),"), isNotEmpty);
    expect(turkishLiterals("Text(context.tr('settingsTitle')),"), isEmpty);
  });
}
