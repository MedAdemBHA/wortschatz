import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/decks/data/deck_repository.dart';
import '../../../../shared/models/deck.dart';
import '../../models/exercise_type.dart';
import '../../logic/mixed_practice_planner.dart';
import '../../logic/practice_availability_service.dart';
import '../../models/practice_config.dart';
import '../../models/practice_mode.dart';

class PracticeConfigSheet extends StatefulWidget {
  final PracticeMode mode;
  final void Function(ExerciseType interaction, PracticeConfig config) onStart;

  const PracticeConfigSheet({
    super.key,
    required this.mode,
    required this.onStart,
  });

  @override
  State<PracticeConfigSheet> createState() => _PracticeConfigSheetState();
}

class _PracticeConfigSheetState extends State<PracticeConfigSheet> {
  late PracticeConfig _config;
  late ExerciseType _interaction;
  List<Deck> _decks = [];
  bool _loadingDecks = true;
  bool _loadingPreview = false;
  MixedPracticePlan? _mixedPreview;
  int _previewRequestId = 0;
  bool _loadingAvailability = true;
  PracticeAvailability? _availability;
  int _availabilityRequestId = 0;

  static const _sizes = [10, 20, 30, 50];

  @override
  void initState() {
    super.initState();
    _config = PracticeConfig(cardTypeFilter: widget.mode.cardType);
    _interaction = widget.mode.interactions.first;
    _loadDecks();
    _refreshAvailability();
    _refreshPreview();
  }

  Future<void> _loadDecks() async {
    final decks = await DeckRepository().getAll();
    if (!mounted) return;
    setState(() {
      _decks = decks;
      _loadingDecks = false;
    });
  }

  void _setConfig(PracticeConfig config) {
    setState(() => _config = config);
    _refreshAvailability();
    _refreshPreview();
  }

  void _setInteraction(ExerciseType interaction) {
    setState(() => _interaction = interaction);
    _refreshAvailability();
    _refreshPreview();
  }

  Future<void> _refreshAvailability() async {
    final requestId = ++_availabilityRequestId;
    setState(() => _loadingAvailability = true);
    final availability = await const PracticeAvailabilityService()
        .availabilityFor(mode: widget.mode, exercise: _interaction);
    if (!mounted || requestId != _availabilityRequestId) return;

    final selectedDeckId = _config.deckId;
    setState(() {
      _availability = availability;
      _loadingAvailability = false;
      if (selectedDeckId != null &&
          availability.countForDeck(selectedDeckId) == 0) {
        _config = _config.copyWith(clearDeck: true);
      }
    });
  }

