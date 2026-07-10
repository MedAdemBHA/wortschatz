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
      final front = card.front.trim();
      if (front.isEmpty) continue;

      if (card.type == CardType.sentence || card.example == null || card.example!.trim().isEmpty) {
        // For sentences/phrases (or cards without a separate example sentence),
        // the front phrase itself is the target sentence we want to blank a word from.
        final blank = _selectBlankWord(front);
        if (blank.isEmpty) continue;

        // Strip brackets/braces from the display sentence
        final displaySentence = front
            .replaceAll('[$blank]', blank)
            .replaceAll('{$blank}', blank);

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
    // An explicitly bracketed word always wins: "Der Kuchen [bäckt] seit..."
    final bracketMatch = RegExp(r'\[([^\]\s]+)\]').firstMatch(sentence);
    if (bracketMatch != null) {
      return bracketMatch.group(1)!;
    }
    final curlyMatch = RegExp(r'\{([^\}\s]+)\}').firstMatch(sentence);
    if (curlyMatch != null) {
      return curlyMatch.group(1)!;
    }

    final isQuestionOrCommand =
        sentence.trimRight().endsWith('?') || sentence.trimRight().endsWith('!');

    // Remove punctuation and split into words
    final cleaned = sentence.replaceAll(RegExp(r'[.,!?;\(\)]'), '');
    final words =
        cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';

    // German stop words: pronouns, articles, prepositions, particles, plus
    // auxiliaries and modals (blanking "hat" in a Perfekt sentence teaches
    // nothing).
    const stopWords = {
      'ich', 'du', 'er', 'sie', 'es', 'wir', 'ihr', 'und', 'der', 'die',
      'das', 'ein', 'eine', 'einen', 'einem', 'einer', 'eines', 'in', 'im',
      'an', 'am', 'zu', 'zur', 'zum', 'auf', 'mit', 'von', 'aus', 'bei',
      'nach', 'für', 'um', 'über', 'unter', 'vor', 'neben', 'zwischen',
      'seit', 'ohne', 'gegen', 'durch', 'bis', 'beim', 'vom', 'ins',
      'wegen', 'trotz', 'während',
      'dem', 'den', 'des', 'ihnen', 'unser', 'euer',
      'mein', 'meine', 'meinen', 'meinem', 'meiner',
      'dein', 'deine', 'deinen', 'deinem', 'deiner',
      'sein', 'seine', 'seinen', 'seinem', 'seiner',
      'ihre', 'ihren', 'ihrem', 'ihrer',
      'mich', 'dich', 'sich', 'uns', 'euch', 'ja', 'nein', 'wie', 'wo',
      'was', 'wer', 'woher', 'warum', 'wann', 'denn', 'doch', 'noch',
      'nicht', 'auch', 'nur', 'schon', 'aber', 'oder', 'dass', 'weil',
      'wenn', 'als',
      // Auxiliaries + modals
      'bin', 'bist', 'ist', 'sind', 'seid', 'war', 'warst', 'waren', 'wart',
      'habe', 'hast', 'hat', 'haben', 'habt', 'hatte', 'hattest', 'hatten',
      'hattet', 'werde', 'wirst', 'wird', 'werden', 'werdet', 'wurde',
      'wurden', 'kann', 'kannst', 'können', 'könnt', 'konnte', 'konnten',
      'muss', 'musst', 'müssen', 'müsst', 'musste', 'mussten', 'will',
      'willst', 'wollen', 'wollt', 'wollte', 'wollten', 'soll', 'sollst',
      'sollen', 'sollt', 'sollte', 'sollten', 'darf', 'darfst', 'dürfen',
      'dürft', 'durfte', 'durften', 'mag', 'magst', 'mögen', 'mögt',
      'möchte', 'möchtest', 'möchten',
    };

    // Score every non-stopword. German morphology makes the interesting word
    // — usually the content verb — easy to spot without real parsing: nouns
    // are capitalized, the finite verb follows the subject noun phrase, and
    // participles look like "ge...en/t" / "...iert" and sit at the end.
    String? best;
    var bestScore = -1;
    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final lower = word.toLowerCase();
      if (stopWords.contains(lower)) continue;
      if (word.length < 3) continue;

      var score = 0;
      if (word[0] == lower[0]) score += 3; // lowercase → verb/adj, not a noun
      if (i > 0) {
        final prev = words[i - 1];
        final prevIsNoun = prev[0] != prev.toLowerCase()[0] &&
            !stopWords.contains(prev.toLowerCase());
        if (prevIsNoun) score += 2; // right after the subject noun
      } else if (isQuestionOrCommand) {
        score += 2; // verb-first position
      }
      final looksLikeParticiple = (lower.startsWith('ge') &&
              (lower.endsWith('en') || lower.endsWith('t'))) ||
          lower.endsWith('iert');
      if (looksLikeParticiple && i >= words.length - 2) score += 3;

      if (score > bestScore ||
          (score == bestScore && word.length > (best?.length ?? 0))) {
        bestScore = score;
        best = word;
      }
    }
    if (best != null) return best;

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
