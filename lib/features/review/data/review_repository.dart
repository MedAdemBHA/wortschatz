import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/srs_algorithm.dart';
import '../../../shared/models/card.dart';

class ReviewRepository {
  Future<Database> get _db async => DatabaseHelper.instance.database;

  /// Apply a rating to a card. Updates review data and logs the action.
  Future<SrsResult> rateCard({
    required int cardId,
    required ReviewData current,
    required int rating,
  }) async {
    final db = await _db;
    final result = SrsAlgorithm.calculate(
      easeFactor: current.easeFactor,
      interval: current.interval,
      repetitions: current.repetitions,
      rating: rating,
    );

    final now = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      // Update reviews record
      await txn.update(
        'reviews',
        {
          'ease_factor': result.easeFactor,
          'interval': result.interval,
          'repetitions': result.repetitions,
          'due_date': result.dueDate,
          'last_reviewed': now,
          'status': result.status,
        },
        where: 'card_id = ?',
        whereArgs: [cardId],
      );

      // Log the review action
      await txn.insert('review_logs', {
        'card_id': cardId,
        'reviewed_at': now,
        'rating': rating,
        'time_taken': null,
      });
    });

    return result;
  }

  Future<int> startSession() async {
    final db = await _db;
    return await db.insert('sessions', {
      'started_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> endSession({
    required int sessionId,
    required int cardsReviewed,
    required int correctCount,
  }) async {
    final db = await _db;
    await db.update(
      'sessions',
      {
        'ended_at': DateTime.now().millisecondsSinceEpoch,
        'cards_reviewed': cardsReviewed,
        'correct_count': correctCount,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }

  /// Get statistics counts
  Future<Map<String, int>> getStats() async {
    final db = await _db;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Count every card exactly once via a LEFT JOIN so the status buckets
    // always sum to the total. Counting `total` from `cards` but the buckets
    // from `reviews` (the old approach) drifted whenever a card lacked a
    // review row or an orphan review survived a delete.
    final rows = await db.rawQuery('''
      SELECT
        COUNT(*) AS total,
        SUM(CASE WHEN r.status = 'mastered' THEN 1 ELSE 0 END) AS mastered,
        SUM(CASE WHEN r.status = 'learning' THEN 1 ELSE 0 END) AS learning,
        SUM(CASE WHEN r.status = 'new' OR r.status IS NULL THEN 1 ELSE 0 END)
          AS new_count,
        SUM(CASE WHEN r.due_date IS NOT NULL AND r.due_date <= ? THEN 1 ELSE 0 END)
          AS due
      FROM cards c
      LEFT JOIN reviews r ON r.card_id = c.id
    ''', [now]);

    final m = rows.first;
    int val(String key) => (m[key] as int?) ?? 0;

    return {
      'total': val('total'),
      'mastered': val('mastered'),
      'learning': val('learning'),
      'new': val('new_count'),
      'due': val('due'),
    };
  }

  /// Daily review counts for the last N days
  Future<List<int>> getDailyReviewCounts({int days = 30}) async {
    final db = await _db;
    final results = <int>[];
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final day =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final start = day.millisecondsSinceEpoch;
      final end = day.add(const Duration(days: 1)).millisecondsSinceEpoch;
      final count = Sqflite.firstIntValue(await db.rawQuery(
              'SELECT COUNT(*) FROM review_logs WHERE reviewed_at >= ? AND reviewed_at < ?',
              [start, end])) ??
          0;
      results.add(count);
    }

    return results;
  }

  /// Calculate current streak (consecutive days with at least one review)
  /// Returns the top N cards by number of "again" (rating=1) responses
  Future<List<Map<String, dynamic>>> getDifficultCards({int limit = 5}) async {
    final db = await _db;
    return await db.rawQuery('''
      SELECT c.id, c.front, c.back, c.type, COUNT(rl.id) AS miss_count
      FROM cards c
      JOIN review_logs rl ON c.id = rl.card_id
      WHERE rl.rating = 1
      GROUP BY c.id
      ORDER BY miss_count DESC
      LIMIT ?
    ''', [limit]);
  }

  Future<int> getStreak() async {
    final db = await _db;
    final cutoff = DateTime.now()
        .subtract(const Duration(days: 366))
        .millisecondsSinceEpoch;

    // Single query: get all days that had at least one review, sorted newest first
    final rows = await db.rawQuery('''
      SELECT CAST(reviewed_at / 86400000 AS INTEGER) AS day_bucket
      FROM review_logs
      WHERE reviewed_at >= ?
      GROUP BY day_bucket
      ORDER BY day_bucket DESC
    ''', [cutoff]);

    if (rows.isEmpty) return 0;

    final today = DateTime.now().millisecondsSinceEpoch ~/ 86400000;
    final buckets = rows.map((r) => r['day_bucket'] as int).toList();

    // Streak must start from today or yesterday (if user hasn't reviewed today yet)
    if (buckets.first != today && buckets.first != today - 1) return 0;

    int streak = 0;
    int expected = buckets.first;
    for (final bucket in buckets) {
      if (bucket == expected) {
        streak++;
        expected--;
      } else {
        break;
      }
    }
    return streak;
  }

  Future<List<Map<String, dynamic>>> getRecentSessions({int limit = 30}) async {
    final db = await _db;
    return await db.rawQuery('''
      SELECT * FROM sessions
      WHERE ended_at IS NOT NULL
      ORDER BY started_at DESC
      LIMIT ?
    ''', [limit]);
  }

  Future<void> logCardResult({
    required int cardId,
    required bool correct,
  }) async {
    final db = await _db;
    await db.insert('review_logs', {
      'card_id': cardId,
      'reviewed_at': DateTime.now().millisecondsSinceEpoch,
      'rating': correct ? 3 : 1,
      'time_taken': null,
    });
  }

  Future<void> updateLastLogToCorrect(int cardId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT id FROM review_logs
      WHERE card_id = ? AND rating = 1
      ORDER BY reviewed_at DESC
      LIMIT 1
    ''', [cardId]);
    if (rows.isEmpty) return;
    final logId = rows.first['id'] as int;
    await db.update(
      'review_logs',
      {'rating': 3},
      where: 'id = ?',
      whereArgs: [logId],
    );
  }
}
