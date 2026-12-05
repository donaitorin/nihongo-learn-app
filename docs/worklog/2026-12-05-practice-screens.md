# Practice quiz screens: Reading and Listening (stage 2)
Date: 2026-12-05

## Goal
Screens for the engine of stage 1 ([worklog](2026-12-05-practice-engine.md)): the Kana menu with three
actions per syllabary and the practice screen in two modes.

## What changed
- `lib/screens/kana_menu_screen.dart`: non-tappable syllabary cards with Tabla, Lectura and Escucha.
- `lib/screens/kana_practice_screen.dart` (new): the round state, sounds and navigation.
- `lib/widgets/practice/` (new): `practice_header`, `prompt_card`, `option_tile`, `feedback_panel`
  (also `ConfirmButton`), `settings_sheet`, `result_view`, `circle_icon_button`.
- `lib/practice/practice_feedback_text.dart` (new): feedback texts and verdict, pure Dart.
- `lib/widgets/mark_toggle_card.dart`: the toggle is now public (`MarkToggleButton`) and reused by the sheet.
- `lib/theme/app_decorations.dart`: practice radii, `hardShadowLarge`, `ringWide`, `accentShadowSmall`.
- Tests: `test/screens/kana_practice_test.dart`, `test/practice/practice_feedback_text_test.dart`,
  `test/support/slow_audio_service.dart`; the menu taps in `screens_test.dart` and `kana_table_marks_test.dart`
  now use the new semantics labels.
- Docs: `docs/design/practice-quiz.md`, `theme.md`, ADR 0004 addendum, `docs/README.md`.

## Decisions
- `AnswerFeedback.stop()` runs on every way out of a question; leaving the screen goes through `PopScope`
  because `dispose` waits for the route transition (ADR 0004 addendum).
- Autoplay in listening happens after that `stop()`, so no answer tone overlaps the prompt.
- Plays are counted: a sound ending because another replaced it must not clear the ring of the new one.
- Services and the engine are resolved in `initState` (looking them up lazily in `dispose` threw).

## How to test
- `fvm flutter test test/screens/kana_practice_test.dart`.
- By hand: Home → Entrar a Kana → Ver tablas → Lectura / Escucha of each syllabary. Play a round with every
  option style, open the settings (apply and close), finish with mistakes, "Repasar errores" and "Otra ronda".
  Try the back button and the iOS swipe with a feedback panel open.

## Pending / TODO
- `TODO(settings)`: practice settings and table toggles are not persisted.
- `TODO(credits)`: CC BY credits screen for the answer tones (see `assets/audio/ui/SOURCES.md`).
- The route card "Práctica de kana" still says "Tablas de hiragana y katakana con audio"; its copy was not
  part of this task.
- The tones' real volume and the 500 ms delay were not heard on a device (see the checklist in the summary).

## Suggested commits
See the end of the task summary.
