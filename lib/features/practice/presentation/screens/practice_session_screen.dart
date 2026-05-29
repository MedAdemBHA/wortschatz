import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../review/data/review_repository.dart';
import '../../logic/practice_exercise.dart';
import '../../models/practice_config.dart';
import '../../models/practice_question.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/practice_result_dialog.dart';

/// Generic single-input practice session. Owns everything common — loading,
/// session lifecycle, progress chrome, scoring, the result dialog — and
/// delegates the distinct parts (question generation, validation, prompt
/// rendering, input hint) to the injected [PracticeExercise].
class PracticeSessionScreen extends ConsumerStatefulWidget {
  final PracticeExercise exercise;
  final PracticeConfig? config;

  const PracticeSessionScreen({
    super.key,
    required this.exercise,
    this.config,
  });

  @override
  ConsumerState<PracticeSessionScreen> createState() =>
      _PracticeSessionScreenState();
}

class _PracticeSessionScreenState
    extends ConsumerState<PracticeSessionScreen> {
  List<PracticeQuestion> _questions = [];
  int _index = 0;
  bool _loading = true;
  bool _submitted = false;
  bool _correct = false;
  int _score = 0;
  int? _sessionId;
  late final DateTime _startTime;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  PracticeExercise get _exercise => widget.exercise;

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
    super.dispose();
  }

  Future<void> _load() async {
    final questions = await _exercise.generate(widget.config);
    if (!mounted) return;
    final sessionId = await ReviewRepository().startSession();
    if (!mounted) return;
    setState(() {
      _questions = questions;
      _sessionId = sessionId;
      _loading = false;
    });
  }

  void _submit() {
    final q = _questions[_index];
    final isCorrect = _exercise.check(q, _controller.text);
    if (q.card.id != null) {
      ReviewRepository().logCardResult(cardId: q.card.id!, correct: isCorrect);
    }
    setState(() {
      _submitted = true;
      _correct = isCorrect;
      if (isCorrect) _score++;
    });
    _focusNode.unfocus();
  }

  void _overrideCorrect() {
    final q = _questions[_index];
    if (q.card.id != null) {
      ReviewRepository().updateLastLogToCorrect(q.card.id!);
    }
    setState(() {
      _correct = true;
      _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _submitted = false;
      _correct = false;
    });
    _controller.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  Future<void> _showResult() async {
    if (_sessionId != null) {
      await ReviewRepository().endSession(
        sessionId: _sessionId!,
        cardsReviewed: _questions.length,
        correctCount: _score,
      );
    }
    if (!mounted) return;
    await PracticeResultDialog.show(
      context,
      score: _score,
      total: _questions.length,
      elapsed: DateTime.now().difference(_startTime),
      successEmoji: _exercise.successEmoji,
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _score = 0;
          _submitted = false;
          _correct = false;
          _questions.shuffle();
        });
        _controller.clear();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(_exercise.title(s))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_exercise.emptyEmoji,
                    style: const TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(s.noCardsYet,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(s.noCardsSubtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_index];
    final progress = (_index + 1) / _questions.length;
    final spec = _exercise.inputSpec(context, q);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/practice'),
        ),
        title: Column(
          children: [
            Text('${_index + 1} / ${_questions.length}',
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Theme.of(context).dividerColor,
                color: _exercise.accentColor,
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
          child: Column(
            children: [
              Expanded(
                child: _exercise.buildPrompt(
                  context,
                  q,
                  PromptRenderState(submitted: _submitted, correct: _correct),
                ),
              ),
              const SizedBox(height: 20),
              if (_submitted) ...[
                AnswerFeedback(
                  isCorrect: _correct,
                  correctAnswer: q.answer,
                  strings: s,
                  answerLtr: _exercise.answerLtr,
                ),
                if (!_correct) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: _overrideCorrect,
                      icon: const Text('↩', style: TextStyle(fontSize: 14)),
                      label: Text(s.markCorrect,
                          style: const TextStyle(fontSize: 13)),
                      style: TextButton.styleFrom(
                          foregroundColor: _exercise.accentColor),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _next,
                    child: Text(
                      _index + 1 >= _questions.length ? s.finish : s.next,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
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
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  onSubmitted: (_) => _submit(),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _exercise.accentColor),
                    child: Text(s.confirm,
                        style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
