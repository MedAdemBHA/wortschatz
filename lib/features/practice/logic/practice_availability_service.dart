import '../../../shared/models/card.dart';
import '../../cards/data/card_repository.dart';
import '../../decks/data/deck_repository.dart';
import '../models/exercise_type.dart';
import '../models/practice_mode.dart';

class PracticeAvailability {
  final int allCount;
  final Map<int, int> deckCounts;

  const PracticeAvailability({
    required this.allCount,
    required this.deckCounts,
  });

  int countForDeck(int? deckId) =>
      deckId == null ? allCount : (deckCounts[deckId] ?? 0);
}

class PracticeAvailabilityService {
  const PracticeAvailabilityService({
    CardRepository? cardRepository,
    DeckRepository? deckRepository,
  })  : _cardRepository = cardRepository,
        _deckRepository = deckRepository;

  final CardRepository? _cardRepository;
  final DeckRepository? _deckRepository;

  CardRepository get _cards => _cardRepository ?? CardRepository();
  DeckRepository get _decks => _deckRepository ?? DeckRepository();

  Future<PracticeAvailability> availabilityFor({
    required PracticeMode mode,
    required ExerciseType exercise,
  }) async {
    final decks = await _decks.getAll();
    final deckCounts = <int, int>{};

    for (final deck in decks) {
      final id = deck.id;
      if (id == null) continue;
      deckCounts[id] = await _usableCount(
        deckId: id,
        mode: mode,
        exercise: exercise,
      );
    }

    return PracticeAvailability(
      allCount: deckCounts.values.fold(0, (sum, count) => sum + count),
      deckCounts: deckCounts,
    );
  }

  Future<int> _usableCount({
    required int deckId,
    required PracticeMode mode,
    required ExerciseType exercise,
  }) async {
    switch (exercise) {
      case ExerciseType.flashcards:
        return _cardCount(deckId: deckId, type: mode.cardType);
      case ExerciseType.cloze:
        return _cardCount(deckId: deckId, type: CardType.sentence);
      case ExerciseType.typing:
        return _cardCount(deckId: deckId, type: CardType.noun);
      case ExerciseType.conjugation:
        return _usableVerbCount(deckId);
      case ExerciseType.mixed:
        return _mixedUsableCount(deckId);
    }
  }

  Future<int> _cardCount({required int deckId, CardType? type}) async {
    final cards = await _cards.getByDeck(deckId);
    if (type == null) return cards.length;
    return cards.where((card) => card.type == type).length;
  }

  Future<int> _mixedUsableCount(int deckId) async {
    final flashcards = await _cardCount(deckId: deckId);
    final cloze = await _cardCount(deckId: deckId, type: CardType.sentence);
    final typing = await _cardCount(deckId: deckId, type: CardType.noun);
    final conjugation = await _usableVerbCount(deckId);
    return flashcards + cloze + typing + conjugation;
  }

  Future<int> _usableVerbCount(int deckId) async {
    final cards = await _cards.getByDeck(deckId);
    var count = 0;
    for (final card in cards.where((card) => card.type == CardType.verb)) {
      if (await _hasUsableConjugation(card)) count++;
    }
    return count;
  }

  Future<bool> _hasUsableConjugation(StudyCard card) async {
    final id = card.id;
    if (id == null) return false;
    final conjs = await _cards.getConjugations(id);
    if (conjs.isNotEmpty) return true;

    final details = await _cards.getVerbDetails(id);
    if (details == null ||
        details.auxiliary == null ||
        details.stammformen == null) {
      return false;
    }
    final parts = details.stammformen!.split(RegExp(r'\s*[-–]\s*|\s*\|\s*'));
    return parts.length >= 3 && parts[2].trim().isNotEmpty;
  }
}
