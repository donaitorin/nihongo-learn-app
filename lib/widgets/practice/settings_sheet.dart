import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../practice/practice_pool.dart';
import '../../practice/practice_settings.dart';
import '../../practice/practice_settings_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../lesson/motion.dart';
import '../lesson/segmented_control.dart';
import '../mark_toggle_card.dart';
import 'circle_icon_button.dart';

/// Opens the practice settings. The sheet edits a draft of [store]'s settings:
/// "Aplicar" calls [onApply] with it, closing the sheet any other way throws
/// the changes away.
Future<void> showPracticeSettingsSheet(
  BuildContext context, {
  required Syllabary syllabary,
  required PracticeMode mode,
  required PracticeSettingsStore store,
  required ValueChanged<PracticeSettingsDraft> onApply,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    elevation: 0,
    barrierColor: AppColors.ink.withValues(alpha: 0.5),
    barrierLabel: 'Cerrar ajustes sin aplicar',
    sheetAnimationStyle: reducedMotionOf(context)
        ? AnimationStyle.noAnimation
        : null,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: AppColors.ink, width: AppDecorations.borderWidth),
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadii.practiceCard),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (sheetContext) => _SettingsSheet(
      syllabary: syllabary,
      mode: mode,
      draft: store.draft(),
      onApply: (draft) {
        onApply(draft);
        Navigator.of(sheetContext).pop();
      },
    ),
  );
}

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({
    required this.syllabary,
    required this.mode,
    required this.draft,
    required this.onApply,
  });

  final Syllabary syllabary;
  final PracticeMode mode;
  final PracticeSettingsDraft draft;
  final ValueChanged<PracticeSettingsDraft> onApply;

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  PracticeSettingsDraft get _draft => widget.draft;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Ajustes de práctica',
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18, 18, 18, bottom < 26 ? 26 : bottom),
        child: ListenableBuilder(
          listenable: _draft,
          builder: (context, _) => _content(context, _draft.settings),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, PracticeSettings s) {
    final reading = widget.mode == PracticeMode.reading;
    final poolCount = practicePoolFor(widget.syllabary, s).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Ajustes de práctica',
                  style: AppText.display(22, height: 1.1),
                ),
              ),
            ),
            CircleIconButton(
              icon: Icons.close_rounded,
              iconSize: 18,
              semanticsLabel: 'Cerrar',
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        _Section(
          title: 'ORDEN DE LOS KANA',
          child: SegmentedControl<PracticeOrder>(
            semanticsLabel: 'Orden de los kana',
            selected: s.order,
            onSelect: (v) => _draft.edit((c) => c.copyWith(order: v)),
            segments: const [
              Segment(
                value: PracticeOrder.seq,
                label: 'En orden',
                color: AppColors.n5,
              ),
              Segment(
                value: PracticeOrder.random,
                label: 'Aleatorio',
                color: AppColors.n5,
              ),
            ],
          ),
        ),
        _Section(
          title: 'OPCIONES DE RESPUESTA',
          child: reading
              ? SegmentedControl<ReadingOptions>(
                  semanticsLabel: 'Opciones de respuesta',
                  selected: s.readingOptions,
                  onSelect: (v) =>
                      _draft.edit((c) => c.copyWith(readingOptions: v)),
                  segments: const [
                    Segment(
                      value: ReadingOptions.romaji,
                      label: 'Romaji',
                      color: AppColors.n5,
                    ),
                    Segment(
                      value: ReadingOptions.audio,
                      label: 'Audio',
                      color: AppColors.n5,
                    ),
                  ],
                )
              : SegmentedControl<ListeningOptions>(
                  semanticsLabel: 'Opciones de respuesta',
                  selected: s.listeningOptions,
                  onSelect: (v) =>
                      _draft.edit((c) => c.copyWith(listeningOptions: v)),
                  segments: const [
                    Segment(
                      value: ListeningOptions.kana,
                      label: 'Kana',
                      color: AppColors.n5,
                    ),
                    Segment(
                      value: ListeningOptions.romaji,
                      label: 'Romaji',
                      color: AppColors.n5,
                    ),
                  ],
                ),
        ),
        _Section(
          title: 'INCLUIR ADEMÁS DE LOS BÁSICOS',
          footer: '$poolCount kana en juego',
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(
                  child: MarkToggleButton(
                    mark: KanaMark.tenten,
                    on: s.includeTenten,
                    onLabel: 'incluido',
                    offLabel: 'no incluido',
                    onTap: () => _draft.edit(
                      (c) => c.copyWith(includeTenten: !c.includeTenten),
                    ),
                  ),
                ),
                Expanded(
                  child: MarkToggleButton(
                    mark: KanaMark.maru,
                    on: s.includeMaru,
                    onLabel: 'incluido',
                    offLabel: 'no incluido',
                    onTap: () => _draft.edit(
                      (c) => c.copyWith(includeMaru: !c.includeMaru),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _Section(
          title: 'PREGUNTAS POR RONDA',
          child: SegmentedControl<QuestionCount>(
            semanticsLabel: 'Preguntas por ronda',
            selected: s.questionCount,
            onSelect: (v) => _draft.edit((c) => c.copyWith(questionCount: v)),
            segments: const [
              Segment(
                value: QuestionCount.ten,
                label: '10',
                color: AppColors.n5,
              ),
              Segment(
                value: QuestionCount.twenty,
                label: '20',
                color: AppColors.n5,
              ),
              Segment(
                value: QuestionCount.all,
                label: 'Todas',
                color: AppColors.n5,
              ),
            ],
          ),
        ),
        Text(
          'Al aplicar, la ronda empieza de nuevo.',
          style: AppText.body(12, color: AppColors.muted),
        ),
        Semantics(
          button: true,
          label: 'Aplicar',
          excludeSemantics: true,
          onTap: () => widget.onApply(_draft),
          child: Material(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(AppRadii.bigButton),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.onApply(_draft),
              child: Container(
                height: 54,
                alignment: Alignment.center,
                child: Text(
                  'Aplicar',
                  style: AppText.body(
                    16,
                    weight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.footer});

  final String title;
  final Widget child;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(title, style: AppText.eyebrow()),
        child,
        if (footer != null)
          Text(footer!, style: AppText.body(12, color: AppColors.muted)),
      ],
    );
  }
}
