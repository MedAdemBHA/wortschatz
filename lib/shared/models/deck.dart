class Deck {
  final int? id;
  final String name;
  final String? description;
  final int color;
  final String icon;
  final int createdAt;
  final int updatedAt;

  // Optional, populated by queries with joins:
  final int? totalCards;
  final int? dueCards;
  final int? masteredCards;

  const Deck({
    this.id,
    required this.name,
    this.description,
    required this.color,
    required this.icon,
    required this.createdAt,
    required this.updatedAt,
    this.totalCards,
    this.dueCards,
    this.masteredCards,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'description': description,
        'color': color,
        'icon': icon,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory Deck.fromMap(Map<String, dynamic> map) => Deck(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String?,
        color: map['color'] as int,
        icon: map['icon'] as String,
        createdAt: map['created_at'] as int,
        updatedAt: map['updated_at'] as int,
        totalCards: map['total_cards'] as int?,
        dueCards: map['due_cards'] as int?,
        masteredCards: map['mastered_cards'] as int?,
      );

  Deck copyWith({
    int? id,
    String? name,
    String? description,
    int? color,
    String? icon,
    int? createdAt,
    int? updatedAt,
    int? totalCards,
    int? dueCards,
    int? masteredCards,
  }) =>
      Deck(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        color: color ?? this.color,
        icon: icon ?? this.icon,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        totalCards: totalCards ?? this.totalCards,
        dueCards: dueCards ?? this.dueCards,
        masteredCards: masteredCards ?? this.masteredCards,
      );
}
