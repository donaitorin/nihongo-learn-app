import '../data/kana.dart';
import '../models/syllabary.dart';
import 'practice_settings.dart';

/// The kana a round can ask about, in the order of the practice table with
/// marks. It is built from the table rows, so there is no list of kana here.
List<Kana> practicePool(
  Syllabary syllabary, {
  required bool tenten,
  required bool maru,
}) => List.unmodifiable([
  for (final row in kanaTableRows(syllabary, tenten: tenten, maru: maru))
    ...row.cells.whereType<Kana>(),
]);

/// [practicePool] for the given [settings].
List<Kana> practicePoolFor(Syllabary syllabary, PracticeSettings settings) =>
    practicePool(
      syllabary,
      tenten: settings.includeTenten,
      maru: settings.includeMaru,
    );

/// What a kana sounds like. Sounds are compared by audio file, not by
/// character: じ/ぢ, ず/づ and お/を share a recording, so they are the same
/// sound. It builds on the audio id overrides of `kana.dart`.
String soundId(Kana kana) => kana.audioPath;
