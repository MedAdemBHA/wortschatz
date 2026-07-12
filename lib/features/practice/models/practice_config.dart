import '../../../shared/models/card.dart';

enum PracticePreset { focusNew, balanced, revision, deepReview }

class PracticeConfig {
  final int? deckId;
  final String? deckName;
  final int sessionSize;
  final PracticePreset preset;
  final CardType? cardTypeFilter;

  /// Production practice: show the native translation and ask for the German.
  final bool reverse;

  const PracticeConfig({
    this.deckId,
    this.deckName,
    this.sessionSize = 20,
    this.preset = PracticePreset.balanced,
    this.cardTypeFilter,
    this.reverse = false,
  });

  double get newRatio => const {
        PracticePreset.focusNew: 0.60,
        PracticePreset.balanced: 0.30,
        PracticePreset.revision: 0.10,
        PracticePreset.deepReview: 0.00,
      }[preset]!;

  double get masteredRatio => const {
        PracticePreset.focusNew: 0.10,
        PracticePreset.balanced: 0.20,
        PracticePreset.revision: 0.35,
        PracticePreset.deepReview: 0.70,
      }[preset]!;

  PracticeConfig copyWith({
    int? deckId,
    String? deckName,
    int? sessionSize,
    PracticePreset? preset,
    CardType? cardTypeFilter,
    bool? reverse,
    bool clearDeck = false,
  }) =>
      PracticeConfig(
        deckId: clearDeck ? null : (deckId ?? this.deckId),
        deckName: clearDeck ? null : (deckName ?? this.deckName),
        sessionSize: sessionSize ?? this.sessionSize,
        preset: preset ?? this.preset,
        cardTypeFilter: cardTypeFilter ?? this.cardTypeFilter,
        reverse: reverse ?? this.reverse,
      );
}
