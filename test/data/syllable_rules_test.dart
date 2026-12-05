import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/data/syllable_rules.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';

void main() {
  const vowels = ['a', 'i', 'u', 'e', 'o'];

  SyllableReading read(String c, String v) =>
      readSyllable(Syllabary.hiragana, c, v)!;

  test('detects the four irregular readings', () {
    final cases = {
      ('s', 'i'): 'shi',
      ('t', 'i'): 'chi',
      ('t', 'u'): 'tsu',
      ('h', 'u'): 'fu',
    };
    for (final entry in cases.entries) {
      final (c, v) = entry.key;
      final reading = read(c, v);
      expect(reading.isIrregular, isTrue, reason: '$c$v');
      expect(reading.naive, '$c$v');
      expect(reading.kana.romaji, entry.value);
    }
  });

  test('has no false positives in the rest of the table', () {
    const irregular = {'si', 'ti', 'tu', 'hu'};
    for (final c in ['', 'k', 's', 't', 'n', 'h', 'm', 'y', 'r']) {
      for (final v in vowels) {
        final reading = readSyllable(Syllabary.hiragana, c, v);
        if (reading == null) continue; // empty slot (yi, ye)
        expect(
          reading.isIrregular,
          irregular.contains('$c$v'),
          reason: '$c$v → ${reading.kana.romaji}',
        );
      }
    }
  });

  test('looks kana up by position, so irregulars resolve', () {
    expect(read('s', 'i').kana.char, 'し');
    expect(read('t', 'u').kana.char, 'つ');
    expect(read('h', 'u').kana.char, 'ふ');
    expect(read('', 'a').kana.char, 'あ');
    expect(readSyllable(Syllabary.katakana, 'k', 'a')!.kana.char, 'カ');
  });

  test('returns null for empty slots and unknown input', () {
    expect(readSyllable(Syllabary.hiragana, 'y', 'i'), isNull);
    expect(readSyllable(Syllabary.hiragana, 'zz', 'a'), isNull);
    expect(readSyllable(Syllabary.hiragana, 'k', 'x'), isNull);
  });

  test('kanaFor finds kana by romaji', () {
    expect(kanaFor(Syllabary.hiragana, 'shi')!.char, 'し');
    expect(kanaFor(Syllabary.katakana, 'shi')!.char, 'シ');
    expect(kanaFor(Syllabary.hiragana, 'si'), isNull);
  });

  group('marked rows', () {
    SyllableReading read(String c, String v) =>
        readSyllable(Syllabary.hiragana, c, v)!;

    test('the warning follows what was picked, not the resulting kana', () {
      expect(read('z', 'i').isIrregular, isTrue);
      expect(read('d', 'i').isIrregular, isTrue);
      expect(read('d', 'u').isIrregular, isTrue);
      expect(read('z', 'i').kana.char, 'じ');
      expect(read('d', 'i').kana.char, 'ぢ');
      expect(read('d', 'u').kana.char, 'づ');
      expect(read('z', 'i').naive, 'zi');
      expect(read('z', 'i').kana.romaji, 'ji');
    });

    test('no other marked combination is irregular', () {
      const irregular = {'zi', 'di', 'du'};
      for (final c in ['g', 'z', 'd', 'b', 'p']) {
        for (final v in ['a', 'i', 'u', 'e', 'o']) {
          expect(
            read(c, v).isIrregular,
            irregular.contains('$c$v'),
            reason: '$c$v',
          );
        }
      }
    });
  });
}
