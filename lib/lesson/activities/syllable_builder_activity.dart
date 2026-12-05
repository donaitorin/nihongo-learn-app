import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../data/syllable_rules.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../theme/kana_mark_style.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/bump.dart';
import '../../widgets/lesson/kana_tile.dart';
import '../../widgets/lesson/motion.dart';
import '../../widgets/lesson/pop_in.dart';
import 'activity_scope.dart';

/// Pick a consonant, then a vowel, to see the syllable they make. Warns about
/// irregular readings. Gate: [required] different syllables built.
class SyllableBuilderActivity extends StatefulWidget {
  const SyllableBuilderActivity({
    super.key,
    required this.consonants,
    required this.vowels,
    required this.required,
    required this.onComplete,
    this.irregularNotes = const {},
    this.consonantsLabel = defaultConsonantsLabel,
    this.onPlayKana,
  });

  factory SyllableBuilderActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) => SyllableBuilderActivity(
    consonants: data.strings('consonants'),
    vowels: data.strings('vowels'),
    required: data.integer('required'),
    irregularNotes: _notes(data['irregular']),
    consonantsLabel:
        data['consonantsLabel'] as String? ?? defaultConsonantsLabel,
    onComplete: scope.onComplete,
    onPlayKana: scope.onPlayKana,
  );

  /// Optional `{naive reading: message}` that replaces the default warning,
  /// e.g. `{"di": "¡Ojo! ぢ se lee «ji», igual que じ."}`.
  static Map<String, String> _notes(Object? raw) => {
    for (final e in ((raw as Map<String, Object?>?) ?? const {}).entries)
      e.key: e.value! as String,
  };

  static const defaultConsonantsLabel = '1 · ELEGÍ UNA CONSONANTE';

  /// Eyebrow over the consonant buttons.
  final String consonantsLabel;
  final Map<String, String> irregularNotes;
  final List<String> consonants;
  final List<String> vowels;
  final int required;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<SyllableBuilderActivity> createState() =>
      _SyllableBuilderActivityState();
}

class _SyllableBuilderActivityState extends State<SyllableBuilderActivity> {
  late String _consonant = widget.consonants.first;
  SyllableReading? _current;
  final _built = <SyllableReading>[];

  // Changes on every pick so the result tile replays its pop animation.
  int _pick = 0;

  void _pickConsonant(String consonant) => setState(() {
    _consonant = consonant;
    _current = null;
  });

  void _pickVowel(String vowel) {
    final reading = readSyllable(Syllabary.hiragana, _consonant, vowel);
    if (reading == null) return;
    widget.onPlayKana?.call(reading.kana);
    final isNew = !_built.any((b) => b.naive == reading.naive);
    setState(() {
      _current = reading;
      _pick++;
      if (isNew) _built.add(reading);
    });
    if (isNew && _built.length >= widget.required) widget.onComplete();
  }

  // Plain consonants keep Lesson 1's lavender; marked ones use their mark.
  Color _selectedColor(KanaMark mark) =>
      mark == KanaMark.none ? AppColors.n3 : mark.color;

  String _warning(SyllableReading reading) =>
      widget.irregularNotes[reading.naive] ??
      '¡Ojo! No se dice «${reading.naive}», '
          'se dice «${reading.kana.romaji}».';

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(widget.consonantsLabel, style: AppText.eyebrow()),
          Row(
            spacing: 4,
            children: [
              for (final c in widget.consonants)
                Expanded(
                  child: _KeyButton(
                    label: c,
                    mark: markOfConsonant(c),
                    color: c == _consonant
                        ? _selectedColor(markOfConsonant(c))
                        : AppColors.white,
                    selected: c == _consonant,
                    onTap: () => _pickConsonant(c),
                  ),
                ),
            ],
          ),
          Text('2 · SUMALE UNA VOCAL', style: AppText.eyebrow()),
          Row(
            spacing: 4,
            children: [
              for (final v in widget.vowels)
                Expanded(
                  child: _KeyButton(
                    label: v,
                    color: AppColors.n5,
                    onTap: () => _pickVowel(v),
                  ),
                ),
            ],
          ),
          _ResultPanel(
            reading: _current,
            pick: _pick,
            onTap: _current == null
                ? null
                : () => widget.onPlayKana?.call(_current!.kana),
          ),
          if (_current?.isIrregular ?? false)
            PopIn(
              key: ValueKey('warning-$_pick'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _warning(_current!),
                  style: AppText.body(
                    12,
                    weight: FontWeight.w800,
                    height: 1.35,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                'Armaste ${_built.length.clamp(0, widget.required)}'
                '/${widget.required}:',
                style: AppText.body(12, weight: FontWeight.w800),
              ),
              for (final b in _built)
                Bump(
                  key: ValueKey(b.naive),
                  duration: motionDuration(context, 400),
                  child: _BuiltChip(reading: b),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.selected,
    this.mark = KanaMark.none,
  });

  final String label;

  /// Shown under the label when the row carries one (゛ or ゜).
  final KanaMark mark;
  final Color color;
  final VoidCallback onTap;

  /// Null for plain buttons; set for toggle-like ones.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: mark == KanaMark.none ? label : '$label, ${mark.title}',
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        decoration: AppDecorations.card(color: color, radius: AppRadii.tile),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: AppText.body(18, weight: FontWeight.w800)),
                  if (mark != KanaMark.none)
                    Text(
                      mark.glyph,
                      style: AppText.kana(13).copyWith(height: 1),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.reading,
    required this.pick,
    required this.onTap,
  });

  final SyllableReading? reading;
  final int pick;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reading = this.reading;
    return Container(
      constraints: const BoxConstraints(minHeight: 92),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadii.box),
      ),
      child: Center(
        child: reading == null
            ? Text(
                'Acá aparece tu sílaba',
                style: AppText.body(13, color: AppColors.muted),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(
                    '${reading.consonant} + ${reading.vowel}',
                    style: AppText.body(18, weight: FontWeight.w800),
                  ),
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: AppColors.ink,
                    ),
                  ),
                  Bump(
                    key: ValueKey('result-$pick'),
                    duration: motionDuration(context, 400),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        SizedBox(
                          width: 72,
                          child: KanaTile(
                            char: reading.kana.char,
                            color: reading.kana.mark == KanaMark.none
                                ? AppColors.hiragana
                                : reading.kana.mark.color,
                            height: 76,
                            kanaSize: 38,
                            radius: 16,
                            semanticsLabel: reading.kana.semanticsLabel,
                            semanticsHint: 'Tocá para escuchar',
                            onTap: onTap,
                            footer: Text(
                              reading.kana.romaji,
                              style: AppText.body(13, weight: FontWeight.w800),
                            ),
                          ),
                        ),
                        if (reading.kana.base != null)
                          ExcludeSemantics(
                            child: Text(
                              '${reading.kana.base!.char} + '
                              '${reading.kana.mark.glyph}',
                              style: AppText.kana(14).copyWith(height: 1),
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

class _BuiltChip extends StatelessWidget {
  const _BuiltChip({required this.reading});

  final SyllableReading reading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: reading.kana.semanticsLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: AppDecorations.inkBorder,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: reading.kana.char, style: AppText.kana(14)),
              TextSpan(
                text: ' ${reading.kana.romaji}',
                style: AppText.body(12, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
