# Chat message sounds
Date: 2026-11-29

## Goal
Play a "received" tone when Tomo's text bubbles appear and a "sent" tone when the user's reply appears, without cutting or being cut by pronunciation audio.

## What changed
- `lib/services/ui_sound_service.dart` (new): `UiSoundService` (`playMessageSent`, `playMessageReceived`) on lazily created `AudioPool`s, plus `UiSoundConfig` (volume 0.45, 2 players per sound). No new dependency.
- `lib/data/asset_paths.dart`: `uiAudioDir`, `messageSentSound`, `messageReceivedSound`. `pubspec.yaml`: registers `assets/audio/ui/`.
- `lib/services/app_services.dart`, `lib/app.dart`: `UiSoundService` injected like `AudioService` (`NihongoApp(uiSoundService:)`).
- `lib/lesson/lesson_controller.dart`: optional `onMessageReceived` / `onMessageSent`, called when messages appear; one call per kind per batch; ignored after dispose.
- `lib/screens/lesson_screen.dart`: maps the callbacks to `UiSoundService` (`LessonScreen(uiSoundService:)`).
- Tests: `test/support/fake_ui_sound_service.dart`, `test/lesson/lesson_controller_test.dart` (message sounds group), `test/screens/lesson_screen_test.dart` (independent channels), `test/lesson/lesson_audio_assets_test.dart` (assets bundled).
- Docs: `docs/design/chat-lesson.md`, `docs/README.md`. The mp3 files and `SOURCES.md` were not touched. `.DS_Store` was already in `.gitignore`.

## Decisions
- **Separate service, not a method set on `AudioService`:** `AudioService` stops the previous sound on every play, which is what pronunciation needs and what tones must avoid.
- **`AudioPool` instead of one extra player:** each tone gets its own pre-loaded player, so quick messages can overlap. `PlayerMode.lowLatency` is a no-op on iOS (`setPlayerMode` does nothing in `audioplayers_darwin` 6.4.0), so the pool's preloaded players are what keeps latency low.
- **Silent switch (option A):** iOS has no per-player `AudioContext`: in `audioplayers_darwin` 6.4.0 `setAudioContext` sets the global session, so an ambient context on the tone player would also change pronunciation. Everything keeps the default `.playback` category, so tones play with the silent switch on.
- **Timing:** sounds are fired by the controller at the moment a message is added to the visible list, so they line up with the bubble replacing the typing indicator.

## How to test
```bash
fvm flutter analyze && fvm dart format lib test && fvm flutter test
fvm flutter run
```
Open Kana → Empezar: a soft tone with each of Tomo's bubbles (not with cards), another when you tap a reply chip. Tap a vowel while a tone plays: the pronunciation is not cut.

## Pending / TODO
- Needs a real iPhone test: volume balance of the tones against pronunciation, latency, and behavior with the silent switch on (they play today).
- **Follow-up task (after the iPhone test):** play the tones through iOS System Sound Services (`AudioServicesCreateSystemSoundID` / `AudioServicesPlaySystemSound`). They respect the silent switch on their own and do not touch the app's `AVAudioSession`, so pronunciation keeps playing with the switch on. It needs a small native method channel or a package, so it is a separate task and needs your OK.
- A sound on/off toggle for chat sounds once there is a settings screen.
- I did not hear the sounds in the simulator session.

## Suggested commits
- `feat(sound): add UI sound service for chat tones` → `lib/services/ui_sound_service.dart`, `lib/services/app_services.dart`, `lib/app.dart`, `lib/data/asset_paths.dart`, `pubspec.yaml`, `assets/audio/ui/`
- `feat(lesson): play message sounds when chat bubbles appear` → `lib/lesson/lesson_controller.dart`, `lib/screens/lesson_screen.dart`
- `test: cover chat message sounds` → `test/`
- `docs: document chat message sounds` → `docs/`
