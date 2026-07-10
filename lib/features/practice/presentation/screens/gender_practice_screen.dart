import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../../review/data/review_repository.dart';
import '../../models/practice_config.dart';
import '../widgets/practice_result_dialog.dart';

const _articles = ['der', 'die', 'das'];

Color _articleColor(String article) {
  switch (article) {
    case 'der':
      return AppColors.articleDer;
    case 'die':
      return AppColors.articleDie;
    default:
      return AppColors.articleDas;
  }
}

/// One noun to guess: bare word, its article, plural and translation lines.
class _GenderItem {
  final StudyCard card;
  final String noun; // front without the leading article
  final String article; // der | die | das
  final String? plural; // "die Jahre", null when uncountable
  final List<String> translations;

  const _GenderItem({
    required this.card,
    required this.noun,
    required this.article,
    required this.plural,
    required this.translations,
  });
}

/// der/die/das drill: the bare noun is shown with its translations and the
/// learner picks the definite article. Wrong picks reveal the right one in
/// its article color, and the full form is spoken so the article and noun
/// are memorized as one chunk.
class GenderPracticeScreen extends ConsumerStatefulWidget {
  final PracticeConfig? config;
  const GenderPracticeScreen({super.key, this.config});

  @override
  ConsumerState<GenderPracticeScreen> createState() =>
      _GenderPracticeScreenState();
}

class _GenderPracticeScreenState extends ConsumerState<GenderPracticeScreen> {
  List<_GenderItem> _items = [];
  int _index = 0;
  bool _loading = true;
  String? _selected; // the article the learner picked; null = not answered
  int _score = 0;
  int? _sessionId;
  late final DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _load();
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = CardRepository();
    final cfg = widget.config;
    final target = cfg?.sessionSize ?? 20;
    final List<StudyCard> pool;
    if (cfg != null) {
      // Over-fetch: only nouns with stored article details are usable.
      pool = await repo.getSmartCards(
        deckId: cfg.deckId,
        limit: target * 3 < 60 ? 60 : target * 3,
        masteredRatio: cfg.masteredRatio,
        newRatio: cfg.newRatio,
        type: CardType.noun,
      );
    } else {
      pool = await repo.getAllCards(type: CardType.noun);
    }

    final items = <_GenderItem>[];
    for (final card in pool) {
      if (card.id == null) continue;
      final nd = await repo.getNounDetails(card.id!);
      if (nd == null || !_articles.contains(nd.article)) continue;

      final noun = card.front
          .replaceFirst(RegExp(r'^(der|die|das)\s+', caseSensitive: false), '')
          .trim();
      if (noun.isEmpty) continue;

      final plural = (nd.plural == null ||
              nd.plural!.trim().isEmpty ||
              nd.plural!.trim() == '—')
          ? null
          : nd.plural!.trim();

      final translations = card.back
          .split('/')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      items.add(_GenderItem(
        card: card,
        noun: noun,
        article: nd.article,
        plural: plural,
        translations: translations.isEmpty ? [card.back] : translations,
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

  void _answer(String article) {
    if (_selected != null) return;
    final item = _items[_index];
    final correct = article == item.article;
    if (item.card.id != null) {
      ReviewRepository().logCardResult(cardId: item.card.id!, correct: correct);
    }
    setState(() {
      _selected = article;
      if (correct) _score++;
    });
    // Hear article + noun as one chunk — that's how genders stick.
    TtsService.instance.speak('${item.article} ${item.noun}');
  }

  void _next() {
    if (_index + 1 >= _items.length) {
      _showResult();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
    });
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
      successEmoji: '🅰️',
      strings: context.strings,
      onHome: () => context.go('/'),
      onRetry: () {
        setState(() {
          _index = 0;
          _score = 0;
          _selected = null;
          _items.shuffle();
        });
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
        appBar: AppBar(title: Text(s.practiceGenders)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🅰️', style: TextStyle(fontSize: 64)),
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
    final answered = _selected != null;
    final correct = _selected == item.article;
    final accent = _articleColor(item.article);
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
                      // ── Question band → article-colored result band ──
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: double.infinity,
                        color: answered
                            ? accent
                            : Theme.of(context).colorScheme.inverseSurface,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 26),
                        child: answered
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    correct
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    item.article.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                s.whichArticle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onInverseSurface,
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                      ),
                      // ── The noun ──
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
                                      answered
                                          ? '${item.article} ${item.noun}'
                                          : item.noun,
                                      style: TextStyle(
                                        fontSize: 38,
                                        fontWeight: FontWeight.w800,
                                        color: answered ? accent : null,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                if (answered && item.plural != null) ...[
                                  const SizedBox(height: 6),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      item.plural!,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontStyle: FontStyle.italic,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      // ── Translations (always visible) ──
                      Expanded(
                        flex: 4,
                        child: Container(
                          width: double.infinity,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                for (var i = 0;
                                    i < item.translations.length;
                                    i++) ...[
                                  if (i > 0)
                                    Divider(
                                        color:
                                            Theme.of(context).dividerColor),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 6),
                                    child: Text(
                                      item.translations[i],
                                      style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w600),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // ── DER / DIE / DAS → Next ──
              if (!answered)
                Row(
                  children: [
                    for (final article in _articles) ...[
                      Expanded(
                        child: SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () => _answer(article),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .inverseSurface,
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .onInverseSurface,
                            ),
                            child: Text(
                              article.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (article != _articles.last) const SizedBox(width: 10),
                    ],
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.arrow_circle_right_outlined),
                    label: Text(
                      _index + 1 >= _items.length ? s.finish : s.next,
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
