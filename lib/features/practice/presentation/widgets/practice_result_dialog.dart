import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// Shared end-of-session result dialog used by every practice exercise (and the
/// flashcard review session). Shows an accuracy ring, score + duration stat
/// cards, and Home / Try-again actions.
class PracticeResultDialog extends StatelessWidget {
  final int score;
  final int total;
  final Duration elapsed;
  final String successEmoji;
  final VoidCallback onHome;
  final VoidCallback onRetry;
  final AppStrings strings;

  const PracticeResultDialog({
    super.key,
    required this.score,
    required this.total,
    required this.elapsed,
    required this.onHome,
    required this.onRetry,
    required this.strings,
    this.successEmoji = '🎉',
  });

  /// Convenience: show the dialog (non-dismissible). [onRetry]/[onHome] are
  /// invoked after the dialog has been popped.
  static Future<void> show(
    BuildContext context, {
    required int score,
    required int total,
    required Duration elapsed,
    required VoidCallback onHome,
    required VoidCallback onRetry,
    required AppStrings strings,
    String successEmoji = '🎉',
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PracticeResultDialog(
        score: score,
        total: total,
        elapsed: elapsed,
        successEmoji: successEmoji,
        strings: strings,
        onHome: () {
          Navigator.pop(ctx);
          onHome();
        },
        onRetry: () {
          Navigator.pop(ctx);
          onRetry();
        },
      ),
    );
  }

  String _formatDuration() {
    if (elapsed.inMinutes >= 1) {
      final m = elapsed.inMinutes;
      final s = elapsed.inSeconds % 60;
      return s == 0 ? '${m}m' : '${m}m ${s}s';
    }
    return '${elapsed.inSeconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    final Color accent = percent >= 70
        ? AppColors.success
        : percent >= 40
            ? AppColors.warning
            : AppColors.error;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Accuracy ring with percentage + emoji
            SizedBox(
              width: 132,
              height: 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 132,
                    height: 132,
                    child: CircularProgressIndicator(
                      value: total == 0 ? 0 : score / total,
                      strokeWidth: 11,
                      strokeCap: StrokeCap.round,
                      backgroundColor: accent.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percent%',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: accent,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(percent >= 70 ? successEmoji : '💪',
                          style: const TextStyle(fontSize: 22)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              strings.wellDone,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            // Stat cards
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle_rounded,
                    color: AppColors.success,
                    value: '$score/$total',
                    label: strings.correct,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.timer_rounded,
                    color: AppColors.primary,
                    value: _formatDuration(),
                    label: strings.duration,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Actions
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: onHome,
                      icon: const Icon(Icons.home_rounded, size: 20),
                      label: Text(strings.goHome),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(strings.retry),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
