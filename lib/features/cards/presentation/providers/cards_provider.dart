import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/card.dart';
import '../../data/card_repository.dart';

final cardRepositoryProvider = Provider<CardRepository>((ref) {
  return CardRepository();
});

final cardsByDeckProvider =
    FutureProvider.family<List<StudyCard>, int>((ref, deckId) async {
  final repo = ref.watch(cardRepositoryProvider);
  return repo.getByDeck(deckId);
});

final dueCardsProvider =
    FutureProvider.family<List<StudyCard>, int?>((ref, deckId) async {
  final repo = ref.watch(cardRepositoryProvider);
  return repo.getDueCards(deckId: deckId);
});
