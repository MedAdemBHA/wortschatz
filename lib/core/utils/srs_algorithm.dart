/// SM-2 algorithm — same as Anki uses.
/// Decides when each card should next appear based on user rating.
class SrsAlgorithm {
  /// Ratings:
  /// 1 = Again (forgot)
  /// 2 = Hard
  /// 3 = Good
  /// 4 = Easy
  static const int again = 1;
  static const int hard = 2;
  static const int good = 3;
  static const int easy = 4;

  static const double minEaseFactor = 1.3;
  static const double maxEaseFactor = 2.5;

  /// Computes the next review state given current state + rating.
  /// Returns a [SrsResult] with the new ease, interval, repetitions, and due date.
  static SrsResult calculate({
    required double easeFactor,
    required int interval,
    required int repetitions,
    required int rating,
  }) {
    double newEase = easeFactor;
    int newInterval = interval;
    int newReps = repetitions;
    String newStatus;

    if (rating == again) {
      // Forgot — reset. Interval 0 keeps the card due today, so it comes
      // back in the very next session instead of tomorrow.
      newReps = 0;
      newInterval = 0;
      newEase = (easeFactor - 0.2).clamp(minEaseFactor, 3.0);
      newStatus = 'learning';
    } else {
      newReps = repetitions + 1;

      // Calculate new interval
      if (newReps == 1) {
        newInterval = 1;
      } else if (newReps == 2) {
        newInterval = 6;
      } else {
        newInterval = (interval * easeFactor).round();
      }

      // Adjust ease factor based on rating
      if (rating == hard) {
        newEase = (easeFactor - 0.15).clamp(minEaseFactor, 3.0);
        newInterval = (newInterval * 1.2).round();
      } else if (rating == good) {
        // ease stays the same
      } else if (rating == easy) {
        newEase = (easeFactor + 0.15).clamp(minEaseFactor, 3.0);
        newInterval = (newInterval * 1.3).round();
      }

      // Determine status
      if (newInterval >= 21) {
        newStatus = 'mastered';
      } else {
        newStatus = 'learning';
      }
    }

    // Calculate due date (in days from now)
    final now = DateTime.now();
    final dueDate =
        DateTime(now.year, now.month, now.day).add(Duration(days: newInterval));

    return SrsResult(
      easeFactor: newEase,
      interval: newInterval,
      repetitions: newReps,
      dueDate: dueDate.millisecondsSinceEpoch,
      status: newStatus,
    );
  }

  /// Returns a friendly Derja label showing when the card will next appear.
  static String nextDueLabel(int interval) {
    if (interval < 1) return '<1د';
    if (interval == 1) return '1ي';
    if (interval < 30) return '${interval}ي';
    if (interval < 365) return '${(interval / 30).round()}ش';
    return '${(interval / 365).round()}س';
  }

  /// Preview what each button does without actually rating.
  static Map<int, String> previewIntervals({
    required double easeFactor,
    required int interval,
    required int repetitions,
  }) {
    return {
      again: nextDueLabel(0),
      hard: nextDueLabel(calculate(
        easeFactor: easeFactor,
        interval: interval,
        repetitions: repetitions,
        rating: hard,
      ).interval),
      good: nextDueLabel(calculate(
        easeFactor: easeFactor,
        interval: interval,
        repetitions: repetitions,
        rating: good,
      ).interval),
      easy: nextDueLabel(calculate(
        easeFactor: easeFactor,
        interval: interval,
        repetitions: repetitions,
        rating: easy,
      ).interval),
    };
  }
}

class SrsResult {
  final double easeFactor;
  final int interval;
  final int repetitions;
  final int dueDate;
  final String status;

  const SrsResult({
    required this.easeFactor,
    required this.interval,
    required this.repetitions,
    required this.dueDate,
    required this.status,
  });
}
