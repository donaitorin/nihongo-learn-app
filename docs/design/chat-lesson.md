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

## Adding an activity
1. Widget in `lib/lesson/activities/` with a `fromData(Map, ActivityScope)` factory.
2. Register it in `activity_registry.dart`.
3. Use its id in a lesson JSON; if it gates, set `gate` to the same id and write a `hint`.
