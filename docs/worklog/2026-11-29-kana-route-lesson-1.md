# Kana route and Lesson 1
Date: 2026-11-29

## Goal
Home's Kana card now opens a new Kana route (a numbered path: lesson 1 → practice). Lesson 1,
"¿Qué son los kana?", is a chat with a guide, played by a reusable, data-driven lesson engine. The
existing Hiragana/Katakana menu stays as the practice step. Specs: the four mockups in
`docs/design/mockups/2026-11-29-kana-route-lesson-1/`.

## What changed
**Content (assets)**
- `assets/routes/kana.json`: the route (2 steps).
- `assets/lessons/lesson_01.json`: the 7 beats, copy verbatim from `Leccion1.dc.html`.
- `pubspec.yaml`: registers `assets/routes/` and `assets/lessons/`.

**Models and services**
- `lib/models/route_step.dart`: `LearningRoute`, `RouteStep`, `StepType`, `StepTarget`.
- `lib/models/lesson.dart`: `Lesson`, `Beat`, `LessonMessage` (text | activity), `Guide`, with validation.
- `lib/services/content_loader.dart`, `lib/services/app_services.dart`: JSON loading through an
  `AssetBundle`, handed to the tree with an `InheritedWidget`.
- `lib/data/asset_paths.dart`: bundle keys of the content.
- `lib/data/kana.dart`: `kanaFor` (by romaji) and `kanaForSyllable` (by consonant row + vowel).
- `lib/data/syllable_rules.dart`: `readSyllable`, `SyllableReading.isIrregular`.

**Lesson engine**
- `lib/lesson/lesson_controller.dart`: beats, gates, delays, footer state, reduced motion.
- `lib/lesson/activities/`: `merge`, `vowels`, `syllable_builder`, `script_toggle`, `word_reveal`, `quiz`,
  `summary`, plus `activity_scope.dart` and `activity_registry.dart`.
- `lib/widgets/lesson/`: `LessonHeader`, `LessonFooter`, bubbles and typing indicator, `ActivityCard`,
  `KanaTile`, `PopIn`, `Bump`, `GuideAvatar`, motion helpers.

**Screens and navigation**
- `lib/screens/kana_route_screen.dart`, `lib/screens/lesson_screen.dart`.
- `lib/navigation/step_navigation.dart`: resolves `lesson:` and `screen:` targets.
- `lib/widgets/route_step_card.dart`, `route_node.dart`, `load_error.dart`.
- `lib/screens/home_screen.dart`: Kana card opens the route.
- `lib/screens/kana_menu_screen.dart`: back button label is now "Volver a Kana".
- `lib/widgets/ink_button_label.dart`: new `light` variant.
- `lib/app.dart`: wraps the app in `AppServices`.
- `lib/theme/`: tokens `muted`, `practice`, `quizWrong`, `lesson`; `navInactive` now references `muted`;
  radii, small shadows, `AppText.eyebrow`.

**Tests** (58 total): `test/models/content_test.dart`, `test/data/syllable_rules_test.dart`,
`test/lesson/lesson_controller_test.dart`, `test/lesson/activities_test.dart`,
`test/screens/lesson_screen_test.dart`, `test/screens/screens_test.dart` (updated), support files.

## Decisions
- ADR 0003: route and lessons as JSON, one engine, activities as registered widgets.
- Kana are referenced by romaji id in the JSON and resolved against `lib/data/kana.dart`. There is no
  `assets/kana.json`; the tables stay the source of truth.
- The builder finds kana by position in the gojūon table (`kanaForSyllable`), so `si` resolves to し
  and `shi` is its real reading. Irregular = naive `consonant + vowel` ≠ the table's romaji.
- Gate ids equal the activity id (mockup's `combo`, `toggle`, `words` became `syllable_builder`,
  `script_toggle`, `word_reveal`).
- Activity content is in the JSON (merge letters, vowel list, consonants, toggle row, words, quiz,
  summary). Generic chrome stays in widgets ("ESPAÑOL", "JAPONÉS", "TOCÁ PARA RESPONDER", "Tocá",
  the builder's "1 · ELEGÍ UNA CONSONANTE" labels, the typing line).
- Extra step fields `cta` and `glyph` (the mockup cards differ: "Empezar"/"Ver tablas", 字 / あア).
- Lesson 1 ends with "Ir a practicar" → `pushReplacement`, so the stack is Home → route → Kana menu and
  its back button returns to the route.
- The route steps are laid out with a `Stack`, not `IntrinsicHeight` (it overflowed, same lesson as
  the Kana menu).
- Reduced motion: no delays, no animations; the current beat shows at once; gates still hold `after`
  and the chip.
- Tests use a non-caching file `AssetBundle`: `rootBundle` I/O does not complete under the fake clock.

## How to test
```bash
fvm flutter pub get
fvm flutter analyze
fvm dart format lib test
fvm flutter test
fvm flutter run
```
Manual: Home → "Entrar a Kana" → route (counter "0 de 2") → "Empezar" → answer the chips and finish
each activity (the chip appears only after it) → "Ir a practicar" → Kana menu → back → route. Try
Settings → Accessibility → Reduce Motion / bigger text. Try `s + i`, `t + i`, `t + u`, `h + u` in the
syllable builder for the "¡Ojo!" warning.

## Pending / TODO
- `TODO(progress)`: route counter is fixed at "0 de N"; no progress persistence (needs a dependency).
- `TODO(mascot)`: guide name "Tomo" and glyph 友 are placeholders (in `lesson_01.json`).
- `TODO(audio)`: `ActivityScope.onPlayKana` is not wired; see `docs/design/chat-lesson.md`.
- `TODO(copy)`: "No se pudo cargar el contenido." (`LoadError`) is my wording, not from the designs.
- Words ねこ/テレビ/ありがとう/ピザ and the quiz word モンテビデオ use voiced kana (が, ザ, ビ, ピ, デ)
  that are not in the 46-character tables yet; the content test whitelists them.
- The merge button's pulsing halo from the mockup was not ported.
- Kana menu and table screens still show "PASO 0" / old copy; unchanged on purpose.
- Verified on the iOS 18.3 simulator (`flutter run` boots, no errors) and an iOS simulator build; I did
  not click through the lesson there, only in widget tests.

## Suggested commits
- `feat(theme): add practice, quiz and chat tokens` → `lib/theme/`
- `feat(data): add kana lookups and syllable reading rules` → `lib/data/kana.dart`, `lib/data/syllable_rules.dart`
- `feat(content): add route and lesson models, loader and JSON content` → models, services, asset paths, `assets/routes/`, `assets/lessons/`, `pubspec.yaml`
- `feat(lesson): add lesson engine, chat widgets and activities` → `lib/lesson/`, `lib/widgets/lesson/`
- `feat(kana): add Kana route and Lesson 1 screens` → screens, navigation, route widgets, `lib/app.dart`
- `test: cover route, lesson engine, activities and navigation` → `test/`
- `docs: document the Kana route and the lesson engine` → `docs/`
