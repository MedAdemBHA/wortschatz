import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/verb_forms.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../models/practice_config.dart';
import '../widgets/practice_result_dialog.dart';

const _micRed = Color(0xFFE5484D);

/// One card of the speaking session: the word, an optional grammar subtitle
/// (verb principal parts / noun plural) and the translation lines.
class _SpeakingItem {
  final StudyCard card;
  final String? subtitle;
  final List<String> translations;

  const _SpeakingItem({
    required this.card,
    required this.subtitle,
    required this.translations,
  });
}

/// Repeat-the-word pronunciation practice: the app says the word (TTS), the
/// learner repeats it into the mic (checked with on-device speech
/// recognition), then reveals the translation. No SRS impact — this drills
/// the mouth, not the schedule.
class SpeakingPracticeScreen extends ConsumerStatefulWidget {
  final PracticeConfig? config;
  const SpeakingPracticeScreen({super.key, this.config});

  @override
  ConsumerState<SpeakingPracticeScreen> createState() =>
      _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState
    extends ConsumerState<SpeakingPracticeScreen> {
  List<_SpeakingItem> _items = [];
  int _index = 0;
  bool _loading = true;
  bool _revealed = false;
  late final DateTime _startTime;

  final SpeechToText _speech = SpeechToText();
  bool? _speechAvailable; // null = not initialized yet
  bool _listening = false;
  String? _recognized;
  bool _matched = false;
  final Set<int> _matchedCards = {};

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _load();
  }

  @override
  void dispose() {
    _speech.cancel();
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = CardRepository();
    final cfg = widget.config;
    final List<StudyCard> cards;
    if (cfg != null) {
      cards = await repo.getSmartCards(
        deckId: cfg.deckId,
        limit: cfg.sessionSize,
        masteredRatio: cfg.masteredRatio,
        newRatio: cfg.newRatio,
        type: cfg.cardTypeFilter,
      );
    } else {
      cards = (await repo.getAllCards()).take(20).toList();
    }

    final items = <_SpeakingItem>[];
    for (final card in cards) {
      String? subtitle;
      if (card.type == CardType.verb && card.id != null) {
        subtitle = await _verbSubtitle(repo, card);
      } else if (card.type == CardType.noun &&
          card.notes != null &&
          card.notes!.contains('–')) {
        // "der Tisch – die Tische"
        subtitle = card.notes;
      }
      final translations = card.back
          .split('/')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      items.add(_SpeakingItem(
        card: card,
        subtitle: subtitle,
        translations: translations.isEmpty ? [card.back] : translations,
      ));
    }

    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
    if (items.isNotEmpty) _speakCurrent();
  }

  /// "gibt · gab · hat gegeben" from the stored er/sie/es conjugations, with
  /// the Perfekt generated when missing; falls back to the Stammformen notes.
  Future<String?> _verbSubtitle(CardRepository repo, StudyCard card) async {
    final conjs = await repo.getConjugations(card.id!);
    String? praesens, praeteritum, perfekt;
    for (final c in conjs) {
      final isEr = c.person == 'er' || c.person == 'er/sie/es';
      if (!isEr) continue;
      switch (c.tense) {
        case 'praesens':
          praesens = c.form;
        case 'praeteritum':
          praeteritum = c.form;
        case 'perfekt':
          perfekt = c.form;
      }
    }
    if (perfekt == null) {
      final vd = await repo.getVerbDetails(card.id!);
      if (vd != null) {
        perfekt = buildPerfektForms(
          infinitiv: vd.infinitiv,
          verbType: vd.verbType,
          auxiliary: vd.auxiliary,
          stammformen: vd.stammformen,
        )?['er/sie/es'];
      }
    }
    final parts =
        [praesens, praeteritum, perfekt].whereType<String>().toList();
    if (parts.isNotEmpty) return parts.join(' · ');
    return card.notes;
  }

  void _speakCurrent() {
    if (_items.isEmpty) return;
    TtsService.instance.speak(_items[_index].card.front);
  }

