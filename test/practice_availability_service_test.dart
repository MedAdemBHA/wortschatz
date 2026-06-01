import 'package:flutter_test/flutter_test.dart';
import 'package:wortschatz/features/cards/data/card_repository.dart';
import 'package:wortschatz/features/decks/data/deck_repository.dart';
import 'package:wortschatz/features/practice/logic/practice_availability_service.dart';
import 'package:wortschatz/features/practice/models/exercise_type.dart';
import 'package:wortschatz/features/practice/models/practice_mode.dart';
import 'package:wortschatz/shared/models/card.dart';
import 'package:wortschatz/shared/models/card_details.dart';
import 'package:wortschatz/shared/models/deck.dart';

void main() {
  test('verb deck is enabled for conjugation only', () async {
    final service = _service(
      decks: [_deck(1, 'Verbs')],
      cards: [_card(1, 1, CardType.verb, 'machen')],
    );

    final conjugation = await service.availabilityFor(
      mode: PracticeMode.verbs,
      exercise: ExerciseType.conjugation,
    );
    final phrases = await service.availabilityFor(
      mode: PracticeMode.phrases,
      exercise: ExerciseType.cloze,
    );
    final vocabulary = await service.availabilityFor(
      mode: PracticeMode.vocabulary,
      exercise: ExerciseType.typing,
    );

    expect(conjugation.countForDeck(1), 1);
    expect(phrases.countForDeck(1), 0);
    expect(vocabulary.countForDeck(1), 0);
  });

  test('preposition deck is disabled for conjugation', () async {
    final service = _service(
      decks: [_deck(1, 'Prepositions')],
      cards: [_card(1, 1, CardType.preposition, 'mit')],
    );

    final availability = await service.availabilityFor(
      mode: PracticeMode.verbs,
      exercise: ExerciseType.conjugation,
    );

    expect(availability.countForDeck(1), 0);
    expect(availability.allCount, 0);
  });

  test('all decks count sums usable cards for the current mode', () async {
    final service = _service(
      decks: [_deck(1, 'Phrases'), _deck(2, 'More Phrases')],
      cards: [
        _card(1, 1, CardType.sentence, 'Guten Morgen'),
        _card(2, 2, CardType.sentence, 'Gute Nacht'),
        _card(3, 2, CardType.noun, 'der Tisch'),
      ],
    );

    final availability = await service.availabilityFor(
      mode: PracticeMode.phrases,
      exercise: ExerciseType.cloze,
    );

    expect(availability.countForDeck(1), 1);
    expect(availability.countForDeck(2), 1);
    expect(availability.allCount, 2);
  });

  test('mixed availability counts unique cards without double counting',
      () async {
    final service = _service(
      decks: [_deck(1, 'Mixed')],
      cards: [
        _card(1, 1, CardType.sentence, 'Guten Morgen'),
        _card(2, 1, CardType.noun, 'der Tisch'),
        _card(3, 1, CardType.verb, 'machen'),
        _card(4, 1, CardType.preposition, 'mit'),
      ],
    );

    final availability = await service.availabilityFor(
      mode: PracticeMode.mixed,
      exercise: ExerciseType.mixed,
    );

    expect(availability.countForDeck(1), 4);
    expect(availability.allCount, 4);
  });
}

PracticeAvailabilityService _service({
  required List<Deck> decks,
  required List<StudyCard> cards,
}) {
  return PracticeAvailabilityService(
    deckRepository: _FakeDeckRepository(decks),
    cardRepository: _FakeCardRepository(cards),
  );
}

Deck _deck(int id, String name) => Deck(
      id: id,
      name: name,
      color: 0xFF2563EB,
      icon: '📚',
      createdAt: id,
      updatedAt: id,
    );

StudyCard _card(int id, int deckId, CardType type, String front) {
  return StudyCard(
    id: id,
    deckId: deckId,
    type: type,
    front: front,
    back: 'translation',
    createdAt: id,
    review: ReviewData(
      cardId: id,
      dueDate: DateTime.now().millisecondsSinceEpoch,
      status: 'new',
    ),
  );
}

class _FakeDeckRepository extends DeckRepository {
  final List<Deck> decks;

  _FakeDeckRepository(this.decks);

  @override
  Future<List<Deck>> getAll() async => decks;
}

class _FakeCardRepository extends CardRepository {
  final List<StudyCard> cards;

  _FakeCardRepository(this.cards);

  @override
  Future<List<StudyCard>> getByDeck(int deckId) async {
    return cards.where((card) => card.deckId == deckId).toList();
  }

  @override
  Future<List<VerbConjugation>> getConjugations(int cardId) async {
    final card = cards.firstWhere((card) => card.id == cardId);
    if (card.type != CardType.verb) return [];
    return [
      VerbConjugation(
        cardId: cardId,
        tense: 'praesens',
        person: 'ich',
        form: 'mache',
      ),
    ];
  }
}
