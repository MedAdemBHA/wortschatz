import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'seed_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wortschatz.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = join(dir.path, fileName);
    return await openDatabase(
      dbPath,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Drop all tables and recreate with fresh seed data
    await db.execute('PRAGMA foreign_keys = OFF');
    for (final table in [
      'review_logs',
      'sessions',
      'reviews',
      'card_tags',
      'tags',
      'preposition_details',
      'noun_details',
      'verb_conjugations',
      'verb_details',
      'cards',
      'decks',
    ]) {
      await db.execute('DROP TABLE IF EXISTS $table');
    }
    await db.execute('PRAGMA foreign_keys = ON');
    await _createDB(db, newVersion);
  }

  Future _createDB(Database db, int version) async {
    // Decks (Papers) table
    await db.execute('''
      CREATE TABLE decks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        color INTEGER NOT NULL,
        icon TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Cards table (holds all card types)
    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        deck_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        front TEXT NOT NULL,
        back TEXT NOT NULL,
        example TEXT,
        notes TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_cards_deck ON cards(deck_id)');

    // Verb details
    await db.execute('''
      CREATE TABLE verb_details (
        card_id INTEGER PRIMARY KEY,
        infinitiv TEXT NOT NULL,
        verb_type TEXT,
        auxiliary TEXT,
        stammformen TEXT,
        case_required TEXT,
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    // Verb conjugations (one row per person+tense)
    await db.execute('''
      CREATE TABLE verb_conjugations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER NOT NULL,
        tense TEXT NOT NULL,
        person TEXT NOT NULL,
        form TEXT NOT NULL,
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    await db
        .execute('CREATE INDEX idx_conj_card ON verb_conjugations(card_id)');

    // Noun details
    await db.execute('''
      CREATE TABLE noun_details (
        card_id INTEGER PRIMARY KEY,
        article TEXT NOT NULL,
        plural TEXT,
        genitiv TEXT,
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    // Preposition details
    await db.execute('''
      CREATE TABLE preposition_details (
        card_id INTEGER PRIMARY KEY,
        case_type TEXT NOT NULL,
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    // Tags
    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE card_tags (
        card_id INTEGER NOT NULL,
        tag_id INTEGER NOT NULL,
        PRIMARY KEY (card_id, tag_id),
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');

    // Reviews (SRS data)
    await db.execute('''
      CREATE TABLE reviews (
        card_id INTEGER PRIMARY KEY,
        ease_factor REAL NOT NULL DEFAULT 2.5,
        interval INTEGER NOT NULL DEFAULT 0,
        repetitions INTEGER NOT NULL DEFAULT 0,
        due_date INTEGER NOT NULL,
        last_reviewed INTEGER,
        status TEXT NOT NULL DEFAULT 'new',
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_reviews_due ON reviews(due_date)');

    // Sessions
    await db.execute('''
      CREATE TABLE sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        started_at INTEGER NOT NULL,
        ended_at INTEGER,
        cards_reviewed INTEGER NOT NULL DEFAULT 0,
        correct_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Review logs
    await db.execute('''
      CREATE TABLE review_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_id INTEGER NOT NULL,
        reviewed_at INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        time_taken INTEGER,
        FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_logs_card ON review_logs(card_id)');
    await db.execute('CREATE INDEX idx_logs_date ON review_logs(reviewed_at)');

    // First-run onboarding decides whether to keep the database empty or load
    // demo content. Do not seed automatically here.
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.execute('PRAGMA foreign_keys = OFF');
    for (final table in [
      'review_logs',
      'sessions',
      'reviews',
      'card_tags',
      'tags',
      'preposition_details',
      'noun_details',
      'verb_conjugations',
      'verb_details',
      'cards',
      'decks',
    ]) {
      await db.execute('DELETE FROM $table');
      await db.execute("DELETE FROM sqlite_sequence WHERE name='$table'");
    }
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> seedDemoData() async {
    final db = await database;
    await seedDatabase(db);
  }

  Future<void> resetAndReseed() async {
    await clearAllData();
    await seedDemoData();
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
