# Theme tokens

Source of truth: `lib/theme/`. Never hardcode these in widgets.

## Colors (`AppColors`)
| Token | Value | Use |
|---|---|---|
| `background` | `#F3F0FF` | Screen background |
| `ink` | `#1B1537` | Text, borders, dark buttons |
| `accent` | `#4C3FB0` | Secondary text |
| `muted` | `#5B5478` | Secondary/muted text, inactive icons |
| `navInactive` | = `muted` | Inactive nav items |
| `kana` / `n5` / `n4` / `n3` | `#FF7A59` / `#FFC53D` / `#4FDDB8` / `#A9B4FF` | Kana card, level cards |
| `navActive` | = `n5` | Active nav pill |
| `hiragana` / `katakana` | `#FF8FB8` / `#7CC8FF` | Syllabary colors |
| `lesson` | = `n5` | Lesson cards on a route |
| `practice` | `#3DD6B0` | Practice cards, correct answers, lesson summary |
| `tenten` | `#A9B4FF` (= `n3`) | Tiles and buttons of kana with tenten ゛ (Lesson 2) |
| `maru` | `#3DD6B0` (= `practice`) | Tiles and buttons of kana with maru ゜ (Lesson 2) |
| `quizWrong` | `#B9B0E6` | Wrong quiz answer (same hex as `dividerDash`, different role) |
| `emptyCellBorder` | `#CFC8F0` | Dashed border of empty table slots |
| `dividerDash` | `#B9B0E6` | Dashed section divider |

## Fonts (`AppFonts`, `AppText`)
- `DelaGothicOne` (400): titles, level codes, decorative glyphs.
- `MPlusRounded` (400/700/800): all body and UI text.
- `KleeOne` (600): only kana meant to be learned (table cells, lesson tiles).
- `AppText.eyebrow()`: 11px uppercase label ("ESPAÑOL", "TU RUTA").

## Shape (`AppRadii`, `AppDecorations`)
- Every card: solid 2px ink border. Featured cards add the hard shadow, offset (0, 5), no blur.
- Radii: home Kana card 24, menu cards 26, level cards 20, boxes and buttons 14, route and summary
  cards 22, activity cards 20, chat bubbles 18 (tail corner 6), tiles 12, reply chip 22.
- Shadows: `hardShadow` (0, 5), `hardShadowSmall` (0, 4) for activity cards, `ring` (3px, accent, no offset, no blur) for the tapped table cell, `hardShadowLarge` (0, 6) for the practice quiz's big cards, `ringWide` (4px accent) for the sounding option or button, `accentShadowSmall` (0, 4 accent) under "Confirmar", `hardShadowTiny` (0, 3) for
  the reply chip and word cards.

- `AppDecorations.borderOverlay(radius)`: the ink border alone, used as `foregroundDecoration` on clipped
  cards. Fills and giant glyphs inside a card clip at the outer radius, so a border painted only
  *behind* them loses its rounded corners. `InkCard`, the summary card and the script toggle use it.
- Text height: no change to `AppText`. M PLUS Rounded 1c is centered (caps measured 17 px above and 16 px
  below in a 44 px box); see the worklog of 2026-11-29 (audio and layout) for the real cause of the
  off-center chip.

## Practice quiz tokens
`AppRadii`: `practiceCard` 28 (prompt, result card, settings sheet top), `practiceFeedback` 26, `optionTile` 20,
`bigButton` 18, `practiceTile` 16 (menu actions and glyph box, missed kana). Layout and behavior:
[practice-quiz.md](practice-quiz.md).

## Shared widgets (`lib/widgets/`)
`InkCard`, `InkButtonLabel` (`light` variant), `BackCircleButton`, `BottomNav`, `KanaCell`, `DashedBorderBox`,
`DashedLine`, `MarkToggleButton` (the mark toggle of the tables and of the practice settings), `RouteStepCard`, `RouteNode`, `LoadError`. Chat lesson widgets are in
`lib/widgets/lesson/`, see [chat-lesson.md](chat-lesson.md). The practice quiz widgets are in
`lib/widgets/practice/`.

## Notes
- Text sits on colored surfaces in ink. White text is used only on ink pills and buttons.
- Table cells clamp the text scale to 1.0 because their height is fixed at 52.

## Marks
`KanaMark` (in `lib/data/kana.dart`) holds the glyph and the Spanish name only. The color of a mark is mapped in `lib/theme/kana_mark_style.dart` (`KanaMark.color`: white / `tenten` / `maru`), so `lib/data` never imports colors.