  // ── Speech recognition ────────────────────────────────────────────

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    // Don't let the mic hear the phone's own TTS.
    await TtsService.instance.stop();
    _speechAvailable ??= await _speech.initialize();
    if (_speechAvailable != true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.strings.micUnavailable)),
        );
      }
      return;
    }
    setState(() {
      _listening = true;
      _recognized = null;
      _matched = false;
    });
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: 'de_DE',
        partialResults: true,
        cancelOnError: true,
      ),
      onResult: (result) {
        if (!mounted) return;
        final heard = result.recognizedWords;
        final matched = _matches(_items[_index].card.front, heard);
        setState(() {
          _recognized = heard;
          _matched = matched;
          if (result.finalResult) _listening = false;
        });
        if (matched && _items[_index].card.id != null) {
          _matchedCards.add(_items[_index].card.id!);
        }
      },
    );
  }

  /// Lenient pronunciation check: the recognizer heard the word/phrase (or
  /// most of its content words, for sentences).
  bool _matches(String expected, String heard) {
    String norm(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r"""[.,!?;:'"„“()\-]"""), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final e = norm(expected);
    final h = norm(heard);
    if (h.isEmpty || e.isEmpty) return false;
    if (h.contains(e)) return true;
    final eTokens = e.split(' ').where((t) => t.length > 1).toList();
    if (eTokens.isEmpty) return h == e;
    final hTokens = h.split(' ').toSet();
    final hits = eTokens.where(hTokens.contains).length;
    return hits / eTokens.length >= 0.7;
  }

  // ── Navigation ────────────────────────────────────────────────────

  void _next() {
    if (_index + 1 >= _items.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _revealed = false;
      _recognized = null;
      _matched = false;
      _listening = false;
    });
    _speech.stop();
    _speakCurrent();
  }

  Future<void> _showResult() async {
    await PracticeResultDialog.show(
      context,
      score: _matchedCards.length,
      total: _items.length,
      elapsed: DateTime.now().difference(_startTime),
      successEmoji: '🎤',
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _revealed = false;
          _recognized = null;
          _matched = false;
          _matchedCards.clear();
          _items.shuffle();
        });
        _speakCurrent();
      },
    );
  }

  // ── UI ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = context.strings;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(s.practiceSpeaking)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🎤', style: TextStyle(fontSize: 64)),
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
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      // ── Speaker header (our "native speaker") ──
                      Container(
                        width: double.infinity,
                        color: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: GestureDetector(
                            onTap: _speakCurrent,
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.15),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.6),
                                    width: 2),
                              ),
                              child: const Icon(Icons.volume_up_rounded,
                                  color: Colors.white, size: 40),
                            ),
                          ),
                        ),
                      ),
                      // ── The word ──
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item.card.front,
                                      style: const TextStyle(
                                          fontSize: 40,
                                          fontWeight: FontWeight.w800),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                if (item.subtitle != null) ...[
                                  const SizedBox(height: 6),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      item.subtitle!,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontStyle: FontStyle.italic,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      // ── Prompt bubble / revealed translations ──
                      Expanded(
                        flex: 6,
                        child: Container(
                          width: double.infinity,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                          child: Column(
                            children: [
                              Expanded(
                                child: _revealed
                                    ? _RevealedAnswer(item: item)
                                    : Center(
                                        child: _PromptBubble(
                                          title: s.repeatWord,
                                          subtitle: s.doYourBest,
                                        ),
                                      ),
                              ),
                              if (_recognized != null ||
                                  _listening) ...[
                                const SizedBox(height: 8),
                                _HeardPill(
                                  listening: _listening,
                                  recognized: _recognized,
                                  matched: _matched,
                                ),
                              ],
                              const SizedBox(height: 10),
                              // ── Mic button ──
                              GestureDetector(
                                onTap: _toggleMic,
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _micRed,
                                    border: Border.all(
                                      color: _listening
                                          ? _micRed.withOpacity(0.35)
                                          : Colors.transparent,
                                      width: 5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _micRed.withOpacity(
                                            _listening ? 0.5 : 0.25),
                                        blurRadius: _listening ? 22 : 10,
                                        spreadRadius: _listening ? 4 : 0,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _listening
                                        ? Icons.stop_rounded
                                        : Icons.mic_rounded,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ── Reveal / Next ──
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _revealed
                      ? _next
                      : () => setState(() => _revealed = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _revealed ? AppColors.success : AppColors.warning,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.arrow_circle_right_outlined),
                  label: Text(
                    _revealed
                        ? (_index + 1 >= _items.length ? s.finish : s.next)
                        : s.reveal,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Repeat the word — Do your best!" speech bubble.
class _PromptBubble extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PromptBubble({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )),
        ],
      ),
    );
  }
}

/// The translation lines shown after reveal, plus example/notes extras.
class _RevealedAnswer extends StatelessWidget {
  final _SpeakingItem item;
  const _RevealedAnswer({required this.item});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          for (var i = 0; i < item.translations.length; i++) ...[
            if (i > 0) Divider(color: Theme.of(context).dividerColor),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                item.translations[i],
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (item.card.example != null &&
              item.card.example!.isNotEmpty &&
              item.card.example != item.card.front) ...[
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '📖 ${item.card.example!}',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (item.card.type != CardType.verb &&
              item.subtitle == null &&
              item.card.notes != null &&
              item.card.notes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                item.card.notes!,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the microphone heard, with a check when it matches the word.
class _HeardPill extends StatelessWidget {
  final bool listening;
  final String? recognized;
  final bool matched;

  const _HeardPill({
    required this.listening,
    required this.recognized,
    required this.matched,
  });

  @override
  Widget build(BuildContext context) {
    final color = matched
        ? const Color(0xFF22A06B)
        : Theme.of(context).colorScheme.onSurfaceVariant;
    final text = recognized == null || recognized!.isEmpty
        ? '…'
        : recognized!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: (matched ? const Color(0xFF22A06B) : Colors.black)
            .withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            matched
                ? Icons.check_circle_rounded
                : (listening ? Icons.graphic_eq_rounded : Icons.hearing),
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
