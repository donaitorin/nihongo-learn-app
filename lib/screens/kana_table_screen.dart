import 'dart:async';

import 'package:flutter/material.dart';

import '../data/kana.dart';
import '../models/syllabary.dart';
import '../services/app_services.dart';
import '../services/audio_service.dart';
import '../services/table_marks.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import '../theme/kana_mark_style.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/dashed_border.dart';
import '../widgets/kana_cell.dart';
import '../widgets/lesson/motion.dart';
import '../widgets/mark_toggle_card.dart';

/// How long the ring of a tapped cell stays when nothing else is tapped.
const _ringDuration = Duration(milliseconds: 700);

const double _cellHeight = 52;
const double _cellGap = 6;

class KanaTableScreen extends StatefulWidget {
  const KanaTableScreen({
    super.key,
    required this.syllabary,
    this.audioService,
    this.marks,
  });

  final Syllabary syllabary;

  /// Defaults to [AudioService.instance]; tests pass a fake.
  final AudioService? audioService;

  /// Defaults to the one in [AppServices], shared with the other table; a
  /// screen shown alone gets its own.
  final TableMarks? marks;

  @override
  State<KanaTableScreen> createState() => _KanaTableScreenState();
}

class _KanaTableScreenState extends State<KanaTableScreen> {
  TableMarks? _ownMarks;
  late final TableMarks _marks =
      widget.marks ??
      AppServices.tableMarksOf(context) ??
      (_ownMarks = TableMarks());

  /// "rowId-column" of the cell wearing the ring, or null.
  String? _ringed;
  Timer? _ringTimer;

  // Rows that are already on screen when the screen opens do not animate in:
  // only rows that appear because of a toggle do.
  bool _mounted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _mounted = true;
    });
  }

  @override
  void dispose() {
    _ringTimer?.cancel();
    _ownMarks?.dispose();
    super.dispose();
  }

  void _ring(String cellId) {
    _ringTimer?.cancel();
    setState(() => _ringed = cellId);
    _ringTimer = Timer(_ringDuration, () {
      if (mounted) setState(() => _ringed = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final syllabary = widget.syllabary;
    final audio = widget.audioService ?? AudioService.instance;
    // Every row is built; the marked ones collapse when their toggle is off.
    final allRows = kanaTableRows(syllabary, tenten: true, maru: true);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _marks,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _Header(
                  syllabary: syllabary,
                  count: kanaRowsCount(
                    kanaTableRows(
                      syllabary,
                      tenten: _marks.tenten,
                      maru: _marks.maru,
                    ),
                  ),
                ),
                MarkToggleCard(syllabary: syllabary, marks: _marks),
                _KanaRows(
                  rows: allRows,
                  syllabary: syllabary,
                  marks: _marks,
                  audioService: audio,
                  ringed: _ringed,
                  onCellTap: _ring,
                  animateEntry: () => _mounted,
                ),
                if (_marks.tenten) _TentenNote(syllabary: syllabary),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.syllabary, required this.count});

  final Syllabary syllabary;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const BackCircleButton(semanticsLabel: 'Volver a Kana'),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${syllabary.japaneseName} · $count caracteres',
                style: AppText.body(
                  12,
                  weight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
              Text(syllabary.title, style: AppText.display(26, height: 1.05)),
            ],
          ),
        ),
        ExcludeSemantics(
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: AppDecorations.card(
              color: syllabary.color,
              radius: AppRadii.box,
            ),
            child: Text(syllabary.glyph, style: AppText.display(22, height: 1)),
          ),
        ),
      ],
    );
  }
}

/// Said under the table when tenten rows are shown: ぢ and づ sound like じ
/// and ず. The kana come from the data, in the table's script.
class _TentenNote extends StatelessWidget {
  const _TentenNote({required this.syllabary});

  final Syllabary syllabary;

  @override
  Widget build(BuildContext context) {
    String char(String consonant, String vowel) =>
        kanaForSyllable(syllabary, consonant, vowel)!.char;
    TextSpan kana(String text) => TextSpan(text: text, style: AppText.kana(15));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: AppDecorations.card(
        color: AppColors.white,
        radius: AppRadii.box,
      ),
      child: Text.rich(
        TextSpan(
          style: AppText.body(12, weight: FontWeight.w700, height: 1.4),
          children: [
            kana(char('d', 'i')),
            const TextSpan(text: ' y '),
            kana(char('d', 'u')),
            const TextSpan(text: ' suenan igual que '),
            kana(char('z', 'i')),
            const TextSpan(text: ' y '),
            kana(char('z', 'u')),
            const TextSpan(text: '.'),
          ],
        ),
      ),
    );
  }
}

/// The table as a column of rows of 5 equal cells with 6px gaps. Marked rows
/// grow and fade in below their base row, and collapse again when hidden.
class _KanaRows extends StatelessWidget {
  const _KanaRows({
    required this.rows,
    required this.syllabary,
    required this.marks,
    required this.audioService,
    required this.ringed,
    required this.onCellTap,
    required this.animateEntry,
  });

