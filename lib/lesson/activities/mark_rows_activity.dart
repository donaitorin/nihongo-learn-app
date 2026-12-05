import 'package:flutter/material.dart';

import '../../data/kana.dart';
import '../../models/syllabary.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_decorations.dart';
import '../../theme/app_text.dart';
import '../../theme/kana_mark_style.dart';
import '../../widgets/lesson/activity_card.dart';
import '../../widgets/lesson/bump.dart';
import '../../widgets/lesson/kana_tile.dart';
import '../../widgets/lesson/motion.dart';
import 'activity_scope.dart';

/// One row of [MarkRowsActivity]: a base kana, the mark it takes and the
/// rule that names the change (`k → g`).
class MarkRow {
  const MarkRow({required this.base, required this.result, required this.rule});

  final Kana base;
  final Kana result;
  final String rule;
}

/// A list of buttons, each hiding the marked version of its base kana behind
/// a "?". Tapping reveals it; tapping again replays it.
/// Gate: every row revealed.
class MarkRowsActivity extends StatefulWidget {
  const MarkRowsActivity({
    super.key,
    required this.title,
    required this.rows,
    required this.onComplete,
    this.onPlayKana,
  });

  factory MarkRowsActivity.fromData(
    Map<String, Object?> data,
    ActivityScope scope,
  ) => MarkRowsActivity(
    title: data.string('title'),
    rows: [
      for (final r in data['rows']! as List<Object?>)
        _rowFrom(r! as Map<String, Object?>),
    ],
    onComplete: scope.onComplete,
    onPlayKana: scope.onPlayKana,
  );

  static MarkRow _rowFrom(Map<String, Object?> json) {
    final base = kanaFor(Syllabary.hiragana, json.string('base'));
    if (base == null) throw FormatException('Unknown kana "${json['base']}"');
    final mark = KanaMark.parse(json.string('mark'));
    final result = kanaWithMark(Syllabary.hiragana, base.romaji, mark);
    if (result == null) {
      throw FormatException('${base.char} cannot take ${mark.name}');
    }
    return MarkRow(base: base, result: result, rule: json.string('rule'));
  }

  final String title;
  final List<MarkRow> rows;
  final VoidCallback onComplete;
  final ValueChanged<Kana>? onPlayKana;

  @override
  State<MarkRowsActivity> createState() => _MarkRowsActivityState();
}

class _MarkRowsActivityState extends State<MarkRowsActivity> {
  final _revealed = <int>{};

  void _tap(int i) {
    widget.onPlayKana?.call(widget.rows[i].result);
    if (_revealed.contains(i)) return;
    setState(() => _revealed.add(i));
    if (_revealed.length == widget.rows.length) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return ActivityCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(widget.title, style: AppText.eyebrow())),
              Text(
                '${_revealed.length}/${widget.rows.length}',
                style: AppText.body(
                  12,
                  weight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          for (final (i, row) in widget.rows.indexed)
            _RowButton(
              row: row,
              revealed: _revealed.contains(i),
              onTap: () => _tap(i),
            ),
        ],
      ),
    );
  }
}

class _RowButton extends StatelessWidget {
  const _RowButton({
    required this.row,
    required this.revealed,
    required this.onTap,
  });

  final MarkRow row;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mark = row.result.mark;
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      hint: revealed ? 'Tocá para escuchar' : null,
      label: revealed
          ? '${row.base.char} con ${mark.title.toLowerCase()} es '
                '${row.result.char}, ${row.rule}'
          : '${row.base.char}, tocá para ponerle ${mark.title.toLowerCase()}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        decoration: AppDecorations.card(
          color: revealed ? AppColors.background : AppColors.white,
          radius: AppRadii.box,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                spacing: 8,
                children: [
                  _Tile(char: row.base.char, color: AppColors.white),
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                  if (revealed)
                    Bump(
                      duration: motionDuration(context, 400),
                      child: _Tile(char: row.result.char, color: mark.color),
                    )
                  else
                    const _Tile(char: '?', color: AppColors.white),
                  Expanded(
                    child: Text(
                      revealed ? row.rule : 'Tocá',
                      textAlign: TextAlign.end,
                      style: AppText.body(
                        14,
                        weight: FontWeight.w800,
                        color: revealed ? AppColors.ink : AppColors.muted,
                      ),
                    ),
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

class _Tile extends StatelessWidget {
  const _Tile({required this.char, required this.color});

  final String char;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      child: KanaTile(
        char: char,
        color: color,
        height: 48,
        kanaSize: 28,
        semanticsLabel: char,
        radius: AppRadii.tile,
      ),
    );
  }
}
