import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../models/exercise_type.dart';
import '../models/practice_config.dart';
import '../models/practice_question.dart';

/// State the session screen passes down so an exercise can render its prompt
/// differently before vs. after the answer is submitted.
class PromptRenderState {
  final bool submitted;
  final bool correct;
  const PromptRenderState({required this.submitted, required this.correct});
}

/// Configuration for the shared answer text field, supplied per question.
class InputSpec {
  final String hintText;
  final TextDirection direction;
  const InputSpec({required this.hintText, this.direction = TextDirection.ltr});
}

/// A single-input practice exercise (typing, cloze, …).
///
/// Each implementation owns its three distinct concerns — how it turns cards
/// into questions ([generate]), how it validates an answer ([check]), and how
/// it renders the prompt ([buildPrompt]) — while the shared
/// [PracticeSessionScreen] owns everything common (session lifecycle, progress
/// chrome, scoring, result dialog).
abstract class PracticeExercise {
  const PracticeExercise();

  ExerciseType get type;

  /// Title shown in the app bar / empty state.
  String title(AppStrings s);

  /// Emoji used in the empty state.
  String get emptyEmoji;

  /// Accent color for the progress bar / confirm button.
  Color get accentColor;

  /// Emoji shown on the success result dialog.
  String get successEmoji => '🎉';

  /// Whether the revealed correct answer reads left-to-right (German). Native
  /// translations (e.g. Arabic) set this to false so they render RTL.
  bool get answerLtr => true;

  /// Build the session's questions from [config], owning fetching, filtering
  /// and backfilling so the result reaches the requested session size whenever
  /// enough usable cards exist.
  Future<List<PracticeQuestion>> generate(PracticeConfig? config);

  /// Validate a typed [input] against [question]. Case-insensitive.
  bool check(PracticeQuestion question, String input);

  /// Render the inner prompt card body (distinct per exercise).
  Widget buildPrompt(
    BuildContext context,
    PracticeQuestion question,
    PromptRenderState state,
  );

  /// The answer field's hint + direction for [question].
  InputSpec inputSpec(BuildContext context, PracticeQuestion question);

  /// Shared helper: case-insensitive exact match, also accepting any of the
  /// `/`-separated alternatives in the expected answer.
  static bool matchesWithAlternatives(String expected, String input) {
    final answer = input.trim().toLowerCase();
    final target = expected.trim().toLowerCase();
    if (answer.isEmpty) return false;
    return answer == target ||
        target.split('/').map((s) => s.trim()).contains(answer);
  }
}
