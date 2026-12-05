# Lesson 2: Tenten y maru
Date: 2026-12-04

## Goal
Add Lesson 2 ("Tenten y maru") to the Kana route, between Lesson 1 and the practice, with three new activities and extensions of four existing ones. Specs: `docs/design/mockups/2026-12-04-kana-lesson-2/` (`Leccion2.dc.html`, `KanaInicio.dc.html`, `Leccion1.dc.html`).

## What changed
**Data**
- `assets/routes/kana.json`: Lesson 2 as step 2, the practice is step 3. The header counter ("0 de 3") and the connectors were already derived from `steps.length`.
- `assets/lessons/lesson_02.json` (new): 8 beats, copy verbatim from the mockup. The 4 word audios are in `assets/audio/words/` (they were untracked, not touched).
- `assets/lessons/lesson_01.json`: the summary lost `next`, `continueLabel` and `continueTarget` (now derived from the route).
- `lib/data/kana.dart`: `KanaMark` (glyph + name, no colors), `Kana.mark` / `Kana.base`, 25 marked kana per script, `kanaWithMark`, `markOfConsonant`; `kanaFor` and `kanaForSyllable` also search the marked rows. The gojūon tables are unchanged.
- `lib/data/syllable_rules.dart`: doc comment only. `isIrregular` already compares the naive reading with the kana's romaji, so zi, di and du are detected from the data.

**Theme**: `AppColors.tenten` (= `n3`), `AppColors.maru` (= `practice`); `lib/theme/kana_mark_style.dart` maps mark → color.

**Navigation**
- `lib/navigation/next_step.dart` (new): `NextStep.after(route, lessonId)` gives the "next" line, the button label and the target. `LearningRoute.displayTitle` in `lib/models/route_step.dart` builds "Lección N · title".
- `lib/lesson/activities/activity_scope.dart`: `nextStep` and `onBackToRoute`. `lib/screens/lesson_screen.dart`: loads the route with the lesson and wires both.
- `lib/lesson/activities/summary_activity.dart`: takes line, label and target from the scope; the line is optional.

**Activities**
- New: `stamp_activity.dart`, `mark_rows_activity.dart`, `mark_selector_activity.dart`, registered in `activity_registry.dart`.
- `lib/widgets/lesson/segmented_control.dart` (new): generic control extracted from the script toggle, shared with the selector.
- Extended: `syllable_builder_activity.dart`, `script_toggle_activity.dart`, `word_reveal_activity.dart`, `quiz_activity.dart` (see `docs/design/chat-lesson.md`).

**Tests** (137 pass): `test/data/kana_test.dart`, `test/data/syllable_rules_test.dart`, `test/navigation/next_step_test.dart` (new, three cases), `test/lesson/lesson2_activities_test.dart` (new), `test/models/content_test.dart`, `test/lesson/lesson_audio_assets_test.dart` (both lessons), `test/screens/kana_route_layout_test.dart` (3 rows at 390/430/440 px, 1.0x/1.3x), `test/screens/screens_test.dart` (navigation and full playthroughs at 1.0x and 1.3x with real fonts), `test/support/lesson_driver.dart` (`playLesson2`).

**Docs**: `docs/design/chat-lesson.md`, `docs/design/theme.md`, ADR 0003 (update section), `docs/README.md`.

## Decisions
- **Warnings follow the naive reading** (what the learner picked), per your note: z+i, d+i and d+u warn; nothing else in the marked rows does. Default message is generic; the JSON `irregular` map overrides it (di and du have their own).
- **No ADR of its own:** the engine contract did not change (ADR 0003 has an update section).
- **Kana ids are base + mark** in the JSON; glyphs, audio and the formula text ("か + ゛ = が · ka → ga", "は ha · ば ba · ぱ pa") are derived from `kana.dart`, so they cannot drift from the tables.
- **Next step from the route:** lessons are numbered by position among lesson steps; a test ties that to each lesson's `number`. "Volver a la ruta" pops the lesson (the route is below it in the stack).
- **Stamp sound and gate fire on tap**, not when the 1.1 s animation ends (same as the merge activity), so tests need no timers.
- `word_reveal`'s `why` became optional (Lesson 2 words show the mark instead).

## How to test
```bash
fvm flutter analyze && fvm dart format lib test && fvm flutter test
fvm flutter run
```
Kana → step 2 "Tenten y maru": play through the 8 beats; at the end "Ir a practicar" opens the Kana menu. Lesson 1's summary now says "Siguiente en tu ruta: Lección 2 · Tenten y maru" with "Siguiente lección".

Verified: `analyze` clean, format clean, 137 tests pass. The app was launched on the iOS simulator (iPhone 16 Pro) and the Android emulator (Pixel 6, API 34). On Android I opened the route (3 steps, connectors, "0 de 3"), Lesson 2's header (8 segments, subtitle) and the stamp activity. On iOS the app built and launched without errors, but the screenshot failed (read-only file system), so I did not look at it. I did not hear any audio.

## Pending / TODO
- The mark rows, selector, builder and the rest of the beats were checked by widget tests (1.0x and 1.3x), not by hand on a device.
- Listening check of the 4 new word recordings and of ぢ/づ (they reuse `ji`/`zu`).
- `TODO(progress)` on the route screen is unchanged: "0 de 3" stays fixed until progress is stored.

## Proposals (not applied)
- Dakuten and handakuten sections in the Hiragana and Katakana practice tables (the 25 marked kana and their audio already exist in `kanaMarkedTableFor`).
- Yōon (きゃ…) as a next lesson: the audio files are already in `assets/audio/kana/`.

## Suggested commits
See the end of the task summary.
