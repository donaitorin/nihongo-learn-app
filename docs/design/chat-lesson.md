# Chat lesson pattern

Source of truth for the look: `docs/design/mockups/2026-11-29-kana-route-lesson-1/Leccion1.dc.html`.
Engine and data format: [ADR 0003](../decisions/0003-data-driven-route-and-lesson-engine.md).

## Screen anatomy
| Zone | Widget | Notes |
|---|---|---|
| Header | `LessonHeader` | Close button (44, "Salir de la lección"), guide avatar 44, name, "Lección N · title", progress bar. 2px ink border at the bottom. |
| Progress | in `LessonHeader` | One segment per beat: done = `kana` (coral), current = `n5` (yellow), pending = white. Label "Progreso: parte N de M". |
| Chat | `GuideBubble`, `UserBubble`, `TypingIndicator`, `ActivityCard` | Scrolls to the newest message after every change. |
| Footer | `LessonFooter` | One of: "<Guide> está escribiendo…", the hint (accent, up arrow), or "TOCÁ PARA RESPONDER" + reply chip. Min height 84. Bottom padding is 22 or the system bottom inset, whichever is larger: the bar runs to the screen edge, so it clears the Android 3-button bar itself. |

## Bubbles
- Guide: left, white, 2px ink border, radius 18 with the bottom-left corner 6. Max 90% of the width.
  The avatar (30) shows on the first bubble of a run; the following ones keep an empty slot.
- User: right, `accent` background, white text (allowed on accent/ink surfaces), bottom-right corner 6.
  Max 80%.
- Activity cards align with the bubbles: left margin = avatar + gap (38).

## Activity cards
White, 2px ink border, radius 20, hard shadow offset (0, 4). The quiz is coral (`kana`), the summary
mint (`practice`) with the 5px shadow.

## Motion
- `PopIn`: 450 ms, rises 10px, scale .92 → 1 with a small overshoot, origin at the bubble's tail.
- Typing dots: 1000 ms loop, 150 ms stagger.
- Merge: 1100 ms. Script toggle and word flip: rotateX with perspective, 450 ms, 60 ms stagger.
- Everything reads `MediaQuery.disableAnimations` (`motionDuration`, `reducedMotionOf`). With it on
  there is no motion and no typing delay.
- Not ported: the pulsing halo on the merge button (decorative).

## Accessibility
- Targets ≥ 44. Kana tiles and cards have Semantics labels ("あ, a", "あ, tocá para ver cómo suena").
- Fixed-height tiles clamp text scaling to 1.0 inside the tile (like `KanaCell`); everything else grows
  with the text scale and is tested at 1.3×.

## Audio
`LessonScreen` wires two hooks of `ActivityScope` to the `AudioService` (taken from `AppServices`, so tests
inject a fake). Every new sound cuts the previous one, as in the tables.
- `onPlayKana(Kana)` plays `kana.audioPath`.
- `onPlayAudio(String assetPath)` plays any bundled file by its path relative to `assets/`. Paths come from
  the lesson JSON, never from widgets.

| Activity | Plays |
|---|---|
| Vowels | The kana, on every tap (the first reveals it, later taps replay it). |
| Syllable builder | The formed kana, on every pick, repeats included. Tapping the result tile replays it. |
| Word reveal | The word (`audio` field of the word in the JSON), on reveal and on every later tap. Revealed cards show a decorative speaker icon (excluded from semantics). |

| Stamp | The marked kana, when the stamp is placed (it also completes the gate). |
| Mark rows | The result kana when a row is revealed, and again on every later tap of that row. |
| Mark selector | The shown kana on every option tap (は, ば, ぱ), including re-tapping the selected one. |

Tiles and cards that play audio announce the hint "Tocá para escuchar". Words are in `assets/audio/words/`,
named after the word id (`neko.mp3`), next to `assets/audio/kana/`. `audio` is optional: a word without it
just reveals.

## Chat sounds
Two short tones make the lesson feel like a messaging app: `message_received.mp3` and `message_sent.mp3`
(`assets/audio/ui/`, source and license in `SOURCES.md`; paths in `lib/data/asset_paths.dart`).
- **Received:** when a guide *text* bubble replaces the typing indicator. Not for activity cards, not for
  the typing indicator itself.
