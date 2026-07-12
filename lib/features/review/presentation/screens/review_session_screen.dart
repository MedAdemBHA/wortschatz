import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/srs_algorithm.dart';
import '../../../../core/utils/verb_forms.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../../practice/models/practice_config.dart';
import '../../../practice/presentation/widgets/practice_result_dialog.dart';
import '../../data/review_repository.dart';

class ReviewSessionScreen extends ConsumerStatefulWidget {
  final int? deckId;
  final PracticeConfig? config;
  const ReviewSessionScreen({super.key, this.deckId, this.config});

  @override
  ConsumerState<ReviewSessionScreen> createState() =>
      _ReviewSessionScreenState();
}

class _ReviewSessionScreenState extends ConsumerState<ReviewSessionScreen> {
  List<StudyCard> _queue = [];
  int _currentIndex = 0;
  bool _showBack = false;
  bool _loading = true;
  int _correct = 0;
  int? _sessionId;
  late final DateTime _startTime;

  /// Production direction: show the translation first, reveal the German.
  late bool _reverse = widget.config?.reverse ?? false;

  /// Cram mode: ratings don't touch the SRS schedule.
  bool _cram = false;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    final cardRepo = CardRepository();
    final reviewRepo = ReviewRepository();
    final List<StudyCard> cards;
    if (widget.config != null) {
      final cfg = widget.config!;
      cards = await cardRepo.getSmartCards(
        deckId: cfg.deckId,
        limit: cfg.sessionSize,
        masteredRatio: cfg.masteredRatio,
        newRatio: cfg.newRatio,
        type: cfg.cardTypeFilter,
      );
    } else if (widget.deckId != null) {
      // Deck review is always available, regardless of due dates. Verbs are
      // excluded — they have their own conjugation exercise under Practice.
      cards = await cardRepo.getDeckReviewCards(widget.deckId!);
    } else {
      cards = await cardRepo.getDueCards();
    }
    final sessionId = await reviewRepo.startSession();
    if (!mounted) return;
    setState(() {
      _queue = cards;
      _sessionId = sessionId;
      _loading = false;
    });
  }

  Future<void> _rate(int rating) async {
    var card = _queue[_currentIndex];
    final reviewRepo = ReviewRepository();
    if (!_cram && card.review != null) {
      final result = await reviewRepo.rateCard(
        cardId: card.id!,
        current: card.review!,
        rating: rating,
      );
      // Keep the in-memory card in sync so a re-queued copy rates correctly.
      card = card.copyWith(
        review: ReviewData(
          cardId: card.id!,
          easeFactor: result.easeFactor,
          interval: result.interval,
          repetitions: result.repetitions,
          dueDate: result.dueDate,
          lastReviewed: DateTime.now().millisecondsSinceEpoch,
          status: result.status,
        ),
      );
    }
    if (rating >= SrsAlgorithm.good) _correct++;

    // "Again" puts the card back at the end of this session's queue, so it
    // keeps coming around until it sticks.
    if (rating == SrsAlgorithm.again) {
      _queue.add(card);
    }

    if (_currentIndex + 1 >= _queue.length) {
      final elapsed = DateTime.now().difference(_startTime);
      if (_sessionId != null) {
        await reviewRepo.endSession(
          sessionId: _sessionId!,
          cardsReviewed: _queue.length,
          correctCount: _correct,
        );
      }
      if (mounted) _showCompletionDialog(elapsed);
    } else {
      setState(() {
        _currentIndex++;
        _showBack = false;
      });
    }
  }

  void _showCompletionDialog(Duration elapsed) {
    PracticeResultDialog.show(
      context,
      score: _correct,
      total: _queue.length,
      elapsed: elapsed,
      strings: context.strings,
      onHome: () {
        if (mounted) context.go('/');
      },
      onRetry: () {
        setState(() {
          _currentIndex = 0;
          _correct = 0;
          _showBack = false;
        });
        _loadQueue();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_queue.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 80)),
                const SizedBox(height: 16),
                Text(s.noCardsDue,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(s.noCardsDueSubtitle,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: Text(s.goHome),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = _queue[_currentIndex];
    final progress = (_currentIndex + 1) / _queue.length;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 72,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
        title: Column(
          children: [
            Text('${_currentIndex + 1} / ${_queue.length}',
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Theme.of(context).dividerColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.direction,
            icon: Icon(
              Icons.swap_horiz,
              color: _reverse ? AppColors.primary : null,
            ),
            onPressed: () => setState(() {
              _reverse = !_reverse;
              _showBack = false;
            }),
          ),
          IconButton(
            tooltip: s.cramMode,
            icon: Icon(
              Icons.fitness_center,
              size: 20,
              color: _cram ? AppColors.primary : null,
            ),
            onPressed: () {
              setState(() => _cram = !_cram);
              if (_cram) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${s.cramMode}: ${s.cramModeDesc}')),
                );
              }
            },
          ),
          SizedBox(
            width: 64,
            child: Center(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$_correct ✅',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardHeight =
                constraints.maxHeight * (_showBack ? 0.72 : 0.58);
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  SizedBox(
                    height: cardHeight.clamp(360.0, 620.0),
                    child: GestureDetector(
                      onTap: () => setState(() => _showBack = !_showBack),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _CardWidget(
                          key: ValueKey(_showBack),
                          card: card,
                          showBack: _showBack,
                          reverse: _reverse,
                          strings: s,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!_showBack)
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () => setState(() => _showBack = true),
                        child: Text(s.flipCard,
                            style: const TextStyle(fontSize: 18)),
                      ),
                    )
                  else
                    _RatingButtons(card: card, strings: s, onRate: _rate),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Card Widget ───────────────────────────────────────────────────

class _CardWidget extends StatefulWidget {
  final StudyCard card;
  final bool showBack;
  final bool reverse;
  final AppStrings strings;

  const _CardWidget({
    super.key,
    required this.card,
    required this.showBack,
    required this.reverse,
    required this.strings,
  });

  @override
  State<_CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<_CardWidget> {
  Map<String, Map<String, String>> _conjMap = {};
  bool _conjLoaded = false;
  String? _stammformen;

  @override
  void initState() {
    super.initState();
    if (widget.showBack && widget.card.type == CardType.verb) {
      _loadConj();
    }
  }

  @override
  void didUpdateWidget(_CardWidget old) {
    super.didUpdateWidget(old);
    if (widget.showBack && !_conjLoaded && widget.card.type == CardType.verb) {
      _loadConj();
    }
  }

  Future<void> _loadConj() async {
    final repo = CardRepository();
    final conjs = await repo.getConjugations(widget.card.id!);
    final vd = await repo.getVerbDetails(widget.card.id!);
    if (!mounted) return;

    final map = <String, Map<String, String>>{};
    for (final c in conjs) {
      final person = c.person == 'er' ? 'er/sie/es' : (c.person == 'sie' ? 'sie/Sie' : c.person);
      map.putIfAbsent(c.tense, () => {})[person] = c.form;
    }

    String? stamm;
    if (vd != null && vd.stammformen != null && vd.stammformen!.isNotEmpty) {
      stamm = vd.stammformen!.replaceAll('|', ' – ');
    }

    // Dynamically generate Perfekt if missing
    if (!map.containsKey('perfekt') && vd != null) {
      final perfekt = buildPerfektForms(
        infinitiv: vd.infinitiv,
        verbType: vd.verbType,
        auxiliary: vd.auxiliary,
        stammformen: vd.stammformen,
      );
      if (perfekt != null) map['perfekt'] = perfekt;
    }

    setState(() {
      _conjMap = map;
      _stammformen = stamm;
      _conjLoaded = true;
    });
  }

  String _typeLabel() {
    switch (widget.card.type) {
      case CardType.sentence:
        return '💬 ${widget.strings.phrase}';
      case CardType.verb:
        return '⚡ ${widget.strings.verb}';
      case CardType.noun:
        return '📝 ${widget.strings.noun}';
      case CardType.preposition:
        return '🔗 ${widget.strings.preposition}';
    }
  }

  Color _typeColor() {
    switch (widget.card.type) {
      case CardType.verb:
        return const Color(0xFF8B5CF6);
      case CardType.noun:
        return AppColors.success;
      case CardType.preposition:
        return AppColors.primary;
      case CardType.sentence:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final showBack = widget.showBack;
    final strings = widget.strings;
    final color = _typeColor();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: pronunciation button + type badge. The speaker is
            // hidden while the German side is still the hidden answer.
            Row(
              children: [
                if (!widget.reverse || showBack)
                  IconButton(
                    tooltip: strings.listen,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.volume_up_rounded, color: color),
                    onPressed: () => TtsService.instance.speak(card.front),
                  )
                else
                  const SizedBox(height: 40),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _typeLabel(),
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Front text (German, or the translation in reverse)
                      Directionality(
                        textDirection: widget.reverse
                            ? Directionality.of(context)
                            : TextDirection.ltr,
                        child: Text(
                          widget.reverse ? card.back : card.front,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (showBack) ...[
                        const SizedBox(height: 20),
                        Divider(color: Theme.of(context).dividerColor),
                        const SizedBox(height: 16),
                        // Back: the other side of the card
                        Directionality(
                          textDirection: widget.reverse
                              ? TextDirection.ltr
                              : Directionality.of(context),
                          child: Text(
                            widget.reverse ? card.front : card.back,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        // Verb: stammformen + conjugation table
                        if (card.type == CardType.verb) ...[
                          if ((_stammformen ?? card.notes) != null && (_stammformen ?? card.notes)!.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _InfoRow(
                              icon: '🔄',
                              label: strings.stammformen,
                              value: (_stammformen ?? card.notes)!.replaceAll('|', ' – '),
                              color: const Color(0xFF8B5CF6),
                            ),
                          ],
                          if (_conjLoaded && _conjMap.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _ConjugationTable(conjMap: _conjMap),
                          ] else if (showBack && !_conjLoaded) ...[
                            const SizedBox(height: 12),
                            const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ],
                        ],
                        // Noun: front contains "der/die/das Word"
                        if (card.type == CardType.noun &&
                            card.notes != null &&
                            card.notes!.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _InfoRow(
                            icon: '📌',
                            label: 'Plural',
                            value:
                                card.notes!.split('–').skip(1).join('–').trim(),
                            color: AppColors.success,
                          ),
                        ],
                        if (card.example != null &&
                            card.example!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '📖 ${strings.example}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  card.example!,
                                  style: const TextStyle(fontSize: 14),
                                  textDirection: TextDirection.ltr,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (!showBack)
              Center(
                child: Text(
                  strings.tapToFlip,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String icon, label, value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: color),
              textDirection: TextDirection.ltr,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Rating Buttons ────────────────────────────────────────────────

class _RatingButtons extends StatelessWidget {
  final StudyCard card;
  final AppStrings strings;
  final void Function(int rating) onRate;

  const _RatingButtons({
    required this.card,
    required this.strings,
    required this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final review = card.review ??
        ReviewData(
          cardId: card.id ?? 0,
          dueDate: DateTime.now().millisecondsSinceEpoch,
        );
    final intervals = SrsAlgorithm.previewIntervals(
      easeFactor: review.easeFactor,
      interval: review.interval,
      repetitions: review.repetitions,
    );

    return Row(
      children: [
        Expanded(
          child: _RatingButton(
            label: strings.ratingAgain,
            interval: intervals[SrsAlgorithm.again]!,
            color: AppColors.ratingAgain,
            onTap: () => onRate(SrsAlgorithm.again),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _RatingButton(
            label: strings.ratingHard,
            interval: intervals[SrsAlgorithm.hard]!,
            color: AppColors.ratingHard,
            onTap: () => onRate(SrsAlgorithm.hard),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _RatingButton(
            label: strings.ratingGood,
            interval: intervals[SrsAlgorithm.good]!,
            color: AppColors.ratingGood,
            onTap: () => onRate(SrsAlgorithm.good),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _RatingButton(
            label: strings.ratingEasy,
            interval: intervals[SrsAlgorithm.easy]!,
            color: AppColors.ratingEasy,
            onTap: () => onRate(SrsAlgorithm.easy),
          ),
        ),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  final String label, interval;
  final Color color;
  final VoidCallback onTap;

  const _RatingButton({
    required this.label,
    required this.interval,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                interval,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.85), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Conjugation Table ─────────────────────────────────────────────

class _ConjugationTable extends StatefulWidget {
  final Map<String, Map<String, String>> conjMap;
  const _ConjugationTable({required this.conjMap});

  @override
  State<_ConjugationTable> createState() => _ConjugationTableState();
}

class _ConjugationTableState extends State<_ConjugationTable> {
  static const _tenseOrder = [
    'praesens',
    'praeteritum',
    'perfekt',
    'plusquamperfekt',
    'futur1',
    'imperativ'
  ];
  static const _tenseLabels = [
    'Präsens',
    'Präteritum',
    'Perfekt',
    'Plusquam.',
    'Futur',
    'Imperativ'
  ];
  static const _persons = conjugationPersons;

  String _selected = 'praesens';

  @override
  void initState() {
    super.initState();
    // default to first available tense
    final available =
        _tenseOrder.where((t) => widget.conjMap.containsKey(t)).toList();
    if (available.isNotEmpty) _selected = available.first;
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF8B5CF6);
    final available =
        _tenseOrder.where((t) => widget.conjMap.containsKey(t)).toList();
    final currentForms = widget.conjMap[_selected] ?? {};

    return Container(
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tense tab bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: available.map((t) {
                final idx = _tenseOrder.indexOf(t);
                final label = idx >= 0 ? _tenseLabels[idx] : t;
                final sel = t == _selected;
                return GestureDetector(
                  onTap: () => setState(() => _selected = t),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: sel ? accentColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sel
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: accentColor.withOpacity(0.15)),
          // Person rows
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: _persons.map((p) {
                var form = currentForms[p];
                if (form == null) {
                  if (p == 'er/sie/es') form = currentForms['er'];
                  if (p == 'sie/Sie') form = currentForms['sie'];
                }
                if (form == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 32,
                        child: Text(p,
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            )),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          form,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
