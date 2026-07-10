import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../shared/models/card.dart';
import '../../../shared/models/card_details.dart';

class CardRepository {
  Future<Database> get _db async => DatabaseHelper.instance.database;

  /// Insert a card and create its initial review record.
  /// Optional details for verb/noun/preposition are saved in the appropriate table.
  Future<int> insertCard(
    StudyCard card, {
    VerbDetails? verbDetails,
    List<VerbConjugation>? conjugations,
    NounDetails? nounDetails,
    PrepositionDetails? prepositionDetails,
    List<String>? tags,
  }) async {
    final db = await _db;
    return await db.transaction((txn) async {
      final cardId = await txn.insert('cards', card.toMap());
      final now = DateTime.now().millisecondsSinceEpoch;

      if (tags != null) {
        await _saveTags(txn, cardId, tags);
      }

      // Create initial review record (due immediately)
      await txn.insert('reviews', {
        'card_id': cardId,
        'ease_factor': 2.5,
        'interval': 0,
        'repetitions': 0,
        'due_date': now,
        'status': 'new',
      });

      // Save details based on type
      if (verbDetails != null) {
        await txn.insert(
          'verb_details',
          verbDetails.toMap()..['card_id'] = cardId,
        );
      }

      if (conjugations != null) {
        for (final c in conjugations) {
          await txn.insert(
            'verb_conjugations',
            c.toMap()..['card_id'] = cardId,
          );
        }
      }

      if (nounDetails != null) {
        await txn.insert(
          'noun_details',
          nounDetails.toMap()..['card_id'] = cardId,
        );
      }

      if (prepositionDetails != null) {
        await txn.insert(
          'preposition_details',
          prepositionDetails.toMap()..['card_id'] = cardId,
        );
      }

      // Update deck's updated_at
      await txn.update(
        'decks',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [card.deckId],
      );

      return cardId;
    });
  }

  /// Get all cards in a deck, with their review status.
  Future<List<StudyCard>> getByDeck(int deckId) async {
    final db = await _db;
    final result = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date, 
             r.last_reviewed, r.status
      FROM cards c
      LEFT JOIN reviews r ON r.card_id = c.id
      WHERE c.deck_id = ?
      ORDER BY c.created_at DESC
    ''', [deckId]);

    return result.map((m) {
      final card = StudyCard.fromMap(m);
      ReviewData? review;
      if (m['due_date'] != null) {
        review = ReviewData(
          cardId: card.id!,
          easeFactor: (m['ease_factor'] as num?)?.toDouble() ?? 2.5,
          interval: (m['interval'] as int?) ?? 0,
          repetitions: (m['repetitions'] as int?) ?? 0,
          dueDate: m['due_date'] as int,
          lastReviewed: m['last_reviewed'] as int?,
          status: (m['status'] as String?) ?? 'new',
        );
      }
      return card.copyWith(review: review);
    }).toList();
  }

  /// Get cards that are due for review (across all decks or a specific one).
  Future<List<StudyCard>> getDueCards({int? deckId, int limit = 50}) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;

    final whereClauses = ['r.due_date <= ?'];
    final args = <Object>[now];
    if (deckId != null) {
      whereClauses.add('c.deck_id = ?');
      args.add(deckId);
    }

    final result = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      INNER JOIN reviews r ON r.card_id = c.id
      WHERE ${whereClauses.join(' AND ')}
      ORDER BY r.due_date ASC
      LIMIT ?
    ''', [...args, limit]);

