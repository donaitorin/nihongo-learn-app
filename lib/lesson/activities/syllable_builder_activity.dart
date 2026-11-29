import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../data/syllable_rules.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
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
    this.onPlayKana,
  });

  factory SyllableBuilderActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) => SyllableBuilderActivity(
    consonants: data.strings('consonants'),
    vowels: data.strings('vowels'),
    required: data.integer('required'),
    onComplete: scope.onComplete,
    onPlayKana: scope.onPlayKana,
  );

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

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text('1 · ELEGÍ UNA CONSONANTE', style: AppText.eyebrow()),
          Row(
            spacing: 4,
            children: [
              for (final c in widget.consonants)
                Expanded(
                  child: _KeyButton(
                    label: c,
                    color: c == _consonant ? AppColors.n3 : AppColors.white,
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
                  '¡Ojo! No se dice «${_current!.naive}», '
                  'se dice «${_current!.kana.romaji}».',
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
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  /// Null for plain buttons; set for toggle-like ones.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: AppDecorations.card(color: color, radius: AppRadii.tile),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: Text(
                label,
                style: AppText.body(18, weight: FontWeight.w800),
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
                    child: SizedBox(
                      width: 72,
                      child: KanaTile(
                        char: reading.kana.char,
                        color: AppColors.hiragana,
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
