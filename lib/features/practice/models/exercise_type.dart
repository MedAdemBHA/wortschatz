/// The distinct interaction styles a practice session can use.
///
/// Content tiles in the practice hub map to one or more of these. Each
/// single-input type (typing, cloze) is implemented as a [PracticeExercise]
/// strategy driving the shared session screen; [conjugation] and [flashcards]
/// have their own dedicated screens.
enum ExerciseType {
  flashcards,
  cloze,
  typing,
  conjugation,
  stammformen,
  speaking,
  gender;

  /// The route this interaction navigates to.
  String get route {
    switch (this) {
      case ExerciseType.flashcards:
        return '/review';
      case ExerciseType.cloze:
        return '/practice/cloze';
      case ExerciseType.typing:
        return '/practice/typing';
      case ExerciseType.conjugation:
        return '/practice/conjugation';
      case ExerciseType.stammformen:
        return '/practice/stammformen';
      case ExerciseType.speaking:
        return '/practice/speaking';
      case ExerciseType.gender:
        return '/practice/gender';
    }
  }
}