    return result.map((m) {
      final card = StudyCard.fromMap(m);
      final review = ReviewData(
        cardId: card.id!,
        easeFactor: (m['ease_factor'] as num).toDouble(),
        interval: m['interval'] as int,
        repetitions: m['repetitions'] as int,
        dueDate: m['due_date'] as int,
        lastReviewed: m['last_reviewed'] as int?,
        status: m['status'] as String,
      );
      return card.copyWith(review: review);
    }).toList();
  }

  /// Cards for a deck review session, available anytime regardless of due
  /// dates. Verbs are excluded — they have their own conjugation practice.
  /// Due cards come first so the SRS backlog is always covered.
  Future<List<StudyCard>> getDeckReviewCards(int deckId,
      {int limit = 100}) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;

    final result = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      LEFT JOIN reviews r ON r.card_id = c.id
      WHERE c.deck_id = ? AND c.type != ?
      ORDER BY (r.due_date IS NOT NULL AND r.due_date <= ?) DESC,
               r.due_date ASC
      LIMIT ?
    ''', [deckId, CardType.verb.toDb(), now, limit]);

    return result.map((m) {
      final card = StudyCard.fromMap(m);
      ReviewData? review;
      if (m['due_date'] != null) {
        review = ReviewData(
          cardId: card.id!,
          easeFactor: (m['ease_factor'] as num?)?.toDouble() ?? 2.5,
          interval: (m['interval'] as int?) ?? 0,
          repetitions: (m['repetitions'] as int?) ?? 0,
          dueDate: m['due_date'] as int,
          lastReviewed: m['last_reviewed'] as int?,
          status: (m['status'] as String?) ?? 'new',
        );
      }
      return card.copyWith(review: review);
    }).toList();
  }

  Future<StudyCard?> getById(int id) async {
    final db = await _db;
    final result = await db.query('cards', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return StudyCard.fromMap(result.first);
  }

  Future<int> updateCard(StudyCard card) async {
    final db = await _db;
    return await db.update(
      'cards',
      card.toMap(),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<int> deleteCard(int id) async {
    final db = await _db;
    return await db.delete('cards', where: 'id = ?', whereArgs: [id]);
  }

  /// Get all cards (optionally filtered by type), shuffled, with review data.
  Future<List<StudyCard>> getAllCards({CardType? type}) async {
    final db = await _db;
    final where = type != null ? 'WHERE c.type = ?' : '';
    final args = type != null ? [type.toDb()] : <Object>[];
    final result = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      LEFT JOIN reviews r ON r.card_id = c.id
      $where
      ORDER BY RANDOM()
    ''', args);

    return result.map((m) {
      final card = StudyCard.fromMap(m);
      ReviewData? review;
      if (m['due_date'] != null) {
        review = ReviewData(
          cardId: card.id!,
          easeFactor: (m['ease_factor'] as num?)?.toDouble() ?? 2.5,
          interval: (m['interval'] as int?) ?? 0,
          repetitions: (m['repetitions'] as int?) ?? 0,
          dueDate: m['due_date'] as int,
          lastReviewed: m['last_reviewed'] as int?,
          status: (m['status'] as String?) ?? 'new',
        );
      }
      return card.copyWith(review: review);
    }).toList();
  }

  /// Smart mixed-status card selection for practice sessions.
  /// Guarantees mastered cards always appear (enforced minimum slot).
  Future<List<StudyCard>> getSmartCards({
    int? deckId,
    int limit = 20,
    double masteredRatio = 0.20,
    double newRatio = 0.30,
    CardType? type,
  }) async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;

    final extraClauses = <String>[];
    final extraArgs = <Object>[];
    if (deckId != null) {
      extraClauses.add('c.deck_id = ?');
      extraArgs.add(deckId);
    }
    if (type != null) {
      extraClauses.add('c.type = ?');
      extraArgs.add(type.toDb());
    }
    final extraWhere =
        extraClauses.isEmpty ? '' : 'AND ${extraClauses.join(' AND ')}';

    final int masteredSlots = (limit * masteredRatio).ceil().clamp(1, limit);
    final int newSlots =
        (limit * newRatio).ceil().clamp(0, limit - masteredSlots);
    final int reviewSlots = (limit - masteredSlots - newSlots).clamp(0, limit);

    // 1. Overdue + learning cards (oldest due / lowest ease first)
    final overdueRows = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      INNER JOIN reviews r ON r.card_id = c.id
      WHERE r.due_date <= ? AND r.status NOT IN ('new', 'mastered')
      $extraWhere
      ORDER BY r.due_date ASC, r.ease_factor ASC
      LIMIT ?
    ''', [now, ...extraArgs, reviewSlots]);

    // Backfill review slot with future learning cards if not enough overdue
    final List<Map<String, Object?>> reviewRows;
    if (overdueRows.length < reviewSlots) {
      final remaining = reviewSlots - overdueRows.length;
      final overdueIds = overdueRows.map((r) => r['id'] as int).toList();
      final notInClause = overdueIds.isEmpty
          ? ''
          : 'AND c.id NOT IN (${overdueIds.map((_) => '?').join(',')})';
      final backfill = await db.rawQuery('''
        SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
               r.last_reviewed, r.status
        FROM cards c
        INNER JOIN reviews r ON r.card_id = c.id
        WHERE r.status = 'learning'
        $notInClause
        $extraWhere
        ORDER BY RANDOM()
        LIMIT ?
      ''', [...overdueIds, ...extraArgs, remaining]);
      reviewRows = [...overdueRows, ...backfill];
    } else {
      reviewRows = overdueRows;
    }

    // 2. New cards
    final newRows = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      INNER JOIN reviews r ON r.card_id = c.id
      WHERE r.status = 'new'
      $extraWhere
      ORDER BY RANDOM()
      LIMIT ?
    ''', [...extraArgs, newSlots]);

    // 3. Mastered cards — always get their own slot
    final masteredRows = await db.rawQuery('''
      SELECT c.*, r.ease_factor, r.interval, r.repetitions, r.due_date,
             r.last_reviewed, r.status
      FROM cards c
      INNER JOIN reviews r ON r.card_id = c.id
      WHERE r.status = 'mastered'
      $extraWhere
      ORDER BY RANDOM()
      LIMIT ?
    ''', [...extraArgs, masteredSlots]);

    final combined = [...reviewRows, ...newRows, ...masteredRows];
    combined.shuffle();
    final trimmed = combined.take(limit).toList();

    return trimmed.map((m) {
      final card = StudyCard.fromMap(m);
      ReviewData? review;
      if (m['due_date'] != null) {
        review = ReviewData(
          cardId: card.id!,
          easeFactor: (m['ease_factor'] as num?)?.toDouble() ?? 2.5,
          interval: (m['interval'] as int?) ?? 0,
          repetitions: (m['repetitions'] as int?) ?? 0,
          dueDate: m['due_date'] as int,
          lastReviewed: m['last_reviewed'] as int?,
          status: (m['status'] as String?) ?? 'new',
        );
      }
      return card.copyWith(review: review);
    }).toList();
  }

  Future<VerbDetails?> getVerbDetails(int cardId) async {
    final db = await _db;
    final result = await db.query(
      'verb_details',
      where: 'card_id = ?',
      whereArgs: [cardId],
    );
    if (result.isEmpty) return null;
    return VerbDetails.fromMap(result.first);
  }

  Future<NounDetails?> getNounDetails(int cardId) async {
    final db = await _db;
    final result = await db.query(
      'noun_details',
      where: 'card_id = ?',
      whereArgs: [cardId],
    );
    if (result.isEmpty) return null;
    return NounDetails.fromMap(result.first);
  }

  Future<List<VerbConjugation>> getConjugations(int cardId) async {
    final db = await _db;
    final result = await db.query(
      'verb_conjugations',
      where: 'card_id = ?',
      whereArgs: [cardId],
    );
    return result.map((m) => VerbConjugation.fromMap(m)).toList();
  }

  /// Replace a card's tag set, creating tag rows as needed.
  Future<void> _saveTags(
      Transaction txn, int cardId, List<String> tags) async {
    await txn.delete('card_tags', where: 'card_id = ?', whereArgs: [cardId]);
    for (final tag in tags) {
      final name = tag.trim();
      if (name.isEmpty) continue;
      final existing =
          await txn.query('tags', where: 'name = ?', whereArgs: [name]);
      final tagId = existing.isNotEmpty
          ? existing.first['id'] as int
          : await txn.insert('tags', {'name': name});
      await txn.insert(
        'card_tags',
        {'card_id': cardId, 'tag_id': tagId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  Future<List<String>> getTagsForCard(int cardId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT t.name FROM tags t
      INNER JOIN card_tags ct ON ct.tag_id = t.id
      WHERE ct.card_id = ?
      ORDER BY t.name
    ''', [cardId]);
    return rows.map((r) => r['name'] as String).toList();
  }

  Future<PrepositionDetails?> getPrepositionDetails(int cardId) async {
    final db = await _db;
    final result = await db.query(
      'preposition_details',
      where: 'card_id = ?',
      whereArgs: [cardId],
    );
    if (result.isEmpty) return null;
    return PrepositionDetails.fromMap(result.first);
  }

  /// Update a card and all its type-specific details in a transaction.
  Future<void> updateCardFull(
    StudyCard card, {
    VerbDetails? verbDetails,
    List<VerbConjugation>? conjugations,
    NounDetails? nounDetails,
    PrepositionDetails? prepositionDetails,
    List<String>? tags,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update(
        'cards',
        card.toMap(),
        where: 'id = ?',
        whereArgs: [card.id],
      );

      if (tags != null) {
        await _saveTags(txn, card.id!, tags);
      }

      if (verbDetails != null) {
        await txn
            .delete('verb_details', where: 'card_id = ?', whereArgs: [card.id]);
        await txn.insert(
            'verb_details', verbDetails.toMap()..['card_id'] = card.id);
      }

      if (conjugations != null) {
        await txn.delete('verb_conjugations',
            where: 'card_id = ?', whereArgs: [card.id]);
        for (final c in conjugations) {
          await txn.insert(
              'verb_conjugations', c.toMap()..['card_id'] = card.id);
        }
      }

      if (nounDetails != null) {
        await txn
            .delete('noun_details', where: 'card_id = ?', whereArgs: [card.id]);
        await txn.insert(
            'noun_details', nounDetails.toMap()..['card_id'] = card.id);
      }

      if (prepositionDetails != null) {
        await txn.delete('preposition_details',
            where: 'card_id = ?', whereArgs: [card.id]);
        await txn.insert('preposition_details',
            prepositionDetails.toMap()..['card_id'] = card.id);
      }

      await txn.update(
        'decks',
        {'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [card.deckId],
      );
    });
  }
}
