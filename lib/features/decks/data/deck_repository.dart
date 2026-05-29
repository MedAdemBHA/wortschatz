import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../shared/models/deck.dart';

class DeckRepository {
  Future<Database> get _db async => DatabaseHelper.instance.database;

  Future<List<Deck>> getAll() async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;
    final result = await db.rawQuery('''
      SELECT d.*,
        (SELECT COUNT(*) FROM cards WHERE deck_id = d.id) AS total_cards,
        (SELECT COUNT(*) FROM cards c 
         INNER JOIN reviews r ON r.card_id = c.id 
         WHERE c.deck_id = d.id AND r.due_date <= ?) AS due_cards,
        (SELECT COUNT(*) FROM cards c 
         INNER JOIN reviews r ON r.card_id = c.id 
         WHERE c.deck_id = d.id AND r.status = 'mastered') AS mastered_cards
      FROM decks d
      ORDER BY d.updated_at DESC
    ''', [now]);
    return result.map((m) => Deck.fromMap(m)).toList();
  }

  Future<Deck?> getById(int id) async {
    final db = await _db;
    final result = await db.query('decks', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Deck.fromMap(result.first);
  }

  Future<int> insert(Deck deck) async {
    final db = await _db;
    return await db.insert('decks', deck.toMap());
  }

  Future<int> update(Deck deck) async {
    final db = await _db;
    return await db.update(
      'decks',
      deck.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch).toMap(),
      where: 'id = ?',
      whereArgs: [deck.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return await db.delete('decks', where: 'id = ?', whereArgs: [id]);
  }
}
