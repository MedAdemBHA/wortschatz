import '../../../core/constants/app_strings.dart';
import '../../../shared/models/card.dart';
import 'exercise_type.dart';

/// A content-oriented practice mode shown on the practice hub. Each mode maps
/// to one card type and offers one or more interaction styles
/// ([ExerciseType]). When it offers more than one, the config sheet shows an
/// interaction selector.
enum PracticeMode {
  phrases(
    CardType.sentence,
    [ExerciseType.flashcards, ExerciseType.cloze, ExerciseType.speaking],
    '💬',
  ),
  verbs(
    CardType.verb,
    [ExerciseType.conjugation, ExerciseType.stammformen, ExerciseType.speaking],
    '⚡',
  ),
  vocabulary(
    CardType.noun,
    [ExerciseType.typing, ExerciseType.speaking, ExerciseType.gender],
    '📝',
  ),
  mixed(
    null,
    [ExerciseType.flashcards],
    '🔀',
  );

  final CardType? cardType;
  final List<ExerciseType> interactions;
  final String icon;

  const PracticeMode(this.cardType, this.interactions, this.icon);

  bool get hasChoice => interactions.length > 1;

  String title(AppStrings s) {
    switch (this) {
      case PracticeMode.phrases:
        return s.practicePhrases;
      case PracticeMode.verbs:
        return s.practiceVerbsConjugation;
      case PracticeMode.vocabulary:
        return s.practiceVocabulary;
      case PracticeMode.mixed:
        return s.practiceMixedReview;
    }
  }

  String description(AppStrings s) {
    switch (this) {
      case PracticeMode.phrases:
        return s.practicePhrasesDesc;
      case PracticeMode.verbs:
        return s.practiceVerbsConjugationDesc;
      case PracticeMode.vocabulary:
        return s.practiceVocabularyDesc;
      case PracticeMode.mixed:
        return s.practiceMixedReviewDesc;
    }
  }

  /// Label for an interaction within this mode (used by the selector).
  static String exerciseLabel(AppStrings s, ExerciseType type) {
    switch (type) {
      case ExerciseType.flashcards:
        return s.practiceCards;
      case ExerciseType.cloze:
        return s.practiceCloze;
      case ExerciseType.typing:
        return s.practiceTyping;
      case ExerciseType.conjugation:
        return s.conjugations;
      case ExerciseType.stammformen:
        return s.stammformen;
      case ExerciseType.speaking:
        return s.practiceSpeaking;
      case ExerciseType.gender:
        return s.practiceGenders;
    }
  }

  static String exerciseIcon(ExerciseType type) {
    switch (type) {
      case ExerciseType.flashcards:
        return '🎴';
      case ExerciseType.cloze:
        return '📝';
      case ExerciseType.typing:
        return '⌨️';
      case ExerciseType.conjugation:
        return '⚡';
      case ExerciseType.stammformen:
        return '📜';
      case ExerciseType.speaking:
        return '🎤';
      case ExerciseType.gender:
        return '🅰️';
    }
  }
}
