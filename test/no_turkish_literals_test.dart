import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:roidnet_qa_guards/turkish_text.dart';

/// The interface reads its words from the table in lib/core/l10n/strings.dart.
///
/// The content stays Turkish on purpose: the question bank, the topic names it
/// is filed under, and the option text the answer layout has to recognise. Those
/// files are exempt below, by name, and nothing else is.
const _exempt = <String, String>{
  'lib/core/data/topics.dart': 'the subject and topic names label Turkish exam content, Turkish by design',
  'lib/core/models/question.dart': 'the source reference is Turkish and the option pattern matches Turkish answer text',
  'lib/core/config/app_config.dart':
      "the app's own name is a proper name, the same in every language",
};

/// What counts as Turkish lives in one shared place, roidnet_qa_guards, so this
/// guard and ykstytdeneme's cannot drift apart on it. It skips keys, storage
/// keys, map keys and imports, and it bites on Turkish letters and on the
/// Turkish chrome words that carry none.
List<(int, String)> turkishLiterals(String source) => turkishLiteralsIn(source);

void main() {
  test('no Turkish literal in the app outside the table', () {
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.replaceAll('\\', '/');
      if (rel == 'lib/core/l10n/strings.dart') continue;
      if (_exempt.containsKey(rel)) continue;
      for (final (line, text) in turkishLiterals(f.readAsStringSync())) {
        offenders.add('$rel:$line  $text');
      }
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Turkish text belongs in lib/core/l10n/strings.dart:\n'
          '${offenders.join('\n')}',
    );
  });

  test('the exempt set is exactly the pinned files, each with a reason', () {
    expect(_exempt.keys.toSet(), {
      'lib/core/data/topics.dart',
      'lib/core/models/question.dart',
      'lib/core/config/app_config.dart',
    });
    for (final e in _exempt.entries) {
      expect(
        File(e.key).existsSync(),
        isTrue,
        reason: '${e.key} is exempt but gone',
      );
      expect(e.value.trim(), isNotEmpty, reason: '${e.key} has no reason');
    }
  });

  test('the guard sees a Turkish literal in a widget', () {
    expect(turkishLiterals("Text('Ayarları kaydet'),"), isNotEmpty);
    expect(
      turkishLiterals("Text('Kaydet'),"),
      isNotEmpty,
      reason: 'a Turkish word with no Turkish letter is still Turkish',
    );
    expect(turkishLiterals("Text('Cevap'),"), isNotEmpty);
    expect(turkishLiterals("Text(context.tr('settingsTitle')),"), isEmpty);
    expect(turkishLiterals("Text('Save the settings'),"), isEmpty);
  });
}
