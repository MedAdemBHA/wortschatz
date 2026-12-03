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
  const ClozeExercise({CardRepository? repository}) : _repository = repository;

  final CardRepository? _repository;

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
    final repo = _repository ?? CardRepository();
    final target = config?.sessionSize ?? 20;
    final List<StudyCard> pool;
    if (config?.deckId != null) {
      pool = (await repo.getByDeck(config!.deckId!))
          .where((card) =>
              config.cardTypeFilter == null ||
              card.type == config.cardTypeFilter)
          .toList();
      pool.shuffle();
    } else if (config != null) {
      pool = await repo.getAllCards(type: config.cardTypeFilter);
    } else {
      pool = await repo.getAllCards();
    }

    final questions = <PracticeQuestion>[];
    for (final card in pool) {
      final front = card.front.trim();
      if (front.isEmpty) continue;

      if (card.type == CardType.sentence ||
          card.example == null ||
          card.example!.trim().isEmpty) {
        // For sentences/phrases (or cards without a separate example sentence),
        // the front phrase itself is the target sentence we want to blank a word from.
        final blank = _selectBlankWord(front);
        if (blank.isEmpty) continue;

        // Strip brackets/braces from the display sentence
        final displaySentence =
            front.replaceAll('[$blank]', blank).replaceAll('{$blank}', blank);

        final idx = displaySentence.toLowerCase().indexOf(blank.toLowerCase());
        if (idx == -1) continue;

        final original = displaySentence.substring(idx, idx + blank.length);
        questions.add(PracticeQuestion(
          card: card,
          prompt: displaySentence,
          answer: original,
          extra: ClozeParts(
            before: displaySentence.substring(0, idx),
            after: displaySentence.substring(idx + blank.length),
            blank: original,
          ),
        ));
      } else {
        // Standard vocabulary behavior: find card.front inside card.example
        final example = card.example!.trim();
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
    }

    questions.shuffle();
    return questions.take(target).toList();
  }

  String _selectBlankWord(String sentence) {
    // Check brackets first
    final bracketMatch = RegExp(r'\[([^\]\s]+)\]').firstMatch(sentence);
    if (bracketMatch != null) {
      return bracketMatch.group(1)!;
    }
    final curlyMatch = RegExp(r'\{([^\}\s]+)\}').firstMatch(sentence);
    if (curlyMatch != null) {
      return curlyMatch.group(1)!;
    }

    // Remove punctuation and split into words
    final cleaned = sentence.replaceAll(RegExp(r'[.,!?;\(\)]'), '');
    final words =
        cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';

    // German stop words list
    const stopWords = {
      'ich',
      'du',
      'er',
      'sie',
      'es',
      'wir',
      'ihr',
      'ist',
      'sind',
      'bin',
      'bist',
      'war',
      'und',
      'der',
      'die',
      'das',
      'ein',
      'eine',
      'einen',
      'einem',
      'einer',
      'eines',
      'in',
      'im',
      'an',
      'am',
      'zu',
      'zur',
      'zum',
      'auf',
      'mit',
      'von',
      'aus',
      'bei',
      'nach',
      'für',
      'um',
      'über',
      'unter',
      'vor',
      'neben',
      'zwischen',
      'dem',
      'den',
      'des',
      'ihnen',
      'mein',
      'dein',
      'sein',
      'unser',
      'euer',
      'mich',
      'dich',
      'sich',
      'uns',
      'euch',
      'ja',
      'nein',
      'wie',
      'wo',
      'was',
      'wer',
      'woher',
      'warum',
      'wann'
    };

    // Filter out stop words
    final candidates =
        words.where((w) => !stopWords.contains(w.toLowerCase())).toList();

    if (candidates.isNotEmpty) {
      // Return the longest candidate to make it an interesting word to guess
      candidates.sort((a, b) => b.length.compareTo(a.length));
      return candidates.first;
    }

    // Fallback to the longest word in the sentence
    words.sort((a, b) => b.length.compareTo(a.length));
    return words.first;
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
