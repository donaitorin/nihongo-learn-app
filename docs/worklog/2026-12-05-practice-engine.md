# Practice quiz: engine, settings and answer sounds (stage 1)
Date: 2026-12-05

## Goal
First stage of Reading and Listening practice: the question engine, the shared practice settings and
the correct/wrong answer sounds. No new screens yet (stage 2).

## What changed
- `lib/practice/practice_settings.dart`: modes, enums and the immutable `PracticeSettings`.
- `lib/practice/practice_settings_store.dart`: `PracticeSettingsStore` and `PracticeSettingsDraft`, `TODO(settings)`.
- `lib/practice/practice_pool.dart`: pool from the table rows, `soundId`.
- `lib/practice/practice_round.dart`: `PracticeQuestion`, `PracticeRound` (score, missed list).
- `lib/practice/practice_engine.dart`: rounds, retry round, distractor rule, `StateError` when sounds run out.
- `lib/services/ui_sound_service.dart`: `playCorrect`, `playWrong`, `stopAnswerTones`; `answerVolume` and `answerPronunciationDelay` in `UiSoundConfig`.
- `lib/services/answer_feedback.dart`: tone, then pronunciation after the delay; `stop` and `dispose`.
- `lib/services/app_services.dart`, `lib/app.dart`: the settings store is app-level state.
- `lib/data/asset_paths.dart`: answer tone paths (the trimmed mp3).
- Test support: the fakes log every call, to check ordering.

## Decisions
- ADR [0004](../decisions/0004-practice-quiz-engine.md).
- The tones are the trimmed mono mp3 (0.94 s). No WAV ships in the app (a test checks it).
- `answerPronunciationDelay` is 500 ms, provisional: the main hit lasts about 0.3 s, to tune by ear.
- Moving on (next question, result, retry, another round, Apply, leaving) calls `AnswerFeedback.stop()`:
  no tone may overlap the autoplay of the next listening prompt.

## How to test
- `fvm flutter test test/practice test/services`
- Full checklist: `fvm flutter analyze`, `fvm dart format lib test`, `fvm flutter test`.

## Pending / TODO
- `TODO(settings)`: the settings are not persisted.
- `TODO(credits)`: CC BY credits screen for the answer tones.
- `assets/audio/ui/SOURCES.md` still describes the original WAVs ("Changes: none"); it should record the
  trim to 0.9 s mono mp3 (CC BY needs the change noted). Not edited here.
- Sounds were not heard on a device; stage 1 has no UI to trigger them.

## Suggested commits
See the end of the task summary.
