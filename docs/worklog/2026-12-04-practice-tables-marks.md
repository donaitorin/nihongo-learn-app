# Tenten and maru in the practice tables
Date: 2026-12-04

## Goal
Let the Hiragana and Katakana practice tables show the 25 marked kana (tenten and maru) with two toggles, as in `docs/design/mockups/2026-12-04-practice-tables-marks/`.

## What changed
- `lib/data/kana.dart`: `KanaRow`, `kanaTableRows(syllabary, tenten:, maru:)` (rows in order, marked rows placed by the base kana they come from), `kanaRowsCount`, `kanaMarkSample`. The gojūon tables are unchanged.
- `lib/services/table_marks.dart` (new): `TableMarks` (`ChangeNotifier`, tenten and maru). `lib/services/app_services.dart`, `lib/app.dart`: `NihongoApp` is now a `StatefulWidget` that owns it and hands it out through `AppServices` (optional `tableMarks` argument for tests). `TODO(settings)` to persist it.
- `lib/widgets/mark_toggle_card.dart` (new): "MOSTRAR TAMBIÉN" card with both toggles and the hint.
- `lib/widgets/kana_cell.dart`: ring (`highlighted`), 350 ms bounce, `onTap` callback; the old "shrink + hard shadow while playing" is gone. `lib/theme/app_decorations.dart`: `AppDecorations.ring`.
- `lib/screens/kana_table_screen.dart`: now stateful; table is a column of rows (was a `GridView`) so marked rows can grow in and out; header counter; ぢ/づ note; ring timer (700 ms).
- Tests: `test/data/kana_rows_test.dart` (new), `test/screens/kana_table_marks_test.dart` (new). 196 tests pass; `analyze` and `format` clean.
- Docs: `docs/design/practice-tables.md` (new), `docs/design/theme.md`, `docs/README.md`.

## Decisions
- **Rows in the data layer:** marked rows are inserted after the base row whose first kana is the `base` of the marked row's first kana, so there is no list of kana or row order in widgets.
- **Collapse instead of remove:** marked rows stay in the tree and collapse (200 ms grow/fade), so turning a toggle off does not make the rows below jump. Fully collapsed they leave the tree, so tests and screen readers do not see them.
- **Entry animation only on toggle** (approved): a row already visible when the screen opens does not animate.
- **Ring by position,** not by character, so じ and ぢ are different cells.
- **State in `AppServices`,** no new dependency, same pattern as the audio services.
- **Column of rows instead of `GridView`:** every slot, dashed ones included, keeps 1/5 of the row minus 6px gaps; the layout test checks it at 390, 430 and 440 px, 1.0x and 1.3x, both tables, with a simulated 48px bottom inset.

## How to test
```bash
fvm flutter analyze && fvm dart format lib test && fvm flutter test
fvm flutter run
```
Kana → Ver tablas → Hiragana: toggle Tenten and Maru, tap marked cells (ぢ plays `ji`, づ plays `zu`), go back and open Katakana: the toggles are still on.

## Pending / TODO
- `TODO(settings)`: the toggle state is not persisted across restarts.
- I did not hear the audio on devices.

## Proposals (not applied)
- Persist the toggles once there is a settings store.
- A "Yōon" toggle for the きゃ… rows (audio already bundled).
- A small "ぢ" / "づ" badge on those cells to mark that they share audio with じ / ず.

## Suggested commits
See the end of the task summary.
