import '../../../shared/models/card.dart';
import '../../cards/data/card_repository.dart';
import '../models/exercise_type.dart';
import '../models/practice_config.dart';
import '../models/practice_question.dart';
import 'cloze_exercise.dart';
import 'typing_exercise.dart';

const mixedExerciseOrder = [
  ExerciseType.flashcards,
  ExerciseType.cloze,
  ExerciseType.typing,
  ExerciseType.conjugation,
];

const mixedConjugationPersons = [
  'ich',
  'du',
  'er/sie/es',
  'wir',
  'ihr',
  'sie/Sie',
];

class MixedPracticeTask {
  final ExerciseType type;
  final StudyCard card;
  final PracticeQuestion? question;
  final String? tense;
  final Map<String, String>? forms;

  MixedPracticeTask.flashcard(this.card)
      : type = ExerciseType.flashcards,
        question = null,
        tense = null,
        forms = null;

  MixedPracticeTask.question(this.type, this.question)
      : assert(type == ExerciseType.cloze || type == ExerciseType.typing),
        card = question!.card,
        tense = null,
        forms = null;

  MixedPracticeTask.conjugation({
    required this.card,
    required this.tense,
    required this.forms,
  })  : type = ExerciseType.conjugation,
        question = null;
}

class MixedPracticePlan {
  final List<MixedPracticeTask> tasks;

  const MixedPracticePlan(this.tasks);

  bool get isEmpty => tasks.isEmpty;

  Map<ExerciseType, int> get counts {
    final result = {for (final type in mixedExerciseOrder) type: 0};
    for (final task in tasks) {
      result[task.type] = (result[task.type] ?? 0) + 1;
    }
    return result;
  }
}

class MixedPracticePlanner {
  const MixedPracticePlanner({CardRepository? repository})
      : _repository = repository;

  final CardRepository? _repository;

  CardRepository get _repo => _repository ?? CardRepository();

  Future<MixedPracticePlan> buildPlan(PracticeConfig config) async {
    final target = config.sessionSize;
    final candidates = <ExerciseType, List<MixedPracticeTask>>{
      ExerciseType.flashcards: await _flashcardTasks(config, target),
      ExerciseType.cloze: await _clozeTasks(config, target),
      ExerciseType.typing: await _typingTasks(config, target),
      ExerciseType.conjugation: await _conjugationTasks(config, target),
    };

    final selected = _balancedSelection(candidates, target);
    selected.shuffle();
    return MixedPracticePlan(selected);
  }

  List<MixedPracticeTask> _balancedSelection(
    Map<ExerciseType, List<MixedPracticeTask>> candidates,
    int target,
  ) {
    for (final tasks in candidates.values) {
      tasks.shuffle();
    }

    final selected = <MixedPracticeTask>[];
    while (selected.length < target) {
      var added = false;
      for (final type in mixedExerciseOrder) {
        final tasks = candidates[type];
        if (tasks == null || tasks.isEmpty) continue;
        selected.add(tasks.removeLast());
        added = true;
        if (selected.length >= target) break;
      }
      if (!added) break;
    }
    return selected;
  }

  Future<List<MixedPracticeTask>> _flashcardTasks(
    PracticeConfig config,
    int target,
  ) async {
    final cards = await _repo.getSmartCards(
      deckId: config.deckId,
      limit: target * 2,
      masteredRatio: config.masteredRatio,
      newRatio: config.newRatio,
    );
    return cards.map(MixedPracticeTask.flashcard).toList();
  }

  Future<List<MixedPracticeTask>> _clozeTasks(
    PracticeConfig config,
    int target,
  ) async {
    final questions = await ClozeExercise(repository: _repo).generate(
      config.copyWith(
        sessionSize: target * 2,
        cardTypeFilter: CardType.sentence,
      ),
    );
    return questions
        .map((q) => MixedPracticeTask.question(ExerciseType.cloze, q))
        .toList();
  }

  Future<List<MixedPracticeTask>> _typingTasks(
    PracticeConfig config,
    int target,
  ) async {
    final questions = await TypingExercise(repository: _repo).generate(
      config.copyWith(
        sessionSize: target * 2,
        cardTypeFilter: CardType.noun,
      ),
    );
    return questions
        .map((q) => MixedPracticeTask.question(ExerciseType.typing, q))
        .toList();
  }

  Future<List<MixedPracticeTask>> _conjugationTasks(
    PracticeConfig config,
    int target,
  ) async {
    final verbs = await _repo.getSmartCards(
      deckId: config.deckId,
      limit: target * 2,
      masteredRatio: config.masteredRatio,
      newRatio: config.newRatio,
      type: CardType.verb,
    );

    final tasks = <MixedPracticeTask>[];
    for (final verb in verbs) {
      if (verb.id == null) continue;
      final conjs = await _repo.getConjugations(verb.id!);
      final byTense = <String, Map<String, String>>{};
      for (final c in conjs) {
        final person = c.person == 'er'
            ? 'er/sie/es'
            : (c.person == 'sie' ? 'sie/Sie' : c.person);
        byTense.putIfAbsent(c.tense, () => {})[person] = c.form;
      }

      for (final tense in const ['praesens', 'praeteritum', 'perfekt']) {
        var forms = byTense[tense];
        if (tense == 'perfekt' && (forms == null || forms.isEmpty)) {
          forms = await _generatedPerfektForms(verb);
        }
        if (forms == null || forms.isEmpty) continue;
        tasks.add(MixedPracticeTask.conjugation(
          card: verb,
          tense: tense,
          forms: forms,
        ));
      }
    }
    return tasks;
  }

  Future<Map<String, String>?> _generatedPerfektForms(StudyCard verb) async {
    if (verb.id == null) return null;
    final details = await _repo.getVerbDetails(verb.id!);
    if (details == null ||
        details.auxiliary == null ||
        details.stammformen == null) {
      return null;
    }

    final parts = details.stammformen!.split(RegExp(r'\s*[-–]\s*|\s*\|\s*'));
    final participle = parts.length >= 3 ? parts[2].trim() : '';
    if (participle.isEmpty) return null;

    final aux = details.auxiliary == 'sein'
        ? ['bin', 'bist', 'ist', 'sind', 'seid', 'sind']
        : ['habe', 'hast', 'hat', 'haben', 'habt', 'haben'];
    return {
      for (var i = 0; i < mixedConjugationPersons.length; i++)
        mixedConjugationPersons[i]: '${aux[i]} $participle',
    };
  }
}
