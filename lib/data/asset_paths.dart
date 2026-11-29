/// Bundle keys of the data-driven content. Keys include the `assets/` prefix
/// because they are read with `rootBundle`, not `AssetSource`.
const kanaRouteAsset = 'assets/routes/kana.json';

String lessonAsset(String lessonId) => 'assets/lessons/$lessonId.json';

/// Interface sounds, relative to `assets/` like the kana audio paths. Their
/// source and license are in `assets/audio/ui/SOURCES.md`.
const uiAudioDir = 'audio/ui';
const messageSentSound = '$uiAudioDir/message_sent.mp3';
const messageReceivedSound = '$uiAudioDir/message_received.mp3';
