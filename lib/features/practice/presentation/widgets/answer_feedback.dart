import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';

/// Shared correct/incorrect feedback banner used by every practice exercise.
///
/// Replaces the previously duplicated `_AnswerFeedback` / `_ClozeFeedback` /
/// `_VerbFeedback` widgets. On a wrong answer it reveals [correctAnswer].
class AnswerFeedback extends StatelessWidget {
  final bool isCorrect;
  final String correctAnswer;
  final AppStrings strings;

  /// When true the correct answer is rendered left-to-right (German text).
  final bool answerLtr;

  const AnswerFeedback({
    super.key,
    required this.isCorrect,
    required this.correctAnswer,
    required this.strings,
    this.answerLtr = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? AppColors.success : AppColors.error;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(isCorrect ? Icons.check_circle : Icons.cancel, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect ? strings.ratingGood : strings.ratingAgain,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                if (!isCorrect) ...[
                  const SizedBox(height: 4),
                  Text(
                    correctAnswer,
                    textDirection:
                        answerLtr ? TextDirection.ltr : TextDirection.rtl,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