  final List<KanaRow> rows;
  final Syllabary syllabary;
  final TableMarks marks;
  final AudioService audioService;
  final String? ringed;
  final ValueChanged<String> onCellTap;

  /// Read when a marked row is first built.
  final bool Function() animateEntry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed)
          if (row.mark == KanaMark.none)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : _cellGap),
              child: _rowOf(row),
            )
          else
            _MarkedRowSlot(
              key: ValueKey(row.id),
              visible: marks.isOn(row.mark),
              startVisible: marks.isOn(row.mark) && !animateEntry(),
              builder: (entry) => _rowOf(row, entry: entry),
            ),
      ],
    );
  }

  Widget _rowOf(KanaRow row, {Animation<double>? entry}) {
    return SizedBox(
      height: _cellHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _cellGap,
        children: [
          for (final (c, kana) in row.cells.indexed)
            Expanded(
              child: kana == null
                  ? const ExcludeSemantics(
                      child: DashedBorderBox(
                        color: AppColors.emptyCellBorder,
                        radius: AppRadii.box,
                      ),
                    )
                  : _EntryCell(
                      entry: entry,
                      index: c,
                      child: KanaCell(
                        kana: kana,
                        // The first column (a, ka, sa...) takes the syllabary
                        // color; marked rows use their mark's color.
                        color: row.mark != KanaMark.none
                            ? row.mark.color
                            : c == 0
                            ? syllabary.color
                            : AppColors.white,
                        audioService: audioService,
                        highlighted: ringed == '${row.id}-$c',
                        onTap: () => onCellTap('${row.id}-$c'),
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Wraps a marked row: keeps it out of the tree while hidden, grows and fades
/// it in or out on toggle and exposes an entry animation (cells appear one
/// after another) that only runs when the row shows up after the screen.
class _MarkedRowSlot extends StatefulWidget {
  const _MarkedRowSlot({
    super.key,
    required this.visible,
    required this.startVisible,
    required this.builder,
  });

  final bool visible;

  /// True when the row is already shown as the screen opens: no animation.
  final bool startVisible;
  final Widget Function(Animation<double> entry) builder;

  @override
  State<_MarkedRowSlot> createState() => _MarkedRowSlotState();
}

class _MarkedRowSlotState extends State<_MarkedRowSlot>
    with TickerProviderStateMixin {
  static const _sizeMs = 200;
  static const _cellMs = 380;
  static const _staggerMs = 40;

  // 0 collapsed, 1 fully grown.
  late final AnimationController _size = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _sizeMs),
    value: widget.startVisible ? 1 : 0,
  );

  // Entry of the cells, 0 → 1 across the stagger.
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _cellMs + 4 * _staggerMs),
    value: 1,
  );

  @override
  void didUpdateWidget(_MarkedRowSlot old) {
    super.didUpdateWidget(old);
    if (widget.visible == old.visible) return;
    final reduced = reducedMotionOf(context);
    if (widget.visible) {
      if (reduced) {
        _size.value = 1;
      } else {
        _size.forward();
        _entry.forward(from: 0);
      }
    } else {
      reduced ? _size.value = 0 : _size.reverse();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _size,
      builder: (context, _) {
        // Fully collapsed: nothing to find, tap or measure.
        if (_size.value == 0 && !widget.visible) return const SizedBox.shrink();
        // Clipped only while growing or shrinking: at rest the ring of a tapped
        // cell spills 3px outside the row and must not be cut.
        return ClipRect(
          clipBehavior: _size.value == 1 ? Clip.none : Clip.hardEdge,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: Curves.easeOut.transform(_size.value),
            child: Opacity(
              opacity: _size.value,
              child: Padding(
                padding: const EdgeInsets.only(top: _cellGap),
                child: widget.builder(_entry),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Scale and fade of one cell of a marked row as it appears, staggered by its
/// column. Without an [entry] animation it just shows the child.
class _EntryCell extends StatelessWidget {
  const _EntryCell({
    required this.entry,
    required this.index,
    required this.child,
  });

  final Animation<double>? entry;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    if (entry == null) return child;
    const total =
        _MarkedRowSlotState._cellMs + 4 * _MarkedRowSlotState._staggerMs;
    return AnimatedBuilder(
      animation: entry,
      child: child,
      builder: (context, child) {
        final ms = entry.value * total - index * _MarkedRowSlotState._staggerMs;
        final t = (ms / _MarkedRowSlotState._cellMs).clamp(0.0, 1.0);
        final curved = Curves.easeOutBack.transform(t);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -8 * (1 - curved)),
            child: Transform.scale(scale: 0.85 + 0.15 * curved, child: child),
          ),
        );
      },
    );
  }
}
