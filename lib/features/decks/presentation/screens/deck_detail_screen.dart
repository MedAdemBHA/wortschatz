import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/card.dart';
import '../../../cards/data/card_repository.dart';
import '../../../cards/presentation/providers/cards_provider.dart';
import '../providers/decks_provider.dart';

class DeckDetailScreen extends ConsumerStatefulWidget {
  final int deckId;
  const DeckDetailScreen({super.key, required this.deckId});

  @override
  ConsumerState<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends ConsumerState<DeckDetailScreen>
    with SingleTickerProviderStateMixin {
  CardType? _filterType;
  bool _fabExpanded = false;
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    setState(() => _fabExpanded = !_fabExpanded);
    if (_fabExpanded) {
      _fabController.forward();
    } else {
      _fabController.reverse();
    }
  }

  void _addCard(CardType type) {
    _toggleFab();
    context.push('/decks/${widget.deckId}/add?type=${type.name}');
  }

  Future<bool?> _confirmDeleteCard(BuildContext context) {
    final s = context.strings;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: const Text('Delete this card?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel)),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(s.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final deck = ref.watch(deckByIdProvider(widget.deckId));
    final cards = ref.watch(cardsByDeckProvider(widget.deckId));

    return GestureDetector(
      onTap: () {
        if (_fabExpanded) _toggleFab();
      },
      child: Scaffold(
        appBar: AppBar(
          title: deck.maybeWhen(
            data: (d) => Text(d?.name ?? s.paper),
            orElse: () => Text(s.paper),
          ),
        ),
        floatingActionButton: _ExpandableFab(
          isOpen: _fabExpanded,
          controller: _fabController,
          onToggle: _toggleFab,
          children: [
            _FabChild(
              label: '💬 ${s.phrase}',
              color: AppColors.primary,
              onTap: () => _addCard(CardType.sentence),
            ),
            _FabChild(
              label: '⚡ ${s.verb}',
              color: AppColors.warning,
              onTap: () => _addCard(CardType.verb),
            ),
            _FabChild(
              label: '📝 ${s.noun}',
              color: AppColors.success,
              onTap: () => _addCard(CardType.noun),
            ),
            _FabChild(
              label: '🔗 ${s.preposition}',
              color: const Color(0xFF8B5CF6),
              onTap: () => _addCard(CardType.preposition),
            ),
          ],
        ),
        body: Column(
          children: [
            // Stats card
            Padding(
              padding: const EdgeInsets.all(16),
              child: cards.when(
                data: (list) {
                  final due = list.where((c) => c.review?.isDue ?? true).length;
                  return _DeckStatsCard(
                    total: list.length,
                    due: due,
                    mastered: list
                        .where((c) => c.review?.status == 'mastered')
                        .length,
                    // Verbs are practiced via Practice → Verbs & Conjugation,
                    // so the review session only covers the other card types.
                    reviewable:
                        list.where((c) => c.type != CardType.verb).length,
                    deckId: widget.deckId,
                  );
                },
                loading: () => const SizedBox(height: 100),
                error: (e, _) => const SizedBox.shrink(),
              ),
            ),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _FilterChip(
                    label: s.all,
                    selected: _filterType == null,
                    onTap: () => setState(() => _filterType = null),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '💬 ${s.phrase}',
                    selected: _filterType == CardType.sentence,
                    color: AppColors.primary,
                    onTap: () =>
                        setState(() => _filterType = CardType.sentence),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '⚡ ${s.verb}',
                    selected: _filterType == CardType.verb,
                    color: AppColors.warning,
                    onTap: () => setState(() => _filterType = CardType.verb),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '📝 ${s.noun}',
                    selected: _filterType == CardType.noun,
                    color: AppColors.success,
                    onTap: () => setState(() => _filterType = CardType.noun),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: '🔗 ${s.preposition}',
                    selected: _filterType == CardType.preposition,
                    color: const Color(0xFF8B5CF6),
                    onTap: () =>
                        setState(() => _filterType = CardType.preposition),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: cards.when(
                data: (list) {
                  final filtered = _filterType == null
                      ? list
                      : list.where((c) => c.type == _filterType).toList();
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('📭', style: TextStyle(fontSize: 64)),
                            const SizedBox(height: 12),
                            Text(s.noCardsYet,
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(s.noCardsSubtitle,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant),
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) => _CardListItem(
                      card: filtered[i],
                      deckId: widget.deckId,
                      onDelete: () async {
                        final confirmed = await _confirmDeleteCard(context);
                        if (confirmed == true && context.mounted) {
                          await CardRepository().deleteCard(filtered[i].id!);
                          ref.invalidate(cardsByDeckProvider(widget.deckId));
                          return true;
                        }
                        return false;
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('${s.genericError}: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Expandable FAB ────────────────────────────────────────────────

class _FabChild {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _FabChild(
      {required this.label, required this.color, required this.onTap});
}

class _ExpandableFab extends StatelessWidget {
  final bool isOpen;
  final AnimationController controller;
  final VoidCallback onToggle;
  final List<_FabChild> children;

  const _ExpandableFab({
    required this.isOpen,
    required this.controller,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (isOpen)
          ...children.reversed.map((child) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Text(
                      child.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton.small(
                    heroTag: child.label,
                    backgroundColor: child.color,
                    onPressed: child.onTap,
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            );
          }),
        FloatingActionButton(
          heroTag: 'main_fab',
          onPressed: onToggle,
          backgroundColor: AppColors.primary,
          child: AnimatedRotation(
            turns: isOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 220),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

// ── Stats Card ────────────────────────────────────────────────────

class _DeckStatsCard extends StatelessWidget {
  final int total, due, mastered, reviewable, deckId;

  const _DeckStatsCard({
    required this.total,
    required this.due,
    required this.mastered,
    required this.reviewable,
    required this.deckId,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatColumn(value: '$total', label: s.cards),
                _StatColumn(
                    value: '$due', label: s.dueToday, color: AppColors.error),
                _StatColumn(
                    value: '$mastered',
                    label: s.statusMastered,
                    color: AppColors.success),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: reviewable > 0
                    ? () => context.push('/review/$deckId')
                    : null,
                icon: const Icon(Icons.play_arrow),
                label: Text(reviewable > 0
                    ? '${s.startReview} ($reviewable)'
                    : s.startReview),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value, label;
  final Color? color;

  const _StatColumn({required this.value, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

// ── Filter Chip ───────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withOpacity(0.12)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? activeColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:
                selected ? activeColor : Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ── Card List Item ────────────────────────────────────────────────

class _CardListItem extends StatelessWidget {
  final StudyCard card;
  final int deckId;
  final Future<bool> Function() onDelete;
  const _CardListItem({
    required this.card,
    required this.deckId,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    String typeIcon;
    Color typeColor;
    switch (card.type) {
      case CardType.sentence:
        typeIcon = '💬';
        typeColor = AppColors.primary;
        break;
      case CardType.verb:
        typeIcon = '⚡';
        typeColor = AppColors.warning;
        break;
      case CardType.noun:
        typeIcon = '📝';
        typeColor = AppColors.success;
        break;
      case CardType.preposition:
        typeIcon = '🔗';
        typeColor = const Color(0xFF8B5CF6);
        break;
    }

    return Dismissible(
      key: ValueKey(card.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.push('/decks/$deckId/cards/${card.id}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                      child:
                          Text(typeIcon, style: const TextStyle(fontSize: 18))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.front,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                        textDirection: TextDirection.ltr,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        card.back,
                        style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13),
                      ),
                      if (card.notes != null && card.notes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          card.notes!,
                          style: TextStyle(
                              color: typeColor.withOpacity(0.7),
                              fontSize: 11,
                              fontStyle: FontStyle.italic),
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    if (card.review?.status == 'mastered')
                      Icon(Icons.verified, color: AppColors.success, size: 18),
                    Icon(Icons.chevron_right,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
