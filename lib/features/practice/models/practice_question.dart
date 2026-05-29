import '../../../shared/models/card.dart';

/// A single-input practice question produced by a [PracticeExercise].
///
/// The shared [PracticeSessionScreen] only needs the [card] (for result
/// logging + translation hints) and the canonical [answer]. Each exercise puts
/// its own render payload in [extra] (e.g. [ClozeParts] for fill-the-gap).
class PracticeQuestion {
  final StudyCard card;

  /// The text shown as the main prompt (e.g. the German word for typing).
  final String prompt;

  /// The canonical expected answer — used for the default display on
  /// wrong/override. Validation lives in [PracticeExercise.check].
  final String answer;

  /// Optional hint / example shown under the prompt.
  final String? hint;

  /// Exercise-specific render payload, cast by the owning exercise.
  final Object? extra;

  const PracticeQuestion({
    required this.card,
    required this.prompt,
    required this.answer,
    this.hint,
    this.extra,
  });
}

/// Render payload for a cloze (fill-the-gap) question: the example sentence
/// split around the blanked-out word.
class ClozeParts {
  final String before;
  final String after;
  final String blank; // the original (correct) word, preserving its casing

  const ClozeParts({
    required this.before,
    required this.after,
    required this.blank,
  });
}
