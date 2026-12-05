# Practice tables (Hiragana and Katakana)
Source of truth: `docs/design/mockups/2026-12-04-practice-tables-marks/` (`Hiragana.dc.html`, `Katakana.dc.html`).

## Anatomy
Header (back, "ひらがな · N caracteres", title, glyph) → `MarkToggleCard` → table → ぢ/づ note (tenten only). The whole body scrolls; `BottomNav` stays fixed and already pads itself with the system bottom inset, so nothing hides behind the Android navigation bar.

## Toggles card
White card, "MOSTRAR TAMBIÉN", two toggles in a 2-column grid, the hint ("Tocá un carácter para escuchar cómo suena") under them.
- **Off:** white, hard shadow (0, 3), plus icon. **On:** `AppColors.tenten` / `AppColors.maru` (via `KanaMark.color`), no shadow, moved down 3px, check icon. Both can be on.
- Glyph (゛ / ゜) in a 30px white circle, Klee One. The sample ("が ざ だ ば", "ぱ ぴ ぷ ぺ ぽ", or the katakana ones) comes from `kanaMarkSample`.
- Semantics: button + toggled, "Tenten, activado" / "Tenten, desactivado". Min height 52.

## Rows
`kanaTableRows(syllabary, tenten:, maru:)` in `lib/data/kana.dart` returns the rows in order: each gojūon row followed by the marked rows made from it (が under か, ざ under さ, だ under た, ば and ぱ under は). Counter: 46 / 66 (tenten) / 51 (maru) / 71 (both).
- Marked rows: all 5 cells in the mark color. Basic rows keep today's colors (first column in the syllabary color).
- The table is a column of rows; every slot, empty dashed ones included, is 1/5 of the row minus the 6px gaps, height 52.
- Marked rows are always built and collapse when their toggle is off (grow and fade 200 ms; nothing in the tree when fully collapsed). Rows that appear because of a toggle also animate their cells in, 380 ms with a 40 ms stagger per column. A row already on when the screen opens does not animate. With `disableAnimations` everything is instant.
- The ぢ/づ note ("ぢ y づ suenan igual que じ y ず.", katakana version too) shows only with tenten, kana in Klee One, taken from the data.

## Tap feedback
Each tap plays the cell's audio (it cuts the previous one; ぢ and づ use `ji.mp3` / `zu.mp3`), bounces (350 ms: 1 → .9 → 1.06 → 1) and shows `AppDecorations.ring` for 700 ms or until another cell is tapped. The ring is tracked by row and column, so じ and ぢ are different cells. With `disableAnimations` there is the ring and no bounce. This replaces the old "shrink + hard shadow while playing".

## State
`TableMarks` (`lib/services/table_marks.dart`) is owned by `NihongoApp` and handed out through `AppServices`, so Hiragana and Katakana share it for the session. A table shown alone (tests) creates its own. `TODO(settings)`: it is not persisted across restarts.
