import '../models/syllabary.dart';
import 'kana.dart';

/// A consonant + vowel pair resolved against the kana table.
class SyllableReading {
  const SyllableReading({
    required this.kana,
    required this.consonant,
    required this.vowel,
  });

  final Kana kana;
  final String consonant;
  final String vowel;

  /// What a Spanish speaker would guess by gluing the letters: `si`, `tu`...
  String get naive => '$consonant$vowel';

  /// True when the real Hepburn reading differs from [naive]: shi, chi, tsu, fu
  /// and, with marks, zi → ji, di → ji, du → zu. It depends on what the learner
  /// picked (consonant + vowel), not on the kana that comes out: じ reached as
  /// `z` + `i` warns, while `j` never exists as a consonant button.
  bool get isIrregular => naive != kana.romaji;
}

/// Null when the table has no kana for that pair.
SyllableReading? readSyllable(
  Syllabary syllabary,
  String consonant,
  String vowel,
) {
  final kana = kanaForSyllable(syllabary, consonant, vowel);
  if (kana == null) return null;
  return SyllableReading(kana: kana, consonant: consonant, vowel: vowel);
}
