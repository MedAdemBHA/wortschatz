import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/card.dart';
import '../../cards/data/card_repository.dart';
import '../models/exercise_type.dart';
import '../models/practice_config.dart';
import '../models/practice_question.dart';
import '../presentation/widgets/practice_prompt_card.dart';
import 'practice_exercise.dart';

/// Fill-the-gap: the card's front word is blanked out inside its example
/// sentence and the learner types the missing word. Used by the Phrases tile.
///
/// Cards whose example doesn't contain the front word are unusable; this
/// exercise fetches a generous pool and **backfills** so the session reaches
/// the requested size instead of silently truncating.
class ClozeExercise extends PracticeExercise {
  const ClozeExercise();

  @override
  ExerciseType get type => ExerciseType.cloze;

  @override
  String title(AppStrings s) => s.practiceCloze;

  @override
  String get emptyEmoji => '📝';

  @override
  Color get accentColor => AppColors.success;

  @override
  Future<List<PracticeQuestion>> generate(PracticeConfig? config) async {
    final repo = CardRepository();
    final target = config?.sessionSize ?? 20;
    final List<StudyCard> pool;
    if (config != null) {
      // Over-fetch so we can backfill past unusable cards.
      pool = await repo.getSmartCards(
        deckId: config.deckId,
        limit: target * 4 < 60 ? 60 : target * 4,
        masteredRatio: config.masteredRatio,
        newRatio: config.newRatio,
        type: config.cardTypeFilter,
      );
    } else {
      pool = await repo.getAllCards();
    }

    final questions = <PracticeQuestion>[];
    for (final card in pool) {
      final example = card.example;
      if (example == null || example.isEmpty) continue;
      final front = card.front.trim();
      if (front.isEmpty) continue;

      final idx = example.toLowerCase().indexOf(front.toLowerCase());
      if (idx == -1) continue;

      final original = example.substring(idx, idx + front.length);
      questions.add(PracticeQuestion(
        card: card,
        prompt: example,
        answer: original,
        extra: ClozeParts(
          before: example.substring(0, idx),
          after: example.substring(idx + front.length),
          blank: original,
        ),
      ));
    }

    questions.shuffle();
    return questions.take(target).toList();
  }

  @override
  bool check(PracticeQuestion question, String input) =>
      input.trim().toLowerCase() == question.answer.trim().toLowerCase();

  @override
  InputSpec inputSpec(BuildContext context, PracticeQuestion question) =>
      InputSpec(hintText: context.strings.typeGermanHint);

  @override
  Widget buildPrompt(
    BuildContext context,
    PracticeQuestion question,
    PromptRenderState state,
  ) {
    final s = context.strings;
    final parts = question.extra as ClozeParts;

    final defaultText =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87;
    final Color blankColor = state.submitted
        ? (state.correct ? AppColors.success : AppColors.error)
        : AppColors.success;

    return PracticePromptCard(
      accent: accentColor,
      badge: PromptBadge(label: '📝 ${s.practiceCloze}', accent: accentColor),
      footer: PromptHintPill(
        icon: Icons.translate_rounded,
        text: question.card.back,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(fontSize: 24, color: defaultText, height: 1.6),
            children: [
              TextSpan(text: parts.before),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                  decoration: BoxDecoration(
                    color: blankColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: blankColor),
                  ),
                  child: Text(
                    state.submitted ? parts.blank : '_____',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: blankColor,
                    ),
                  ),
                ),
              ),
              TextSpan(text: parts.after),
            ],
          ),
        ),
      ),
    );
  }
}
