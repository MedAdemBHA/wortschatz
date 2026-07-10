import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/verb_forms.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../../review/data/review_repository.dart';
import '../../models/practice_config.dart';
import '../widgets/practice_result_dialog.dart';

const _accent = Color(0xFF8B5CF6);

/// One verb to drill: infinitive shown, principal parts asked.
class _StammformenItem {
  final StudyCard card;
  final String? praeteritum;
  final String? partizip;
  final String? auxiliary; // 'haben' | 'sein' | null when unknown

  const _StammformenItem({
    required this.card,
    required this.praeteritum,
    required this.partizip,
    required this.auxiliary,
  });
}

/// Principal-parts drill: show the infinitive, type Präteritum and
/// Partizip II and pick the auxiliary. The three forms are pulled from
/// Stammformen when stored, and reconstructed from the conjugation table
/// (Präteritum ich-form, Perfekt "hat gemacht" → "gemacht") when not.
class StammformenPracticeScreen extends ConsumerStatefulWidget {
  final PracticeConfig? config;
  const StammformenPracticeScreen({super.key, this.config});

  @override
  ConsumerState<StammformenPracticeScreen> createState() =>
      _StammformenPracticeScreenState();
}

class _StammformenPracticeScreenState
    extends ConsumerState<StammformenPracticeScreen> {
  List<_StammformenItem> _items = [];
  int _index = 0;
  bool _loading = true;
  bool _submitted = false;
  int _score = 0;
  int? _sessionId;
  late final DateTime _startTime;

  final _praetController = TextEditingController();
  final _partizipController = TextEditingController();
  String? _auxChoice;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _load();
  }

  @override
  void dispose() {
    _praetController.dispose();
    _partizipController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = CardRepository();
    final cfg = widget.config;
    final target = cfg?.sessionSize ?? 20;
    final List<StudyCard> verbs;
    if (cfg != null) {
      verbs = await repo.getSmartCards(
        deckId: cfg.deckId,
        limit: target,
        masteredRatio: cfg.masteredRatio,
        newRatio: cfg.newRatio,
        type: CardType.verb,
      );
    } else {
      verbs = await repo.getAllCards(type: CardType.verb);
    }

    final items = <_StammformenItem>[];
    for (final verb in verbs) {
      if (verb.id == null) continue;
      final vd = await repo.getVerbDetails(verb.id!);

      String? praet;
      String? partizip;
      String? aux = vd?.auxiliary;

      if (vd != null &&
          vd.stammformen != null &&
          vd.stammformen!.isNotEmpty) {
        final parts = vd.stammformen!.split(RegExp(r'\s*–\s*|\s*\|\s*'));
        if (parts.length >= 2 && parts[1].trim().isNotEmpty) {
          praet = parts[1].trim();
        }
        if (parts.length >= 3 && parts[2].trim().isNotEmpty) {
          partizip = parts[2].trim();
        }
      }

      // Reconstruct missing parts from the stored conjugation table.
      if (praet == null || partizip == null || aux == null) {
        final conjs = await repo.getConjugations(verb.id!);
        if (praet == null) {
          for (final c in conjs) {
            if (c.tense == 'praeteritum' &&
                (c.person == 'ich' || c.person == 'er' ||
                    c.person == 'er/sie/es')) {
              praet = c.form.trim();
              break;
            }
          }
        }
        if (partizip == null || aux == null) {
          for (final c in conjs) {
            if (c.tense != 'perfekt') continue;
            final tokens = c.form.trim().split(RegExp(r'\s+'));
            if (tokens.length < 2) continue;
            partizip ??= tokens.last;
            aux ??= const ['bin', 'bist', 'ist', 'sind', 'seid']
                    .contains(tokens.first.toLowerCase())
                ? 'sein'
                : 'haben';
            break;
          }
        }
      }

      // Regular verbs can have their participle derived from the infinitive.
      if (partizip == null && vd != null) {
        final perfekt = buildPerfektForms(
          infinitiv: vd.infinitiv,
          verbType: vd.verbType,
          auxiliary: vd.auxiliary,
          stammformen: vd.stammformen,
        );
        if (perfekt != null) {
          partizip = perfekt['ich']!.split(' ').last;
          aux ??= vd.auxiliary ?? 'haben';
        }
      }

      if (praet == null && partizip == null) continue;
      items.add(_StammformenItem(
        card: verb,
        praeteritum: praet,
        partizip: partizip,
        auxiliary: (aux == 'haben' || aux == 'sein') ? aux : null,
      ));
    }

    items.shuffle();
    final selected = items.take(target).toList();
    if (!mounted) return;
    final sessionId = await ReviewRepository().startSession();
    if (!mounted) return;
    setState(() {
      _items = selected;
      _sessionId = sessionId;
      _loading = false;
    });
  }

  bool _praetCorrect(_StammformenItem item) =>
      item.praeteritum != null &&
      _praetController.text.trim().toLowerCase() ==
          item.praeteritum!.trim().toLowerCase();

  bool _partizipCorrect(_StammformenItem item) =>
      item.partizip != null &&
      _partizipController.text.trim().toLowerCase() ==
          item.partizip!.trim().toLowerCase();

  bool _auxCorrect(_StammformenItem item) =>
      item.auxiliary != null && _auxChoice == item.auxiliary;

  bool _allCorrect(_StammformenItem item) =>
      (item.praeteritum == null || _praetCorrect(item)) &&
      (item.partizip == null || _partizipCorrect(item)) &&
      (item.auxiliary == null || _auxCorrect(item));

  void _submit() {
    final item = _items[_index];
    final allCorrect = _allCorrect(item);
    if (item.card.id != null) {
      ReviewRepository()
          .logCardResult(cardId: item.card.id!, correct: allCorrect);
    }
    setState(() {
      _submitted = true;
      if (allCorrect) _score++;
    });
    FocusScope.of(context).unfocus();
  }

  void _overrideCorrect() {
    final item = _items[_index];
    if (_allCorrect(item)) return;
    if (item.card.id != null) {
      ReviewRepository().updateLastLogToCorrect(item.card.id!);
    }
    setState(() => _score++);
  }

  void _next() {
    if (_index + 1 >= _items.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _submitted = false;
      _auxChoice = null;
    });
    _praetController.clear();
    _partizipController.clear();
  }

  Future<void> _showResult() async {
    if (_sessionId != null) {
      await ReviewRepository().endSession(
        sessionId: _sessionId!,
        cardsReviewed: _items.length,
        correctCount: _score,
      );
    }
    if (!mounted) return;
    await PracticeResultDialog.show(
      context,
      score: _score,
      total: _items.length,
      elapsed: DateTime.now().difference(_startTime),
      successEmoji: '📜',
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _score = 0;
          _submitted = false;
          _auxChoice = null;
          _items.shuffle();
        });
        _praetController.clear();
        _partizipController.clear();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.stammformen)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📜', style: TextStyle(fontSize: 64)),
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

    final item = _items[_index];
    final progress = (_index + 1) / _items.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/practice'),
        ),
        title: Column(
          children: [
            Text('${_index + 1} / ${_items.length}',
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: Theme.of(context).dividerColor,
                color: _accent,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('✅ $_score',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Header: the infinitive
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.alphaBlend(_accent.withOpacity(0.06),
                              Theme.of(context).cardColor),
                          Theme.of(context).cardColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: _accent.withOpacity(0.18)),
                    ),
                    child: Column(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              item.card.front,
                              style: const TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.card.back,
                          style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: _accent.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s.stammformen,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (item.praeteritum != null)
                    _FormRow(
                      label: s.praeteritum,
                      controller: _praetController,
                      expected: item.praeteritum!,
                      submitted: _submitted,
                      correct: _submitted && _praetCorrect(item),
                    ),
                  if (item.partizip != null)
                    _FormRow(
                      label: 'Partizip II',
                      controller: _partizipController,
                      expected: item.partizip!,
                      submitted: _submitted,
                      correct: _submitted && _partizipCorrect(item),
                    ),
                  if (item.auxiliary != null) ...[
                    const SizedBox(height: 4),
                    Text(s.auxiliary,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['haben', 'sein'].map((aux) {
                        final selected = _auxChoice == aux;
                        Color? borderColor;
                        Color? fillColor;
                        if (_submitted) {
                          if (aux == item.auxiliary) {
                            borderColor = const Color(0xFF22A06B);
                            fillColor =
                                const Color(0xFF22A06B).withOpacity(0.12);
                          } else if (selected) {
                            borderColor = const Color(0xFFE5484D);
                            fillColor =
                                const Color(0xFFE5484D).withOpacity(0.12);
                          }
                        } else if (selected) {
                          borderColor = _accent;
                          fillColor = _accent.withOpacity(0.12);
                        }
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: GestureDetector(
                              onTap: _submitted
                                  ? null
                                  : () => setState(() => _auxChoice = aux),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                height: 44,
                                decoration: BoxDecoration(
                                  color: fillColor ?? Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: borderColor ??
                                        Theme.of(context).dividerColor,
                                    width: borderColor != null ? 2 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    aux,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: borderColor ??
                                          Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            // Action buttons
            Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 0, 20, MediaQuery.of(context).padding.bottom + 12),
              child: Column(
                children: [
                  if (_submitted && !_allCorrect(item))
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: _overrideCorrect,
                        icon: const Text('↩', style: TextStyle(fontSize: 14)),
                        label: Text(s.markCorrect,
                            style: const TextStyle(fontSize: 13)),
                        style: TextButton.styleFrom(foregroundColor: _accent),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _submitted ? _next : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: _accent),
                      child: Text(
                        _submitted
                            ? (_index + 1 >= _items.length ? s.finish : s.next)
                            : s.confirm,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One principal-part row — input before submit, result after.
class _FormRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String expected;
  final bool submitted;
  final bool correct;

  const _FormRow({
    required this.label,
    required this.controller,
    required this.expected,
    required this.submitted,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) {
    final color = correct ? const Color(0xFF22A06B) : const Color(0xFFE5484D);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          submitted
              ? Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      Icon(correct ? Icons.check_circle : Icons.cancel,
                          size: 18, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            correct
                                ? expected
                                : '${controller.text.trim().isEmpty ? '—' : controller.text.trim()}  →  $expected',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: color),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : TextField(
                  controller: controller,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '…',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                  ),
                  textInputAction: TextInputAction.next,
                ),
        ],
      ),
    );
  }
}
