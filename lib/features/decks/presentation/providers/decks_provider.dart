import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/deck.dart';
import '../../data/deck_repository.dart';

final deckRepositoryProvider = Provider<DeckRepository>((ref) {
  return DeckRepository();
});

final decksProvider = FutureProvider<List<Deck>>((ref) async {
  final repo = ref.watch(deckRepositoryProvider);
  return repo.getAll();
});

final deckByIdProvider = FutureProvider.family<Deck?, int>((ref, id) async {
  final repo = ref.watch(deckRepositoryProvider);
  return repo.getById(id);
});

class DecksNotifier extends StateNotifier<AsyncValue<List<Deck>>> {
  DecksNotifier(this._repo) : super(const AsyncValue.loading()) {
    refresh();
  }

  final DeckRepository _repo;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final decks = await _repo.getAll();
      state = AsyncValue.data(decks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createDeck({
    required String name,
    String? description,
    required int color,
    required String icon,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final deck = Deck(
      name: name,
      description: description,
      color: color,
      icon: icon,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.insert(deck);
    await refresh();
  }

  Future<void> updateDeck(Deck deck) async {
    await _repo.update(deck);
    await refresh();
  }

  Future<void> deleteDeck(int id) async {
    await _repo.delete(id);
    await refresh();
  }
}

final decksNotifierProvider =
    StateNotifierProvider<DecksNotifier, AsyncValue<List<Deck>>>((ref) {
  return DecksNotifier(ref.watch(deckRepositoryProvider));
});
