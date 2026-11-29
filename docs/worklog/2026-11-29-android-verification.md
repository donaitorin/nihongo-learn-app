# Android verification
Date: 2026-11-29

## Goal
Run the app on an Android emulator, check it behaves like on iOS, and fix Android-specific issues. Until now it had only been run on the iOS simulator.

## Environment (step 1)
| Item | Value |
|---|---|
| Flutter | 3.41.6 stable (fvm), Dart 3.11.4 |
| Android toolchain | SDK 36.0.0, build-tools 36.0.0, JDK 17 (Homebrew), licenses accepted. `flutter doctor`: no issues |
| Emulator used | Pixel 9 Pro XL, Android 16 (API 36, Google APIs + Play Store), arm64-v8a, 1344×2992 @ 480 dpi |
| Other AVDs | Pixel 6 (API 34), Small Phone (API 36, 720×1280). Not used in this task |
| minSdk / targetSdk / compileSdk | 24 / 36 / 36 (all from `flutter.*`) |
| AGP / Gradle / Kotlin | 8.11.1 / 8.14 / 2.2.20 |
| applicationId | `com.example.nihongo_learn_app` (still the template value, **not changed**) |

The first Gradle build (122 s) made Gradle install NDK 28.2.13676358 into the SDK on its own. That is a change in the machine's SDK, not in the project. No Gradle, AGP, Kotlin, SDK or dependency file was modified.

## Findings (step 3)
| Area | Result |
|---|---|
| Build and run (debug) | OK, no errors. No exceptions or overflows in the log |
| Home, Kana route, Kana menu | OK. Route number nodes line up with the "TU RUTA" label; both cards share the same edges |
| Hiragana table | OK. All 11 rows visible above the nav (fits without scrolling on this screen) |
| Fonts | Dela Gothic One, M PLUS Rounded 1c and Klee One render, including あ, ア, か, 日 and the kanji. No fallback boxes |
| Status bar / gesture bar | OK on every screen checked (gesture navigation) |
| 3-button navigation | **Bug:** lesson reply chip half hidden under the nav bar. Fixed. Home and tables were already fine (`SafeArea` in `BottomNav`) |
| Back (system) | OK: lesson → route, and table → menu → route → Home → launcher (four presses, none skipped). App relaunches on Home |
| Text scale 1.3 | Lesson OK on device, also in 3-button mode. Other screens covered by the existing 1.0×/1.3× widget tests |
| Audio focus | **Bug** (found from the log and the plugin source, see below). Fixed. Needs your listening test |

## What changed
- `lib/widgets/lesson/lesson_footer.dart`: bottom padding is now `max(22, system bottom inset)`. The footer runs to the screen edge (`LessonScreen` uses `SafeArea(bottom: false)`), so it has to clear the system bar itself.
- `lib/services/ui_sound_service.dart`: `UiSoundConfig.audioContextFor(platform)` returns an Android context with `AndroidAudioFocus.none` (null on other platforms); tone pools are built with `AudioPool.create(audioContext: ...)` (`createFromAsset` has no such parameter).
- `test/widgets/lesson/lesson_footer_test.dart` (new): the chip clears a 48 dp inset; designed padding is kept with no inset.
- `test/services/ui_sound_service_test.dart` (new): Android tones request no focus; other platforms get null.
- `docs/design/chat-lesson.md`: footer padding and Android audio focus notes. `docs/README.md`: index.

## Decisions
- **Audio focus:** on Android every `audioplayers` player requests `AUDIOFOCUS_GAIN` and a new request makes the previous holder `pause()` (`WrappedPlayer.kt`, `onLoss`). So a chat tone paused the pronunciation and the next pronunciation paused the tone, which is exactly what `UiSoundService` was meant to avoid. The log showed `onAudioFocusChange(-1)` when the first tone played. Only the tones drop focus; pronunciation keeps the default (it may pause a music app, which is reasonable for a learning app).
- **Platform check lives in the service, not in a widget**, and only to avoid touching iOS: there `setAudioContext` rewrites the global `AVAudioSession` (see the chat-message-sounds worklog). I did not find a cleaner way to keep iOS untouched.
- **Footer inset uses `max(22, inset)`:** keeps the designed look where the inset is small. Side effect on iOS: on iPhones with a home indicator (34 pt) the footer is 12 pt taller than before, and the chip no longer overlaps the indicator area. If you want iOS strictly unchanged this needs a platform-specific rule; say so.

## How to test
```bash
fvm flutter analyze && fvm dart format lib test && fvm flutter test
fvm flutter run -d emulator-5554
```
Footer: `adb shell cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.threebutton`, open Kana → Empezar; the chip must sit fully above the bar. Restore with `...navbar.gestural`.

Audio (headphones or emulator volume up), Kana → Empezar:
1. Wait for Tomo's first bubble: soft "received" tone. Tap the yellow chip: "sent" tone, then "received" again.
2. When the "ESPAÑOL / JAPONÉS" card appears, tap "Tocá para juntar k + a": hear "ka". Tap the か tile again a few times: each tap restarts "ka".
3. Tap the chip again right while "ka" is still sounding: the tone must play **and** "ka" must keep playing (this was the bug).
4. In the vowel tiles and word cards, tap one sound and, before it ends, tap another: the first must be cut (expected).
5. Kana → Ver tablas → Hiragana: tap あ then い quickly: あ is cut by い (expected).

## Pending / TODO
- Your listening test of the audio focus fix (I cannot hear the emulator).
- `applicationId` is still `com.example.nihongo_learn_app` (known pending item), and the Android label is still `nihongo_learn_app` in the manifest.
- Not checked on device: lesson activities after the first card (vowels, word reveal, quiz, summary), and the Small Phone AVD (720×1280), where the tables will need scrolling. The iOS lesson footer was not seen after the change (simctl cannot tap): iOS builds and launches fine.
- The status bar/launcher icon and splash are still the Flutter defaults.

## Suggested commits
- `fix(lesson): keep the reply footer above the system navigation bar` → `lib/widgets/lesson/lesson_footer.dart`, `test/widgets/lesson/lesson_footer_test.dart`
- `fix(sound): stop chat tones from taking Android audio focus` → `lib/services/ui_sound_service.dart`, `test/services/ui_sound_service_test.dart`
- `docs: add Android verification worklog` → `docs/`
