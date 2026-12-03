import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../../review/data/review_repository.dart';
import '../../models/practice_config.dart';
import '../widgets/practice_result_dialog.dart';

const _accent = Color(0xFF8B5CF6);

/// Canonical person order (matches the seed + add-card screen).
const _persons = ['ich', 'du', 'er/sie/es', 'wir', 'ihr', 'sie/Sie'];

/// One conjugation table to fill: a verb in a single tense, with the expected
/// form for each person.
class _ConjTable {
  final StudyCard card;
  final String tense; // praesens | praeteritum | ...
  final Map<String, String> forms; // person -> expected form

  const _ConjTable({
    required this.card,
    required this.tense,
    required this.forms,
  });
}

/// Verb conjugation practice: show a verb + tense and fill in all six person
/// forms. Uses the real `verb_conjugations` data (which until now was only
/// displayed on flashcards, never drilled).
class ConjugationPracticeScreen extends ConsumerStatefulWidget {
  final PracticeConfig? config;
  const ConjugationPracticeScreen({super.key, this.config});

  @override
  ConsumerState<ConjugationPracticeScreen> createState() =>
      _ConjugationPracticeScreenState();
}

class _ConjugationPracticeScreenState
    extends ConsumerState<ConjugationPracticeScreen> {
  List<_ConjTable> _tables = [];
  int _index = 0;
  bool _loading = true;
  bool _submitted = false;
  bool _overrideApplied = false;
  int _score = 0;
  int? _sessionId;
  late final DateTime _startTime;

  /// One controller per person row, reused across tables.
  final Map<String, TextEditingController> _controllers = {
    for (final p in _persons) p: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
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
        // Each verb can yield multiple tense tables; fetch enough
        // verbs to backfill toward the target table count.
        limit: target,
        masteredRatio: cfg.masteredRatio,
        newRatio: cfg.newRatio,
        type: CardType.verb,
      );
    } else {
      verbs = await repo.getAllCards(type: CardType.verb);
    }

    final tables = <_ConjTable>[];
    for (final verb in verbs) {
      if (verb.id == null) continue;
      final conjs = await repo.getConjugations(verb.id!);
      if (conjs.isEmpty) continue;

      final byTense = <String, Map<String, String>>{};
      for (final c in conjs) {
        final person = c.person == 'er'
            ? 'er/sie/es'
            : (c.person == 'sie' ? 'sie/Sie' : c.person);
        byTense.putIfAbsent(c.tense, () => {})[person] = c.form;
      }
      // Drill the core tenses that the seed populates.
      for (final tense in const ['praesens', 'praeteritum', 'perfekt']) {
        var forms = byTense[tense];
        if (tense == 'perfekt' && (forms == null || forms.isEmpty)) {
          final vd = await repo.getVerbDetails(verb.id!);
          if (vd != null && vd.auxiliary != null && vd.stammformen != null) {
            final stammParts =
                vd.stammformen!.split(RegExp(r'\s*–\s*|\s*\|\s*'));
            final participle =
                stammParts.length >= 3 ? stammParts[2].trim() : '';
            if (participle.isNotEmpty) {
              final List<String> auxConjs = vd.auxiliary == 'sein'
                  ? ['bin', 'bist', 'ist', 'sind', 'seid', 'sind']
                  : ['habe', 'hast', 'hat', 'haben', 'habt', 'haben'];
              final Map<String, String> generatedPerfekt = {};
              for (int i = 0; i < 6; i++) {
                generatedPerfekt[_persons[i]] = '${auxConjs[i]} $participle';
              }
              forms = generatedPerfekt;
            }
          }
        }
        if (forms == null || forms.isEmpty) continue;
        tables.add(_ConjTable(card: verb, tense: tense, forms: forms));
      }
    }

    final selected = _selectBalancedTenses(tables, target);
    if (!mounted) return;
    final sessionId = await ReviewRepository().startSession();
    if (!mounted) return;
    setState(() {
      _tables = selected;
      _sessionId = sessionId;
      _loading = false;
    });
  }

  String _tenseLabel(AppStrings s, String tense) {
    switch (tense) {
      case 'praesens':
        return s.praesens;
      case 'praeteritum':
        return s.praeteritum;
      case 'perfekt':
        return s.perfekt;
      case 'plusquamperfekt':
        return s.plusquamperfekt;
      case 'futur1':
        return s.futur1;
      case 'imperativ':
        return s.imperativ;
      default:
        return tense;
    }
  }

  List<_ConjTable> _selectBalancedTenses(List<_ConjTable> tables, int target) {
    final byTense = <String, List<_ConjTable>>{};
    for (final table in tables) {
      byTense.putIfAbsent(table.tense, () => []).add(table);
    }
    for (final tenseTables in byTense.values) {
      tenseTables.shuffle();
    }

    const coreTenses = ['praesens', 'praeteritum', 'perfekt'];
    final selected = <_ConjTable>[];
    while (selected.length < target) {
      var added = false;
      for (final tense in coreTenses) {
        final tenseTables = byTense[tense];
        if (tenseTables == null || tenseTables.isEmpty) continue;
        selected.add(tenseTables.removeLast());
        added = true;
        if (selected.length >= target) break;
      }
      if (!added) break;
    }

    if (selected.length < target) {
      final remaining = [
        for (final tenseTables in byTense.values) ...tenseTables,
      ]..shuffle();
      selected.addAll(remaining.take(target - selected.length));
    }
    selected.shuffle();
    return selected;
  }

  /// Persons that actually have an expected form for the current table.
  List<String> _activePersons(_ConjTable table) =>
      _persons.where((p) => table.forms.containsKey(p)).toList();

  bool _fieldCorrect(_ConjTable table, String person) {
    final expected = table.forms[person];
    if (expected == null) return false;
    final input = _controllers[person]!.text.trim().toLowerCase();
    return input == expected.trim().toLowerCase();
  }

  int _correctCount(_ConjTable table) =>
      _activePersons(table).where((p) => _fieldCorrect(table, p)).length;

  bool _allCorrect(_ConjTable table) =>
      _correctCount(table) == _activePersons(table).length;

  void _submit() {
    final table = _tables[_index];
    final allCorrect = _allCorrect(table);
    if (table.card.id != null) {
      ReviewRepository()
          .logCardResult(cardId: table.card.id!, correct: allCorrect);
    }
    setState(() {
      _submitted = true;
      if (allCorrect) _score++;
    });
    FocusScope.of(context).unfocus();
  }

  void _overrideCorrect() {
    final table = _tables[_index];
    if (_allCorrect(table)) return; // already counted
    if (_overrideApplied) return;
    if (table.card.id != null) {
      ReviewRepository().updateLastLogToCorrect(table.card.id!);
    }
    setState(() {
      _overrideApplied = true;
      _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _tables.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _submitted = false;
      _overrideApplied = false;
    });
    for (final c in _controllers.values) {
      c.clear();
    }
  }

  Future<void> _showResult() async {
    if (_sessionId != null) {
      await ReviewRepository().endSession(
        sessionId: _sessionId!,
        cardsReviewed: _tables.length,
        correctCount: _score,
      );
    }
    if (!mounted) return;
    await PracticeResultDialog.show(
      context,
      score: _score,
      total: _tables.length,
      elapsed: DateTime.now().difference(_startTime),
      successEmoji: '⚡',
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _score = 0;
          _submitted = false;
          _overrideApplied = false;
          _tables.shuffle();
        });
        for (final c in _controllers.values) {
          c.clear();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_tables.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.conjugations)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('⚡', style: TextStyle(fontSize: 64)),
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

    final table = _tables[_index];
    final persons = _activePersons(table);
    final progress = (_index + 1) / _tables.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/practice'),
        ),
        title: Column(
          children: [
            Text('${_index + 1} / ${_tables.length}',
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
                  // Header: verb + tense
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
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withOpacity(0.10),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              table.card.front,
                              style: const TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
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
                            _tenseLabel(s, table.tense),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _accent),
                          ),
                        ),
                        if (_submitted) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${_correctCount(table)} / ${persons.length}',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final person in persons)
                    _ConjRow(
                      person: person,
                      controller: _controllers[person]!,
                      expected: table.forms[person]!,
                      submitted: _submitted,
                      correct: _submitted && _fieldCorrect(table, person),
                      onSubmitted: _submitted ? null : _submit,
                    ),
                ],
              ),
            ),
            // Action buttons
            Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 0, 20, MediaQuery.of(context).padding.bottom + 12),
              child: Column(
                children: [
                  if (_submitted && !_allCorrect(table) && !_overrideApplied)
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
                            ? (_index + 1 >= _tables.length ? s.finish : s.next)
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

/// One person row in the conjugation table — an input before submit, a
/// correct/incorrect result with the expected form revealed after.
class _ConjRow extends StatelessWidget {
  final String person;
  final TextEditingController controller;
  final String expected;
  final bool submitted;
  final bool correct;
  final VoidCallback? onSubmitted;

  const _ConjRow({
    required this.person,
    required this.controller,
    required this.expected,
    required this.submitted,
    required this.correct,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final color = correct ? const Color(0xFF22A06B) : const Color(0xFFE5484D);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              person,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: submitted
                ? Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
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
                    onSubmitted: (_) => onSubmitted?.call(),
                  ),
          ),
        ],
      ),
    );
  }
}
