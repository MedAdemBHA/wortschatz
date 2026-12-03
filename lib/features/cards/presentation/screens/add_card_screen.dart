import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/card.dart';
import '../../../../shared/models/card_details.dart';
import '../providers/cards_provider.dart';

class AddCardScreen extends ConsumerStatefulWidget {
  final int deckId;
  final CardType? initialType;
  final int? editCardId;
  const AddCardScreen({
    super.key,
    required this.deckId,
    this.initialType,
    this.editCardId,
  });

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

const _tenses = [
  'praesens',
  'praeteritum',
  'perfekt',
  'plusquamperfekt',
  'futur1',
  'imperativ',
];
const _tenseLabels = [
  'Präsens',
  'Präteritum',
  'Perfekt',
  'Plusquamperfekt',
  'Futur',
  'Imperativ',
];
const _persons = ['ich', 'du', 'er/sie/es', 'wir', 'ihr', 'sie/Sie'];

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  bool _validate = false;
  late CardType _selectedType;
  final _front = TextEditingController();
  final _back = TextEditingController();
  final _example = TextEditingController();
  final _notes = TextEditingController();
  final _tagInput = TextEditingController();
  final List<String> _tags = [];

  final _infinitiv = TextEditingController();
  final _stamm1 = TextEditingController();
  final _stamm2 = TextEditingController();
  final _stamm3 = TextEditingController();
  String _verbType = 'regular';
  String _auxiliary = 'haben';
  bool _conjExpanded = true;
  String _selectedTense = 'praesens';
  String _verbCaseType = 'akkusativ';
  bool _loadingEdit = false;
  // tense → person → controller
  late final Map<String, Map<String, TextEditingController>> _conjControllers;

  String _article = 'der';
  final _plural = TextEditingController();
  final _genitiv = TextEditingController();

  String _caseType = 'akkusativ';

  @override
  void initState() {
    _selectedType = widget.initialType ?? CardType.sentence;
    _conjControllers = {
      for (final t in _tenses)
        t: {for (final p in _persons) p: TextEditingController()},
    };
    super.initState();
    _front.addListener(() => setState(() {}));
    _back.addListener(() => setState(() {}));
    _plural.addListener(() => setState(() {}));
    _infinitiv.addListener(() => setState(() {}));
    if (widget.editCardId != null) _loadForEdit();
  }

