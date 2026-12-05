# 0004. Practice quiz engine and the distractor rule

Date: 2026-12-05

## Context
Reading and Listening practice ask the learner for the sound of a kana (or the kana of a sound) with
four options. The questions must come from the same data as the tables, rounds must be reproducible
in tests, and the options must never be ambiguous. Some kana are different characters with one sound:
じ/ぢ (`ji`), ず/づ (`zu`) and お/を (`o`).

## Decision
**Pure Dart engine in `lib/practice/`**, no widgets and no platform calls:
- `practicePool` builds the pool from `kanaTableRows` (basic kana, plus tenten and/or maru rows), so
  the pool is in the order of the practice table and no list of kana lives in the quiz.
- `PracticeEngine(random:)` builds a `PracticeRound` (order "En orden" or "Aleatorio", 10, 20 or all
  questions, capped by the pool). `retryRound` makes a round of the missed kana only, shuffled, with
  distractors from the full pool.
- `PracticeRound` holds the score and the missed kana, once each.

**Distractor rule.** The four options have four different *sounds*, compared by audio file
(`soundId(kana) = kana.audioPath`). That reuses the audio id overrides of `kana.dart`, so the rule
follows the data with no special case in the quiz. If a pool ever has fewer than four sounds the engine
throws a `StateError` (an `assert` would be stripped in release); a test checks that every combination of
settings keeps at least four.

**Settings** (`PracticeSettings`, immutable) live in `PracticeSettingsStore`, a `ChangeNotifier` owned by
`NihongoApp` and handed out by `AppServices`, like `TableMarks`. They are shared by both syllabaries and
both modes; the option style is stored per mode. The sheet edits a `PracticeSettingsDraft`: "Aplicar"
replaces the settings and always notifies (the round restarts), dropping the draft discards it.

**Answer sounds.** `UiSoundService.playCorrect/playWrong` use their own `AudioPool`s, with the chat tones'
audio-focus policy. `AnswerFeedback` plays the tone on confirm and the answer's pronunciation after
`UiSoundConfig.answerPronunciationDelay`. `stop()` cancels the pending pronunciation and stops a tone still
sounding; it runs before the next question (whose sound may autoplay) and on leaving.

## Alternatives considered
- Comparing options by character or romaji: じ/ぢ share a romaji, and お/を differ in both, so it lets
  identical-sounding options through.
- A state management package for the settings: the same `ChangeNotifier` pattern already serves the tables.
- `assert` for the pool size: not checked in release builds.

## Consequences
- Adding kana (yōon, for instance) only needs the data and pool; the rule keeps working.
- Settings are not persisted yet (`TODO(settings)`).
- The answer tones are CC BY: the app needs a credits screen (`TODO(credits)`, see `assets/audio/ui/SOURCES.md`).

## Stage 2 addendum (screens)
- `KanaPracticeScreen` calls `AnswerFeedback.stop()` at every point that leaves a question: Siguiente,
  Ver resultado, Repasar errores, Otra ronda and Aplicar (all through `_startQuestion`, or directly for the
  result), the replay button, the close button, and the system back button or iOS swipe. The last three go
  through `PopScope`, which fires as the route *starts* to leave, before `dispose` (which waits for the
  transition and would let the delayed pronunciation play during it).
- In listening, a question's prompt autoplays only after that `stop()` and after
  `UiSoundConfig.listeningAutoplayDelay`; the same cancellation points drop a waiting autoplay.
