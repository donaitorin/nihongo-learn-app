# Chat lesson pattern

Source of truth for the look: `docs/design/mockups/2026-11-29-kana-route-lesson-1/Leccion1.dc.html`.
Engine and data format: [ADR 0003](../decisions/0003-data-driven-route-and-lesson-engine.md).

## Screen anatomy
| Zone | Widget | Notes |
|---|---|---|
| Header | `LessonHeader` | Close button (44, "Salir de la lección"), guide avatar 44, name, "Lección N · title", progress bar. 2px ink border at the bottom. |
| Progress | in `LessonHeader` | One segment per beat: done = `kana` (coral), current = `n5` (yellow), pending = white. Label "Progreso: parte N de M". |
| Chat | `GuideBubble`, `UserBubble`, `TypingIndicator`, `ActivityCard` | Scrolls to the newest message after every change. |
| Footer | `LessonFooter` | One of: "<Guide> está escribiendo…", the hint (accent, up arrow), or "TOCÁ PARA RESPONDER" + reply chip. Min height 84. |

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

## Audio (not built yet)
`ActivityScope.onPlayKana` is `null` today. Vowel, syllable and toggle widgets already call it with the
tapped `Kana`. To enable sound, pass `(kana) => audioService.play(kana.audioPath)` from `LessonScreen`
(`TODO(audio)`); every kana in lesson 1 already has its mp3.

## Adding an activity
1. Widget in `lib/lesson/activities/` with a `fromData(Map, ActivityScope)` factory.
2. Register it in `activity_registry.dart`.
3. Use its id in a lesson JSON; if it gates, set `gate` to the same id and write a `hint`.
