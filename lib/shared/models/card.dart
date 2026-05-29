enum CardType {
  sentence,
  verb,
  noun,
  preposition;

  String toDb() => name;

  static CardType fromDb(String value) => CardType.values
      .firstWhere((e) => e.name == value, orElse: () => CardType.sentence);
}

class StudyCard {
  final int? id;
  final int deckId;
  final CardType type;
  final String front;
  final String back;
  final String? example;
  final String? notes;
  final int createdAt;

  // Joined data (optional):
  final ReviewData? review;

  const StudyCard({
    this.id,
    required this.deckId,
    required this.type,
    required this.front,
    required this.back,
    this.example,
    this.notes,
    required this.createdAt,
    this.review,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'deck_id': deckId,
        'type': type.toDb(),
        'front': front,
        'back': back,
        'example': example,
        'notes': notes,
        'created_at': createdAt,
      };

  factory StudyCard.fromMap(Map<String, dynamic> map) => StudyCard(
        id: map['id'] as int?,
        deckId: map['deck_id'] as int,
        type: CardType.fromDb(map['type'] as String),
        front: map['front'] as String,
        back: map['back'] as String,
        example: map['example'] as String?,
        notes: map['notes'] as String?,
        createdAt: map['created_at'] as int,
      );

  StudyCard copyWith({
    int? id,
    int? deckId,
    CardType? type,
    String? front,
    String? back,
    String? example,
    String? notes,
    int? createdAt,
    ReviewData? review,
  }) =>
      StudyCard(
        id: id ?? this.id,
        deckId: deckId ?? this.deckId,
        type: type ?? this.type,
        front: front ?? this.front,
        back: back ?? this.back,
        example: example ?? this.example,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        review: review ?? this.review,
      );
}

class ReviewData {
  final int cardId;
  final double easeFactor;
  final int interval;
  final int repetitions;
  final int dueDate;
  final int? lastReviewed;
  final String status; // new | learning | mastered

  const ReviewData({
    required this.cardId,
    this.easeFactor = 2.5,
    this.interval = 0,
    this.repetitions = 0,
    required this.dueDate,
    this.lastReviewed,
    this.status = 'new',
  });

  Map<String, dynamic> toMap() => {
        'card_id': cardId,
        'ease_factor': easeFactor,
        'interval': interval,
        'repetitions': repetitions,
        'due_date': dueDate,
        'last_reviewed': lastReviewed,
        'status': status,
      };

  factory ReviewData.fromMap(Map<String, dynamic> map) => ReviewData(
        cardId: map['card_id'] as int,
        easeFactor: (map['ease_factor'] as num).toDouble(),
        interval: map['interval'] as int,
        repetitions: map['repetitions'] as int,
        dueDate: map['due_date'] as int,
        lastReviewed: map['last_reviewed'] as int?,
        status: map['status'] as String,
      );

  bool get isDue =>
      DateTime.fromMillisecondsSinceEpoch(dueDate).isBefore(DateTime.now()) ||
      _isSameDay(DateTime.fromMillisecondsSinceEpoch(dueDate), DateTime.now());

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
