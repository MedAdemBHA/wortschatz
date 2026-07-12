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

/// Typing recall. Normal direction shows the German word/phrase and asks for
/// the translation (recognition); [reverse] shows the translation and asks
/// for the German (production). Works for any card type.
class TypingExercise extends PracticeExercise {
  final bool reverse;
  const TypingExercise({this.reverse = false});

  @override
  ExerciseType get type => ExerciseType.typing;

  @override
  String title(AppStrings s) => s.practiceTyping;

  @override
  String get emptyEmoji => '📭';

  @override
  Color get accentColor => AppColors.warning;

  // Normal: the answer is the native translation → render RTL-friendly.
  // Reverse: the answer is German → LTR.
  @override
  bool get answerLtr => reverse;

  @override
  Future<List<PracticeQuestion>> generate(PracticeConfig? config) async {
    final repo = CardRepository();
    final List<StudyCard> cards;
    if (config != null) {
      cards = await repo.getSmartCards(
        deckId: config.deckId,
        limit: config.sessionSize,
        masteredRatio: config.masteredRatio,
        newRatio: config.newRatio,
        type: config.cardTypeFilter,
      );
    } else {
      cards = (await repo.getAllCards()).take(20).toList();
    }
    return [
      for (final c in cards)
        PracticeQuestion(
          card: c,
          prompt: reverse ? c.back : c.front,
          answer: reverse ? c.front : c.back,
          hint: c.example,
        ),
    ];
  }

  @override
  bool check(PracticeQuestion question, String input) =>
      PracticeExercise.matchesWithAlternatives(question.answer, input);

  @override
  InputSpec inputSpec(BuildContext context, PracticeQuestion question) =>
      reverse
          ? InputSpec(hintText: context.strings.typeGermanHint)
          : InputSpec(hintText: context.strings.typeNativeHint);

  @override
  Widget buildPrompt(
    BuildContext context,
    PracticeQuestion question,
    PromptRenderState state,
  ) {
    final s = context.strings;
    final card = question.card;

    final promptText = Text(
      question.prompt,
      style: const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        height: 1.15,
      ),
      textAlign: TextAlign.center,
    );

    return PracticePromptCard(
      accent: accentColor,
      badge: PromptBadge(label: _typeLabel(s, card.type), accent: accentColor),
      trailing: Text(
        reverse ? s.inNative : s.inGerman,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      // In reverse mode the example sentence contains the German answer, so
      // showing it would give the answer away.
      footer: (!reverse && card.example != null && card.example!.isNotEmpty)
          ? PromptHintPill(
              icon: Icons.menu_book_rounded,
              text: card.example!,
              italic: true,
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: reverse
            ? promptText
            : Directionality(
                textDirection: TextDirection.ltr,
                child: promptText,
              ),
      ),
    );
  }
}

String _typeLabel(AppStrings s, CardType type) {
  switch (type) {
    case CardType.sentence:
      return '💬 ${s.phrase}';
    case CardType.verb:
      return '⚡ ${s.verb}';
    case CardType.noun:
      return '📝 ${s.noun}';
    case CardType.preposition:
      return '🔗 ${s.preposition}';
  }
}
