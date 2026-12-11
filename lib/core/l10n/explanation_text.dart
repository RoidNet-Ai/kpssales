import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import 'text_direction.dart';

/// The explanation text of a question.
class ExplanationText extends StatelessWidget {
  const ExplanationText(this.question, {super.key, this.style});
  final Question question;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text(isolateRun(question.explanation, Directionality.of(context)),
          style: style);
}
