import 'dart:math';

/// Question bank data models. The bank ships as offline JSON assets:
/// a manifest listing categories, and one JSON file per category.
class Question {
  const Question({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    required this.source,
    this.sample = false,
    this.fixed = false,
    this.generated = false,
  });

  final String id;
  final String categoryId;
  final String question;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  /// Human-readable source reference, e.g. "1982 Anayasası m. 101".
  final String source;

  /// True for the small dev fixture shipped before the full bank is ready.
  final bool sample;

  /// Choices keep their authored order (numeric or ordered options).
  final bool fixed;

  /// True for questions produced from a template with computed answers.
  final bool generated;

  /// Copy with the answer choices in random order (answerIndex remapped).
  /// Questions whose choices refer to each other ("all of the above",
  /// "both", "none of these") keep their authored order.
  Question shuffled(Random rnd) {
    final linked = RegExp(
      r'(yukarıdaki|hiçbiri|hepsi|ikisi de|hem de|^[IVX]+(,| ve ) ?[IVX]*$|^Yalnız [IVX]+)',
      caseSensitive: false,
    );
    if (fixed || choices.any((c) => linked.hasMatch(c))) return this;
    final order = List<int>.generate(choices.length, (i) => i)..shuffle(rnd);
    return Question(
      id: id,
      categoryId: categoryId,
      question: question,
      choices: [for (final i in order) choices[i]],
      answerIndex: order.indexOf(answerIndex),
      explanation: explanation,
      source: source,
      sample: sample,
      fixed: fixed,
      generated: generated,
    );
  }

  factory Question.fromJson(String categoryId, Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      categoryId: categoryId,
      question: json['q'] as String,
      choices: (json['choices'] as List<dynamic>).cast<String>(),
      answerIndex: json['answer'] as int,
      explanation: json['explanation'] as String,
      source: json['source'] as String,
      sample: json['sample'] as bool? ?? false,
      fixed: json['fixed'] as bool? ?? false,
      generated: json['generated'] as bool? ?? false,
    );
  }
}

class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.notes = const [],
    this.weight = 0,
  });

  /// Optional share of the exam (0 = unknown, topics weighted equally).
  final double weight;

  final String id;
  final String title;
  final String subtitle;

  /// Material icon name, mapped in the UI layer.
  final String icon;

  /// Short study notes shown from the topic screen.
  final List<StudyNote> notes;

  factory QuizCategory.fromJson(Map<String, dynamic> json) {
    return QuizCategory(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      icon: json['icon'] as String? ?? 'school',
      notes: ((json['notes'] as List<dynamic>?) ?? const [])
          .map(
            (e) => StudyNote(
              title: (e as Map<String, dynamic>)['title'] as String,
              body: e['body'] as String,
            ),
          )
          .toList(),
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
    );
  }
}

class StudyNote {
  const StudyNote({required this.title, required this.body});
  final String title;
  final String body;
}