- **Sent:** when the user's reply bubble appears after tapping the chip.
- **No bursts.** Each message plays one tone as it appears, with the normal timing (also after "Repetir" and
  when the lesson opens). With reduced motion several messages appear at once, so a batch plays one
  received tone (plus one sent tone if the batch includes the reply).
- **Separate from pronunciation.** `UiSoundService` uses its own `AudioPool` players, so a tone never cuts a
  kana or word and vice versa. Volume is `UiSoundConfig.messageVolume` (0.45); pronunciation plays at 1.0.
- **Who triggers them.** `LessonController` calls `onMessageReceived` / `onMessageSent`; `LessonScreen` maps
  them to `UiSoundService`. Widgets never play sounds. After `dispose()` the controller ignores its timers'
  callbacks.
- **Android audio focus.** Android players request audio focus by default and a new request pauses the
  previous holder, so a tone would cut pronunciation and vice versa. The tone pools use
  `UiSoundConfig.audioContextFor`, which returns an Android context with `AndroidAudioFocus.none` and null on
  other platforms (on iOS `setAudioContext` rewrites the global session). Pronunciation keeps the default.
- **Silent switch.** Both kinds of sound use the default iOS `.playback` category, so they play with the
  silent switch on (see the worklog's Pending section).

## Lesson 2 activities (tenten and maru)
Kana in the JSON are ids: `base` is a romaji id (`ka`) and `mark` is `tenten` or `maru`; the marked kana is
looked up with `kanaWithMark` in `lib/data/kana.dart`. Mark colors come from `lib/theme/kana_mark_style.dart`.
| Id | What it is | Gate |
|---|---|---|
| `stamp` | Base tile + button; the mark drops on the top-right corner (1100 ms), the tile crossfades to the marked kana, then "か + ゛ = が · ka → ga". Eyebrow and button label come from the JSON. | stamped |
| `mark_rows` | Rows `base → ? / result · rule`; counter n/N. Rule strings come from the JSON. | all rows revealed |
| `mark_selector` | One tile and a 3-option `SegmentedControl` (Sin marca / Tenten ゛ / Maru ゜). Caption turns into "は ha · ば ba · ぱ pa" once both marks were tried. | tenten and maru tried |

Extended activities:
- `syllable_builder`: consonant buttons show their mark (゛ or ゜) under the letter and use the mark color when
  selected; the result tile uses it too and shows its origin ("し + ゛"). Optional `consonantsLabel` replaces the
  eyebrow and optional `irregular` (`{"zi": "message"}`) overrides the default warning. The warning depends on
  the *naive* reading (consonant + vowel), via `SyllableReading.isIrregular`: zi, di and du warn, no other marked
  pair does.
- `script_toggle`: rows may be marked (`ga`…`go`); both tables are searched by `kanaFor`.
- `word_reveal`: optional `mark` per word, shown under the script badge; `why` is now optional.
- `quiz`: options are script names (Lesson 1) or `{id, label, glyph}`; optional `formula` is shown before the
  explanation, `word` and `reading` are optional.
- `SegmentedControl` (`lib/widgets/lesson/segmented_control.dart`) is shared by the script toggle and the mark
  selector; it repaints the border on top so the selected fill never covers the rounded corners.

## Summary card and the next step
The summary no longer carries `next`, `continueLabel` or `continueTarget`. `LessonScreen` loads the route and
`NextStep.after(route, lessonId)` (`lib/navigation/next_step.dart`) derives them:
| Next step in the route | Line | Button |
|---|---|---|
| a lesson | "Siguiente en tu ruta: Lección N · title" | "Siguiente lección" |
| a practice | "Siguiente en tu ruta: title" | "Ir a practicar" |
| none (last step, or lesson not in the route) | no line | "Volver a la ruta" (pops to the route screen) |

All four strings live in `NextStep`. Lessons are numbered by position among the lesson steps
(`LearningRoute.displayTitle`); a test checks it matches each lesson's `number`.

## Adding an activity
1. Widget in `lib/lesson/activities/` with a `fromData(Map, ActivityScope)` factory.
2. Register it in `activity_registry.dart`.
3. Use its id in a lesson JSON; if it gates, set `gate` to the same id and write a `hint`.
