import 'package:flutter_test/flutter_test.dart';
import 'package:wortschatz/features/cards/data/card_repository.dart';
import 'package:wortschatz/features/practice/logic/mixed_practice_planner.dart';
import 'package:wortschatz/features/practice/models/exercise_type.dart';
import 'package:wortschatz/features/practice/models/practice_config.dart';
import 'package:wortschatz/shared/models/card.dart';
import 'package:wortschatz/shared/models/card_details.dart';

void main() {
  test('balanced mixed plan uses every available exercise type', () async {
    final repo = _FakeCardRepository([
      _card(1, CardType.sentence, 'Ich esse Brot', 'I eat bread'),
      _card(2, CardType.sentence, 'Guten Morgen', 'Good morning'),
      _card(3, CardType.noun, 'der Tisch', 'table'),
      _card(4, CardType.noun, 'die Lampe', 'lamp'),
      _card(5, CardType.verb, 'machen', 'to do'),
      _card(6, CardType.verb, 'lernen', 'to learn'),
    ]);

    final plan = await MixedPracticePlanner(repository: repo).buildPlan(
      const PracticeConfig(sessionSize: 8),
    );

    expect(plan.tasks, hasLength(8));
    expect(plan.counts[ExerciseType.flashcards], 2);
    expect(plan.counts[ExerciseType.cloze], 2);
    expect(plan.counts[ExerciseType.typing], 2);
    expect(plan.counts[ExerciseType.conjugation], 2);
  });

  test('mixed plan skips unavailable exercise types and backfills', () async {
    final repo = _FakeCardRepository([
      _card(1, CardType.noun, 'der Tisch', 'table'),
      _card(2, CardType.noun, 'die Lampe', 'lamp'),
      _card(3, CardType.noun, 'das Buch', 'book'),
    ]);

    final plan = await MixedPracticePlanner(repository: repo).buildPlan(
      const PracticeConfig(sessionSize: 5),
    );

    expect(plan.tasks, hasLength(5));
    expect(plan.counts[ExerciseType.cloze], 0);
    expect(plan.counts[ExerciseType.conjugation], 0);
    expect(plan.counts[ExerciseType.flashcards], greaterThan(0));
    expect(plan.counts[ExerciseType.typing], greaterThan(0));
  });

  test('mixed plan respects selected deck filter', () async {
    final repo = _FakeCardRepository([
      _card(1, CardType.sentence, 'Ich esse Brot', 'I eat bread', deckId: 1),
      _card(2, CardType.noun, 'der Tisch', 'table', deckId: 1),
      _card(3, CardType.verb, 'machen', 'to do', deckId: 1),
      _card(4, CardType.sentence, 'Guten Morgen', 'Good morning', deckId: 2),
      _card(5, CardType.noun, 'die Lampe', 'lamp', deckId: 2),
      _card(6, CardType.verb, 'lernen', 'to learn', deckId: 2),
    ]);

    final plan = await MixedPracticePlanner(repository: repo).buildPlan(
      const PracticeConfig(deckId: 1, sessionSize: 6),
    );

    expect(plan.tasks, isNotEmpty);
    expect(plan.tasks.every((task) => task.card.deckId == 1), isTrue);
  });

  test('mixed plan respects session size when enough tasks exist', () async {
    final repo = _FakeCardRepository([
      for (var i = 1; i <= 8; i++)
        _card(i, CardType.sentence, 'Phrase $i Brot', 'phrase $i'),
      for (var i = 9; i <= 16; i++)
        _card(i, CardType.noun, 'der Begriff $i', 'word $i'),
      for (var i = 17; i <= 20; i++)
        _card(i, CardType.verb, 'verb$i', 'verb $i'),
    ]);

    final plan = await MixedPracticePlanner(repository: repo).buildPlan(
      const PracticeConfig(sessionSize: 10),
    );

    expect(plan.tasks, hasLength(10));
  });
}

StudyCard _card(
  int id,
  CardType type,
  String front,
  String back, {
  int deckId = 1,
}) {
  return StudyCard(
    id: id,
    deckId: deckId,
    type: type,
    front: front,
    back: back,
    createdAt: id,
    review: ReviewData(
      cardId: id,
      dueDate: DateTime.now().millisecondsSinceEpoch,
      status: 'new',
    ),
  );
}

class _FakeCardRepository extends CardRepository {
  final List<StudyCard> cards;

  _FakeCardRepository(this.cards);

  @override
  Future<List<StudyCard>> getSmartCards({
    int? deckId,
    int limit = 20,
    double masteredRatio = 0.20,
    double newRatio = 0.30,
    CardType? type,
  }) async {
    return _filtered(deckId: deckId, type: type).take(limit).toList();
  }

  @override
  Future<List<StudyCard>> getByDeck(int deckId) async {
    return _filtered(deckId: deckId).toList();
  }

  @override
  Future<List<StudyCard>> getAllCards({CardType? type}) async {
    return _filtered(type: type).toList();
  }

  @override
  Future<List<VerbConjugation>> getConjugations(int cardId) async {
    final card = cards.firstWhere((c) => c.id == cardId);
    if (card.type != CardType.verb) return [];
    return [
      for (final tense in const ['praesens', 'praeteritum', 'perfekt'])
        for (final person in mixedConjugationPersons)
          VerbConjugation(
            cardId: cardId,
            tense: tense,
            person: person,
            form: '$person-$tense-${card.front}',
          ),
    ];
  }

  Iterable<StudyCard> _filtered({int? deckId, CardType? type}) {
    return cards.where((card) {
      if (deckId != null && card.deckId != deckId) return false;
      if (type != null && card.type != type) return false;
      return true;
    });
  }
}