  Future<void> _loadForEdit() async {
    setState(() => _loadingEdit = true);
    final repo = ref.read(cardRepositoryProvider);
    final card = await repo.getById(widget.editCardId!);
    if (card == null || !mounted) {
      setState(() => _loadingEdit = false);
      return;
    }
    setState(() {
      _selectedType = card.type;
      _back.text = card.back;
      _example.text = card.example ?? '';
      _notes.text = card.notes ?? '';
    });
    if (card.type == CardType.verb) {
      final vd = await repo.getVerbDetails(widget.editCardId!);
      final conjs = await repo.getConjugations(widget.editCardId!);
      if (!mounted) return;
      setState(() {
        _infinitiv.text = card.front;
        if (vd != null) {
          _verbType = vd.verbType ?? 'regular';
          _auxiliary = vd.auxiliary ?? 'haben';
          _verbCaseType = vd.caseRequired ?? 'akkusativ';
          if (vd.stammformen != null) {
            final parts = vd.stammformen!.split('|');
            _stamm1.text = parts.isNotEmpty ? parts[0] : '';
            _stamm2.text = parts.length > 1 ? parts[1] : '';
            _stamm3.text = parts.length > 2 ? parts[2] : '';
          }
        }
        for (final c in conjs) {
          final person = c.person == 'er'
              ? 'er/sie/es'
              : (c.person == 'sie' ? 'sie/Sie' : c.person);
          _conjControllers[c.tense]?[person]?.text = c.form;
        }
      });
    } else if (card.type == CardType.noun) {
      final nd = await repo.getNounDetails(widget.editCardId!);
      if (!mounted) return;
      setState(() {
        _front.text = card.front;
        if (nd != null) {
          _article = nd.article;
          _plural.text = nd.plural ?? '';
          _genitiv.text = nd.genitiv ?? '';
        }
      });
    } else if (card.type == CardType.preposition) {
      final pd = await repo.getPrepositionDetails(widget.editCardId!);
      if (!mounted) return;
      setState(() {
        _front.text = card.front;
        if (pd != null) _caseType = pd.caseType;
      });
    } else {
      if (!mounted) return;
      setState(() => _front.text = card.front);
    }
    setState(() => _loadingEdit = false);
  }

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    _example.dispose();
    _notes.dispose();
    _tagInput.dispose();
    _infinitiv.dispose();
    _stamm1.dispose();
    _stamm2.dispose();
    _stamm3.dispose();
    _plural.dispose();
    _genitiv.dispose();
    for (final tMap in _conjControllers.values) {
      for (final c in tMap.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  String _requiredFieldMessage(AppStrings s, String label) =>
      '$label: ${s.fieldRequired}';

  Future<void> _save() async {
    final s = context.strings;
    final front = _selectedType == CardType.verb
        ? _infinitiv.text.trim()
        : _front.text.trim();
    final back = _back.text.trim();

    if (front.isEmpty || back.isEmpty) {
      setState(() {
        _validate = true;
      });
      String msg;
      if (front.isEmpty && back.isEmpty) {
        final frontLabel =
            _selectedType == CardType.verb ? s.infinitiv : s.inGerman;
        msg = '$frontLabel & ${s.inNative}: ${s.emptyField}';
      } else if (front.isEmpty) {
        final frontLabel =
            _selectedType == CardType.verb ? s.infinitiv : s.inGerman;
        msg = '$frontLabel: ${s.emptyField}';
      } else {
        msg = '${s.inNative}: ${s.emptyField}';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    final isEdit = widget.editCardId != null;

    final card = StudyCard(
      id: isEdit ? widget.editCardId : null,
      deckId: widget.deckId,
      type: _selectedType,
      front: front,
      back: back,
      example: _example.text.trim().isEmpty ? null : _example.text.trim(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    VerbDetails? verbDetails;
    NounDetails? nounDetails;
    PrepositionDetails? prepDetails;
    List<VerbConjugation>? conjugations;

    if (_selectedType == CardType.verb) {
      final stammformen = [
        _stamm1.text.trim(),
        _stamm2.text.trim(),
        _stamm3.text.trim(),
      ].where((st) => st.isNotEmpty).join('|');
      verbDetails = VerbDetails(
        cardId: 0,
        infinitiv: _infinitiv.text.trim(),
        verbType: _verbType,
        auxiliary: _auxiliary,
        stammformen: stammformen.isEmpty ? null : stammformen,
        caseRequired: _verbCaseType,
      );
      conjugations = [
        for (final t in _tenses)
          for (final p in _persons)
            if (_conjControllers[t]![p]!.text.trim().isNotEmpty)
              VerbConjugation(
                cardId: 0,
                tense: t,
                person: p,
                form: _conjControllers[t]![p]!.text.trim(),
              ),
      ];
      if (conjugations.isEmpty) conjugations = null;
    } else if (_selectedType == CardType.noun) {
      nounDetails = NounDetails(
        cardId: 0,
        article: _article,
        plural: _plural.text.trim().isEmpty ? null : _plural.text.trim(),
        genitiv: _genitiv.text.trim().isEmpty ? null : _genitiv.text.trim(),
      );
    } else if (_selectedType == CardType.preposition) {
      prepDetails = PrepositionDetails(cardId: 0, caseType: _caseType);
    }

    final repo = ref.read(cardRepositoryProvider);
    if (isEdit) {
      await repo.updateCardFull(
        card,
        verbDetails: verbDetails,
        conjugations: conjugations,
        nounDetails: nounDetails,
        prepositionDetails: prepDetails,
      );
    } else {
      await repo.insertCard(
        card,
        verbDetails: verbDetails,
        conjugations: conjugations,
        nounDetails: nounDetails,
        prepositionDetails: prepDetails,
      );
    }

    ref.invalidate(cardsByDeckProvider(widget.deckId));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isEdit ? s.cardUpdated : s.cardAdded)));
      Navigator.pop(context);
    }
  }

  void _addTag(String tag) {
    final t = tag.trim();
    if (t.isNotEmpty && !_tags.contains(t)) {
      setState(() => _tags.add(t));
      _tagInput.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final isEdit = widget.editCardId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? s.editCard : s.addCard),
        actions: [
          if (_loadingEdit)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                  child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else
            IconButton(icon: const Icon(Icons.check), onPressed: _save),
        ],
      ),
      body: _loadingEdit
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Type selector chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _TypeChip(
                        label: '💬 ${s.phrase}',
                        selected: _selectedType == CardType.sentence,
                        onTap: () => setState(() {
                          _selectedType = CardType.sentence;
                          _validate = false;
                        }),
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: '⚡ ${s.verb}',
                        selected: _selectedType == CardType.verb,
                        onTap: () => setState(() {
                          _selectedType = CardType.verb;
                          _validate = false;
                        }),
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: '📝 ${s.noun}',
                        selected: _selectedType == CardType.noun,
                        onTap: () => setState(() {
                          _selectedType = CardType.noun;
                          _validate = false;
                        }),
                      ),
                      const SizedBox(width: 8),
                      _TypeChip(
                        label: '🔗 ${s.preposition}',
                        selected: _selectedType == CardType.preposition,
                        onTap: () => setState(() {
                          _selectedType = CardType.preposition;
                          _validate = false;
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Type-specific form fields
                ..._buildFormForType(s),
                const SizedBox(height: 16),

                TextField(
                  controller: _back,
                  decoration: InputDecoration(
                    labelText: s.inNative,
                    hintText: s.typeNativeHint,
                    errorText: _validate && _back.text.trim().isEmpty
                        ? _requiredFieldMessage(s, s.inNative)
                        : null,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _example,
                  decoration: InputDecoration(labelText: s.exampleOptional),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _notes,
                  decoration: InputDecoration(
                    labelText: s.notes,
                    hintText: s.notesHint,
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Tags input
                _TagsInput(
                  tags: _tags,
                  controller: _tagInput,
                  label: s.tags,
                  onAdd: _addTag,
                  onRemove: (t) => setState(() => _tags.remove(t)),
                ),

                // Live preview for noun
                if (_selectedType == CardType.noun) ...[
                  const SizedBox(height: 20),
                  _NounPreviewCard(
                    article: _article,
                    word: _front.text.trim(),
                    plural: _plural.text.trim(),
                    translation: _back.text.trim(),
                  ),
                ],

                // Live preview for verb
                if (_selectedType == CardType.verb &&
                    _infinitiv.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _VerbPreviewCard(
                    infinitiv: _infinitiv.text.trim(),
                    translation: _back.text.trim(),
                    stamm1: _stamm1.text.trim(),
                    stamm2: _stamm2.text.trim(),
                    stamm3: _stamm3.text.trim(),
                  ),
                ],

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(
                      s.save,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  List<Widget> _buildFormForType(AppStrings s) {
    switch (_selectedType) {
      case CardType.sentence:
        return [
          TextField(
            controller: _front,
            decoration: InputDecoration(
              labelText: s.inGerman,
              hintText: s.typePhraseHint,
              errorText: _validate && _front.text.trim().isEmpty
                  ? _requiredFieldMessage(s, s.inGerman)
                  : null,
            ),
            textDirection: TextDirection.ltr,
            maxLines: 3,
          ),
        ];
      case CardType.verb:
        return [
          // Infinitiv
          TextField(
            controller: _infinitiv,
            decoration: InputDecoration(
              labelText: s.infinitiv,
              hintText: s.verbInfinitivHint,
              errorText: _validate && _infinitiv.text.trim().isEmpty
                  ? _requiredFieldMessage(s, s.infinitiv)
                  : null,
            ),
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          // Verb type chips
          Text(s.verbType, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ('regular', s.verbRegular),
                ('irregular', s.verbIrregular),
                ('separable', s.verbSeparable),
                ('reflexive', s.verbReflexive),
              ].map((p) {
                final selected = _verbType == p.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(p.$2),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.primary.withOpacity(0.08),
                    checkmarkColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(0.24),
                    ),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _verbType = p.$1),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          // Hilfsverb
          Text(s.auxiliary,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: ['haben', 'sein'].map((aux) {
              final selected = _auxiliary == aux;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _auxiliary = aux),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: selected
                            ? null
                            : Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Center(
                        child: Text(
                          aux,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Stammformen
          Text(s.stammformen,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _stamm1,
                  decoration: const InputDecoration(
                    labelText: 'Infinitiv',
                    isDense: true,
                  ),
                  textDirection: TextDirection.ltr,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _stamm2,
                  decoration: const InputDecoration(
                    labelText: 'Präteritum',
                    isDense: true,
                  ),
                  textDirection: TextDirection.ltr,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _stamm3,
                  decoration: const InputDecoration(
                    labelText: 'Partizip',
                    isDense: true,
                  ),
                  textDirection: TextDirection.ltr,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // ── Case dropdown ──────────────────────────────────────
          Text(s.takesCase,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _verbCaseType,
            decoration: InputDecoration(
              isDense: true,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            items: const [
              DropdownMenuItem(value: 'akkusativ', child: Text('Akkusativ')),
              DropdownMenuItem(value: 'dativ', child: Text('Dativ')),
              DropdownMenuItem(value: 'genitiv', child: Text('Genitiv')),
              DropdownMenuItem(value: 'none', child: Text('—')),
            ],
            onChanged: (v) => setState(() => _verbCaseType = v ?? 'akkusativ'),
          ),
          const SizedBox(height: 20),
          // ── Conjugation table ──────────────────────────────────
          _ConjugationSection(
            expanded: _conjExpanded,
            selectedTense: _selectedTense,
            controllers: _conjControllers,
            onToggle: () => setState(() => _conjExpanded = !_conjExpanded),
            onTenseChanged: (t) => setState(() => _selectedTense = t),
          ),
        ];
      case CardType.noun:
        return [
          Text(s.article, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final entry in [
                ('der', AppColors.articleDer),
                ('die', AppColors.articleDie),
                ('das', AppColors.articleDas),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => setState(() => _article = entry.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        height: 64,
                        decoration: BoxDecoration(
                          color: _article == entry.$1
                              ? entry.$2
                              : entry.$2.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: _article == entry.$1
                              ? null
                              : Border.all(color: entry.$2.withOpacity(0.3)),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                entry.$1,
                                style: TextStyle(
                                  color: _article == entry.$1
                                      ? Colors.white
                                      : entry.$2,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (_article == entry.$1) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.check,
                                    color: Colors.white, size: 16),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _front,
            decoration: InputDecoration(
              labelText: s.nounWord,
              hintText: s.nounWordHint,
              errorText: _validate && _front.text.trim().isEmpty
                  ? _requiredFieldMessage(s, s.nounWord)
                  : null,
            ),
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _plural,
                  decoration: const InputDecoration(
                    labelText: 'Plural',
                    isDense: true,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _genitiv,
                  decoration: const InputDecoration(
                    labelText: 'Genitiv',
                    isDense: true,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ],
          ),
        ];
      case CardType.preposition:
        return [
          TextField(
            controller: _front,
            decoration: InputDecoration(
              labelText: s.prepositionLabel,
              hintText: s.prepositionHint,
              errorText: _validate && _front.text.trim().isEmpty
                  ? _requiredFieldMessage(s, s.prepositionLabel)
                  : null,
            ),
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 16),
          Text(s.caseLabel,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ('akkusativ', 'Akkusativ'),
              ('dativ', 'Dativ'),
              ('genitiv', 'Genitiv'),
              ('wechsel', 'Wechsel'),
            ].map((p) {
              final selected = _caseType == p.$1;
              return ChoiceChip(
                label: Text(p.$2),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.primary.withOpacity(0.08),
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: selected
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.24),
                ),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _caseType = p.$1),
              );
            }).toList(),
          ),
        ];
    }
  }
}

// ── Preview Widgets ───────────────────────────────────────────────

class _NounPreviewCard extends StatelessWidget {
  final String article, word, plural, translation;

  const _NounPreviewCard({
    required this.article,
    required this.word,
    required this.plural,
    required this.translation,
  });

  @override
  Widget build(BuildContext context) {
    Color articleColor;
    switch (article) {
      case 'die':
        articleColor = AppColors.articleDie;
        break;
      case 'das':
        articleColor = AppColors.articleDas;
        break;
      default:
        articleColor = AppColors.articleDer;
    }

    final displayWord = word.isNotEmpty ? word : '...';
    final displayPlural = plural.isNotEmpty ? plural : '—';
    final displayTranslation = translation.isNotEmpty ? translation : '...';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: articleColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: articleColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview',
            style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: articleColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  article,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                displayWord,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: articleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$article $displayWord — $displayPlural / $displayTranslation',
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13),
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }
}

class _VerbPreviewCard extends StatelessWidget {
  final String infinitiv, translation, stamm1, stamm2, stamm3;

  const _VerbPreviewCard({
    required this.infinitiv,
    required this.translation,
    required this.stamm1,
    required this.stamm2,
    required this.stamm3,
  });

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF8B5CF6);
    final parts = [stamm1, stamm2, stamm3].where((s) => s.isNotEmpty).toList();
    final stammDisplay = parts.isEmpty ? infinitiv : parts.join(' – ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview',
            style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                infinitiv,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
              if (translation.isNotEmpty) ...[
                const SizedBox(width: 10),
                Text('— $translation',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 14)),
              ],
            ],
          ),
          if (parts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              stammDisplay,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13),
              textDirection: TextDirection.ltr,
            ),
          ],
        ],
      ),
    );
  }
}

// ── Tags Input ────────────────────────────────────────────────────

class _TagsInput extends StatelessWidget {
  final List<String> tags;
  final TextEditingController controller;
  final String label;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  const _TagsInput({
    required this.tags,
    required this.controller,
    required this.label,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        if (tags.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: tags
                .map(
                  (t) => Chip(
                    label: Text(t, style: const TextStyle(fontSize: 12)),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    onDeleted: () => onRemove(t),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                )
                .toList(),
          ),
        if (tags.isNotEmpty) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'A1, Verb, ...',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                textDirection: TextDirection.ltr,
                onSubmitted: onAdd,
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => onAdd(controller.text),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Conjugation Section ───────────────────────────────────────────

class _ConjugationSection extends StatelessWidget {
  final bool expanded;
  final String selectedTense;
  final Map<String, Map<String, TextEditingController>> controllers;
  final VoidCallback onToggle;
  final ValueChanged<String> onTenseChanged;

  const _ConjugationSection({
    required this.expanded,
    required this.selectedTense,
    required this.controllers,
    required this.onToggle,
    required this.onTenseChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Text('⚙️', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    s.conjugations,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const Spacer(),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            // Tense tab bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: List.generate(_tenses.length, (i) {
                  final t = _tenses[i];
                  final label = _tenseLabels[i];
                  final selected = t == selectedTense;
                  return GestureDetector(
                    onTap: () => onTenseChanged(t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color:
                            selected ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            // Person rows
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: _persons.map((person) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          child: Text(
                            person,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: controllers[selectedTense]![person]!,
                            decoration: InputDecoration(
                              hintText: person == 'ich'
                                  ? 'gehe'
                                  : person == 'du'
                                      ? 'gehst'
                                      : '...',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Type Chip ─────────────────────────────────────────────────────

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                selected ? AppColors.primary : Theme.of(context).dividerColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