  Future<void> _refreshPreview() async {
    if (widget.mode != PracticeMode.mixed) return;
    final requestId = ++_previewRequestId;
    setState(() => _loadingPreview = true);
    final plan = await const MixedPracticePlanner().buildPlan(_config);
    if (!mounted || requestId != _previewRequestId) return;
    setState(() {
      _mixedPreview = plan;
      _loadingPreview = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        widget.mode.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.mode.title(s),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          s.configureSession,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  // ── Interaction selector (only when >1 offered) ─
                  if (widget.mode.hasChoice) ...[
                    _SectionLabel(s.chooseExercise),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final ex in widget.mode.interactions) ...[
                          Expanded(
                            child: _InteractionChip(
                              icon: PracticeMode.exerciseIcon(ex),
                              label: PracticeMode.exerciseLabel(s, ex),
                              selected: _interaction == ex,
                              onTap: () => _setInteraction(ex),
                            ),
                          ),
                          if (ex != widget.mode.interactions.last)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  _SectionLabel(s.chooseExercise),
                  const SizedBox(height: 10),
                  _PracticeSummary(
                    mode: widget.mode,
                    interaction: _interaction,
                    config: _config,
                    mixedPreview: _mixedPreview,
                    loadingPreview: _loadingPreview,
                    availability: _availability,
                    loadingAvailability: _loadingAvailability,
                  ),
                  const SizedBox(height: 24),

                  // ── Deck selector ──────────────────────────────
                  _SectionLabel(s.papers),
                  const SizedBox(height: 10),
                  _loadingDecks
                      ? const Center(child: CircularProgressIndicator())
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _DeckChip(
                              label: s.allDecks,
                              count: _availability?.allCount,
                              selected: _config.deckId == null,
                              enabled: (_availability?.allCount ?? 0) > 0,
                              onTap: () =>
                                  _setConfig(_config.copyWith(clearDeck: true)),
                            ),
                            ..._decks.map(
                              (d) => _DeckChip(
                                label: d.name,
                                count: d.id == null
                                    ? null
                                    : _availability?.countForDeck(d.id),
                                selected: _config.deckId == d.id,
                                color: Color(d.color),
                                enabled: d.id != null &&
                                    (_availability?.countForDeck(d.id) ?? 0) >
                                        0,
                                onTap: () => _setConfig(
                                  _config.copyWith(
                                    deckId: d.id,
                                    deckName: d.name,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 24),

                  // ── Session size ───────────────────────────────
                  _SectionLabel(s.sessionSize),
                  const SizedBox(height: 10),
                  Row(
                    children: _sizes
                        .map(
                          (n) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _SizeChip(
                              value: n,
                              selected: _config.sessionSize == n,
                              onTap: () => _setConfig(
                                _config.copyWith(sessionSize: n),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  // ── Preset cards ───────────────────────────────
                  _SectionLabel(s.chooseMode),
                  const SizedBox(height: 12),
                  _PresetCard(
                    icon: '🆕',
                    color: AppColors.warning,
                    title: s.presetFocusNew,
                    desc: s.presetFocusNewDesc,
                    selected: _config.preset == PracticePreset.focusNew,
                    onTap: () => _setConfig(
                      _config.copyWith(preset: PracticePreset.focusNew),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PresetCard(
                    icon: '⚖️',
                    color: AppColors.primary,
                    title: s.presetBalanced,
                    desc: s.presetBalancedDesc,
                    selected: _config.preset == PracticePreset.balanced,
                    onTap: () => _setConfig(
                      _config.copyWith(preset: PracticePreset.balanced),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PresetCard(
                    icon: '🔁',
                    color: AppColors.success,
                    title: s.presetRevision,
                    desc: s.presetRevisionDesc,
                    selected: _config.preset == PracticePreset.revision,
                    onTap: () => _setConfig(
                      _config.copyWith(preset: PracticePreset.revision),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PresetCard(
                    icon: '🧠',
                    color: const Color(0xFF8B5CF6),
                    title: s.presetMastered,
                    desc: s.presetMasteredDesc,
                    selected: _config.preset == PracticePreset.deepReview,
                    onTap: () => _setConfig(
                      _config.copyWith(preset: PracticePreset.deepReview),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
            // ── Start button ──────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 0, 20, MediaQuery.of(context).padding.bottom + 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_loadingAvailability &&
                      (_availability?.countForDeck(_config.deckId) ?? 0) ==
                          0) ...[
                    Text(
                      s.noCardsSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _loadingAvailability ||
                              (_availability?.countForDeck(_config.deckId) ??
                                      0) ==
                                  0
                          ? null
                          : () {
                              Navigator.pop(context);
                              widget.onStart(_interaction, _config);
                            },
                      child: Text(
                        s.startSession,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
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

// ── Helper widgets ────────────────────────────────────────────────

class _PracticeSummary extends StatelessWidget {
  final PracticeMode mode;
  final ExerciseType interaction;
  final PracticeConfig config;
  final MixedPracticePlan? mixedPreview;
  final bool loadingPreview;
  final PracticeAvailability? availability;
  final bool loadingAvailability;

  const _PracticeSummary({
    required this.mode,
    required this.interaction,
    required this.config,
    required this.mixedPreview,
    required this.loadingPreview,
    required this.availability,
    required this.loadingAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final scope = config.deckName ?? s.allDecks;
    final selectedCount = availability?.countForDeck(config.deckId) ?? 0;

    if (mode == PracticeMode.mixed) {
      final counts = mixedPreview?.counts ?? const {};
      final visibleCounts = mixedExerciseOrder
          .where((type) => (counts[type] ?? 0) > 0)
          .map((type) => _SummaryBadge(
                icon: PracticeMode.exerciseIcon(type),
                label: '${PracticeMode.exerciseLabel(s, type)} ${counts[type]}',
              ))
          .toList();

      return _SummaryBox(
        children: [
          _SummaryBadge(icon: '📚', label: scope),
          if (loadingAvailability)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            _SummaryBadge(icon: '#', label: '$selectedCount ${s.cards}'),
          if (loadingPreview)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (visibleCounts.isEmpty)
            _SummaryBadge(icon: '!', label: s.noCardsYet)
          else
            ...visibleCounts,
        ],
      );
    }

    return _SummaryBox(
      children: [
        _SummaryBadge(icon: '📚', label: scope),
        if (loadingAvailability)
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          _SummaryBadge(icon: '#', label: '$selectedCount ${s.cards}'),
        _SummaryBadge(
          icon: PracticeMode.exerciseIcon(interaction),
          label: PracticeMode.exerciseLabel(s, interaction),
        ),
      ],
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final List<Widget> children;

  const _SummaryBox({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: children,
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String icon;
  final String label;

  const _SummaryBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      );
}

class _InteractionChip extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _InteractionChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color:
                  selected ? AppColors.primary : Theme.of(context).dividerColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.primary : null,
                ),
              ),
            ],
          ),
        ),
      );
}

class _DeckChip extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _DeckChip({
    required this.label,
    this.count,
    required this.selected,
    this.color = AppColors.primary,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = enabled ? color : Theme.of(context).disabledColor;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? chipColor : chipColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? chipColor : chipColor.withOpacity(0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : chipColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withOpacity(0.18)
                      : chipColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: selected ? Colors.white : chipColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  final int value;
  final bool selected;
  final VoidCallback onTap;

  const _SizeChip({
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 56,
          height: 42,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : AppColors.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.25),
            ),
          ),
          child: Center(
            child: Text(
              '$value',
              style: TextStyle(
                color: selected ? Colors.white : AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
        ),
      );
}

class _PresetCard extends StatelessWidget {
  final String icon, title, desc;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PresetCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : Theme.of(context).dividerColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selected ? color : null,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: color, size: 20),
            ],
          ),
        ),
      );
}
