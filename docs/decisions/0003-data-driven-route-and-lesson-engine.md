# 0003. Data-driven learning route and lesson engine

Date: 2026-11-29

## Context
The Kana module grows from two tables into a path with lessons and practices. Future levels (N5 to
N3) will interleave them freely (lesson, practice, lesson, lesson…) and will need many lessons with
the same chat-style format. Hardcoding each lesson as a screen would repeat the player and bury the
copy in widgets.

## Decision
**Route as data.** `assets/routes/<id>.json` holds a flat, ordered list of steps: `id`, `type`
(`lesson` | `practice`), `title`, `subtitle`, optional `duration` and `tag`, `target`, plus `cta` (button
label) and `glyph` (background glyph). There are no sections: the list order is the numbering. A
`target` is `lesson:<lessonId>` or `screen:<screenId>` and is resolved in one place
(`lib/navigation/step_navigation.dart`).

**Lesson as data.** `assets/lessons/<id>.json` is a list of **beats**:
- `msgs`: guide text bubbles and/or one activity card, shown in order.
- `gate`: the id of an activity in `msgs` that must report completion.
- `after`: messages revealed only once the gate is done.
- `hint`: footer text while the gate is pending.
- `chip`: the user's reply that advances to the next beat. The last beat has none.

`Lesson.fromJson` validates this contract (gate ⇒ hint and a matching activity; chip on every beat
except the last).

**One engine.** `LessonController` (a `ChangeNotifier`, no widgets) flattens the beats into chat
items, reveals them with the delays 1000 ms (text) / 650 ms (card) / 120 ms (user reply) and exposes
the footer state: typing → hint → chip. With `MediaQuery.disableAnimations` there are no delays: the
current beat appears at once, but gates still hold back `after` and the chip.

**Activities as registered widgets.** `activityBuilders` maps an activity id to a widget built from
the JSON `data`. All lesson content (letters, kana ids, words, quiz copy, captions) lives in the JSON;
only generic UI chrome stays in widgets. Kana are referenced by romaji id and resolved against
`lib/data/kana.dart`, so the tables stay the single source of truth. Activities receive an
`ActivityScope` (complete the gate, open a target, restart, optional `onPlayKana`).

**Content loading.** `ContentLoader` reads the JSON through an `AssetBundle` and is handed to the tree
with a small `AppServices` `InheritedWidget`, so tests inject their own bundle.

## Update 2026-12-04: Lesson 2
The engine contract (beats, gate, after, hint, chip) did not change. What changed around it:
- **Marked kana in the data layer.** `lib/data/kana.dart` gains `KanaMark` (glyph and name, no colors), `Kana.mark`
  and `Kana.base`, the 25 marked kana per script and the lookups `kanaWithMark`, `markOfConsonant` and marked rows in
  `kanaForSyllable`. Marked kana are found by position or by base + mark, because じ/ぢ and ず/づ share a romaji.
  ぢ and づ reuse `ji.mp3` and `zu.mp3`.
- **The summary derives the next step from the route** (`NextStep`, see `chat-lesson.md`) instead of naming it in
  each lesson; the three strings per step type live in one place.
- **Three new activities** (`stamp`, `mark_rows`, `mark_selector`) and extensions of `syllable_builder`,
  `script_toggle`, `word_reveal` and `quiz`, all optional JSON fields, so Lesson 1 only lost its three summary fields.
- `LessonScreen` now loads the route together with the lesson; a missing route is a load error.

## Alternatives considered
- **Typed Dart constants** for route and lessons: no async loading, but every lesson needs a code
  change and review of Dart for what is really copy.
- **One screen per lesson:** simplest for lesson 1, but duplicates the chat player.
- **Route sections** (lessons here, practices there): rejected, it blocks interleaving.
- **A state-management package** for the lesson: not needed, the controller is local to one screen.

## Consequences
- New lessons are JSON files plus a registry line per new activity type.
- Content errors surface at load time (`FormatException`) and in the content tests, not on screen.
- The lesson JSON uses `FormatException` strictness: a typo in an activity's `data` fails when the
  activity is built.
- Revisit when progress persistence arrives (ADR 0002): the route needs "done" state per step and the
  lesson needs to report completion.
