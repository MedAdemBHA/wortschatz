import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/srs_algorithm.dart';
import '../../../review/data/review_repository.dart';
import '../../logic/cloze_exercise.dart';
import '../../logic/mixed_practice_planner.dart';
import '../../logic/practice_exercise.dart';
import '../../logic/typing_exercise.dart';
import '../../models/exercise_type.dart';
import '../../models/practice_config.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/practice_prompt_card.dart';
import '../widgets/practice_result_dialog.dart';

class MixedPracticeSessionScreen extends ConsumerStatefulWidget {
  final PracticeConfig? config;

  const MixedPracticeSessionScreen({super.key, this.config});

  @override
  ConsumerState<MixedPracticeSessionScreen> createState() =>
      _MixedPracticeSessionScreenState();
}

class _MixedPracticeSessionScreenState
    extends ConsumerState<MixedPracticeSessionScreen> {
  List<MixedPracticeTask> _tasks = [];
  int _index = 0;
  bool _loading = true;
  bool _submitted = false;
  bool _correct = false;
  bool _showBack = false;
  bool _overrideApplied = false;
  int _score = 0;
  int? _sessionId;
  late final DateTime _startTime;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final Map<String, TextEditingController> _conjControllers = {
    for (final p in mixedConjugationPersons) p: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    for (final c in _conjControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final config = widget.config ?? const PracticeConfig();
    final plan = await const MixedPracticePlanner().buildPlan(config);
    if (!mounted) return;
    final sessionId = await ReviewRepository().startSession();
    if (!mounted) return;
    setState(() {
      _tasks = plan.tasks;
      _sessionId = sessionId;
      _loading = false;
    });
  }

  PracticeExercise? _exerciseFor(MixedPracticeTask task) {
    switch (task.type) {
      case ExerciseType.cloze:
        return const ClozeExercise();
      case ExerciseType.typing:
        return const TypingExercise();
      case ExerciseType.flashcards:
      case ExerciseType.conjugation:
      case ExerciseType.mixed:
        return null;
    }
  }

  void _submit() {
    final task = _tasks[_index];
    bool isCorrect;
    if (task.type == ExerciseType.conjugation) {
      isCorrect = _conjugationCorrect(task);
    } else {
      final exercise = _exerciseFor(task);
      if (exercise == null || task.question == null) return;
      isCorrect = exercise.check(task.question!, _controller.text);
    }

    if (task.card.id != null) {
      ReviewRepository().logCardResult(
        cardId: task.card.id!,
        correct: isCorrect,
      );
    }
    setState(() {
      _submitted = true;
      _correct = isCorrect;
      if (isCorrect) _score++;
    });
    _focusNode.unfocus();
  }

  void _overrideCorrect() {
    final task = _tasks[_index];
    if (_correct || task.card.id == null) return;
    if (_overrideApplied) return;
    ReviewRepository().updateLastLogToCorrect(task.card.id!);
    setState(() {
      _correct = true;
      _overrideApplied = true;
      _score++;
    });
  }

  Future<void> _rateFlashcard(int rating) async {
    final task = _tasks[_index];
    final review = task.card.review;
    if (task.card.id != null && review != null) {
      await ReviewRepository().rateCard(
        cardId: task.card.id!,
        current: review,
        rating: rating,
      );
    } else if (task.card.id != null) {
      await ReviewRepository().logCardResult(
        cardId: task.card.id!,
        correct: rating >= SrsAlgorithm.good,
      );
    }
    if (rating >= SrsAlgorithm.good) _score++;
    _next();
  }

  void _next() {
    if (_index + 1 >= _tasks.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _submitted = false;
      _correct = false;
      _showBack = false;
      _overrideApplied = false;
    });
    _controller.clear();
    for (final c in _conjControllers.values) {
      c.clear();
    }
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted && _tasks[_index].type != ExerciseType.flashcards) {
        _focusNode.requestFocus();
      }
    });
  }

  Future<void> _showResult() async {
    if (_sessionId != null) {
      await ReviewRepository().endSession(
        sessionId: _sessionId!,
        cardsReviewed: _tasks.length,
        correctCount: _score,
      );
    }
    if (!mounted) return;
    await PracticeResultDialog.show(
      context,
      score: _score,
      total: _tasks.length,
      elapsed: DateTime.now().difference(_startTime),
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _score = 0;
          _submitted = false;
          _correct = false;
          _showBack = false;
          _overrideApplied = false;
          _tasks.shuffle();
        });
        _controller.clear();
        for (final c in _conjControllers.values) {
          c.clear();
        }
      },
    );
  }

  bool _conjugationCorrect(MixedPracticeTask task) {
    final forms = task.forms ?? {};
    final activePersons =
        mixedConjugationPersons.where((p) => forms.containsKey(p));
    return activePersons.every((person) {
      final expected = forms[person]!.trim().toLowerCase();
      final input = _conjControllers[person]!.text.trim().toLowerCase();
      return input == expected;
    });
  }

  String _tenseLabel(AppStrings s, String? tense) {
    switch (tense) {
      case 'praesens':
        return s.praesens;
      case 'praeteritum':
        return s.praeteritum;
      case 'perfekt':
        return s.perfekt;
      default:
        return tense ?? s.conjugations;
    }
  }

  Color _taskColor(ExerciseType type) {
    switch (type) {
      case ExerciseType.flashcards:
        return AppColors.primary;
      case ExerciseType.cloze:
        return AppColors.success;
      case ExerciseType.typing:
        return AppColors.warning;
      case ExerciseType.conjugation:
        return const Color(0xFF8B5CF6);
      case ExerciseType.mixed:
        return const Color(0xFFEC4899);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_tasks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.practiceMixedReview)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔀', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  s.noCardsYet,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  s.noCardsSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final task = _tasks[_index];
    final progress = (_index + 1) / _tasks.length;
    final color = _taskColor(task.type);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/practice'),
        ),
        title: Column(
          children: [
            Text('${_index + 1} / ${_tasks.length}',
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Theme.of(context).dividerColor,
                color: color,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '✅ $_score',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _buildTaskBody(context, task, color),
        ),
      ),
    );
  }

  Widget _buildTaskBody(
    BuildContext context,
    MixedPracticeTask task,
    Color color,
  ) {
    switch (task.type) {
      case ExerciseType.flashcards:
        return _buildFlashcardTask(context, task, color);
      case ExerciseType.cloze:
      case ExerciseType.typing:
        return _buildInputTask(context, task, color);
      case ExerciseType.conjugation:
        return _buildConjugationTask(context, task, color);
      case ExerciseType.mixed:
        return const SizedBox.shrink();
    }
  }

  Widget _buildInputTask(
    BuildContext context,
    MixedPracticeTask task,
    Color color,
  ) {
    final s = context.strings;
    final exercise = _exerciseFor(task)!;
    final question = task.question!;
    final spec = exercise.inputSpec(context, question);

    return Column(
      children: [
        Expanded(
          child: exercise.buildPrompt(
            context,
            question,
            PromptRenderState(submitted: _submitted, correct: _correct),
          ),
        ),
        const SizedBox(height: 20),
        if (_submitted) ...[
          AnswerFeedback(
            isCorrect: _correct,
            correctAnswer: question.answer,
            strings: s,
            answerLtr: exercise.answerLtr,
          ),
          if (!_correct && !_overrideApplied) ...[
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: _overrideCorrect,
                icon: const Text('↩', style: TextStyle(fontSize: 14)),
                label:
                    Text(s.markCorrect, style: const TextStyle(fontSize: 13)),
                style: TextButton.styleFrom(foregroundColor: color),
              ),
            ),
          ],
          const SizedBox(height: 8),
          _PrimaryActionButton(
            color: color,
            label: _index + 1 >= _tasks.length ? s.finish : s.next,
            onPressed: _next,
          ),
        ] else ...[
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: true,
            textDirection: spec.direction,
            decoration: InputDecoration(
              hintText: spec.hintText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onSubmitted: (_) => _submit(),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 12),
          _PrimaryActionButton(
            color: color,
            label: s.confirm,
            onPressed: _submit,
          ),
        ],
      ],
    );
  }

  Widget _buildFlashcardTask(
    BuildContext context,
    MixedPracticeTask task,
    Color color,
  ) {
    final s = context.strings;
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _showBack = !_showBack),
            child: PracticePromptCard(
              accent: color,
              badge: PromptBadge(
                label: '🎴 ${s.practiceCards}',
                accent: color,
              ),
              footer: !_showBack
                  ? PromptHintPill(
                      icon: Icons.touch_app_rounded,
                      text: s.tapToFlip,
                    )
                  : null,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      task.card.front,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (_showBack) ...[
                    const SizedBox(height: 20),
                    Divider(color: Theme.of(context).dividerColor),
                    const SizedBox(height: 16),
                    Text(
                      task.card.back,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (!_showBack)
          _PrimaryActionButton(
            color: color,
            label: s.flipCard,
            onPressed: () => setState(() => _showBack = true),
          )
        else
          Row(
            children: [
              Expanded(
                child: _RatingButton(
                  label: s.ratingAgain,
                  color: AppColors.error,
                  onTap: () => _rateFlashcard(SrsAlgorithm.again),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RatingButton(
                  label: s.ratingHard,
                  color: AppColors.warning,
                  onTap: () => _rateFlashcard(SrsAlgorithm.hard),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RatingButton(
                  label: s.ratingGood,
                  color: AppColors.success,
                  onTap: () => _rateFlashcard(SrsAlgorithm.good),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildConjugationTask(
    BuildContext context,
    MixedPracticeTask task,
    Color color,
  ) {
    final s = context.strings;
    final forms = task.forms ?? {};
    final persons =
        mixedConjugationPersons.where((p) => forms.containsKey(p)).toList();

    return Column(
      children: [
        Expanded(
          child: PracticePromptCard(
            accent: color,
            badge: PromptBadge(
              label: '⚡ ${s.conjugations}',
              accent: color,
            ),
            footer: PromptHintPill(
              icon: Icons.translate_rounded,
              text: task.card.back,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    task.card.front,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _tenseLabel(s, task.tense),
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                for (final person in persons)
                  _MixedConjugationRow(
                    person: person,
                    controller: _conjControllers[person]!,
                    expected: forms[person]!,
                    submitted: _submitted,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_submitted) ...[
          AnswerFeedback(
            isCorrect: _correct,
            correctAnswer: forms.values.join(' / '),
            strings: s,
            answerLtr: true,
          ),
          if (!_correct && !_overrideApplied) ...[
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: _overrideCorrect,
                icon: const Text('↩', style: TextStyle(fontSize: 14)),
                label:
                    Text(s.markCorrect, style: const TextStyle(fontSize: 13)),
                style: TextButton.styleFrom(foregroundColor: color),
              ),
            ),
          ],
          const SizedBox(height: 8),
          _PrimaryActionButton(
            color: color,
            label: _index + 1 >= _tasks.length ? s.finish : s.next,
            onPressed: _next,
          ),
        ] else
          _PrimaryActionButton(
            color: color,
            label: s.confirm,
            onPressed: _submit,
          ),
      ],
    );
  }
}

class _MixedConjugationRow extends StatelessWidget {
  final String person;
  final TextEditingController controller;
  final String expected;
  final bool submitted;

  const _MixedConjugationRow({
    required this.person,
    required this.controller,
    required this.expected,
    required this.submitted,
  });

  @override
  Widget build(BuildContext context) {
    final input = controller.text.trim();
    final correct = input.toLowerCase() == expected.trim().toLowerCase();
    final color = correct ? AppColors.success : AppColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              person,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: submitted
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withOpacity(0.45)),
                    ),
                    child: Text(
                      correct
                          ? expected
                          : '${input.isEmpty ? '-' : input} -> $expected',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : TextField(
                    controller: controller,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final Color color;
  final String label;
  final VoidCallback onPressed;

  const _PrimaryActionButton({
    required this.color,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color),
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RatingButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withOpacity(0.5)),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
