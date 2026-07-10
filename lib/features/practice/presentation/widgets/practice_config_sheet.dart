import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/decks/data/deck_repository.dart';
import '../../../../shared/models/deck.dart';
import '../../models/exercise_type.dart';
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

  static const _sizes = [10, 20, 30, 50];

  @override
  void initState() {
    super.initState();
    _config = PracticeConfig(cardTypeFilter: widget.mode.cardType);
    _interaction = widget.mode.interactions.first;
    _loadDecks();
  }

  Future<void> _loadDecks() async {
    final decks = await DeckRepository().getAll();
    if (!mounted) return;
    setState(() {
      _decks = decks;
      _loadingDecks = false;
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
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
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
                              onTap: () => setState(() => _interaction = ex),
                            ),
                          ),
                          if (ex != widget.mode.interactions.last)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // ── Direction (recognition vs production) ──────
                  // Only for exercises where the answer side can be swapped.
                  if (_interaction == ExerciseType.flashcards ||
                      _interaction == ExerciseType.typing) ...[
                    _SectionLabel(s.direction),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _DeckChip(
                          label: s.directionNormal,
                          selected: !_config.reverse,
                          onTap: () => setState(
                            () => _config = _config.copyWith(reverse: false),
                          ),
                        ),
                        _DeckChip(
                          label: s.directionReverse,
                          selected: _config.reverse,
                          onTap: () => setState(
                            () => _config = _config.copyWith(reverse: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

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
                              selected: _config.deckId == null,
                              onTap: () => setState(
                                () =>
                                    _config = _config.copyWith(clearDeck: true),
                              ),
                            ),
                            ..._decks.map(
                              (d) => _DeckChip(
                                label: d.name,
                                selected: _config.deckId == d.id,
                                color: Color(d.color),
                                onTap: () => setState(
                                  () => _config = _config.copyWith(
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
                              onTap: () => setState(
                                () =>
                                    _config = _config.copyWith(sessionSize: n),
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
                    onTap: () => setState(
                      () => _config =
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
                    onTap: () => setState(
                      () => _config =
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
                    onTap: () => setState(
                      () => _config =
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
                    onTap: () => setState(
                      () => _config =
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
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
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
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────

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
              color: selected ? AppColors.primary : Theme.of(context).dividerColor,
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
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _DeckChip({
    required this.label,
    required this.selected,
    this.color = AppColors.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? color : color.withOpacity(0.25),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      );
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
