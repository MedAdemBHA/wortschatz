import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/review_repository.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository();
});

final statsProvider = FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getStats();
});

final streakProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getStreak();
});

final dailyReviewsProvider = FutureProvider<List<int>>((ref) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getDailyReviewCounts(days: 30);
});

final dailyActivity90Provider = FutureProvider<List<int>>((ref) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getDailyReviewCounts(days: 90);
});

final difficultCardsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(reviewRepositoryProvider);
  return repo.getDifficultCards(limit: 5);
});
