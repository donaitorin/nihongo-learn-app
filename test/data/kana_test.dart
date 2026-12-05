import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';

void main() {
  for (final entry in {
    'hiragana': hiraganaTable,
    'katakana': katakanaTable,
  }.entries) {
    group(entry.key, () {
      final table = entry.value;
      final kana = table.whereType<Kana>().toList();

      test('has 55 slots and 46 characters', () {
        expect(table, hasLength(55));
        expect(kana, hasLength(46));
      });

      test('keeps the empty slots of the ya, wa and n rows', () {
        List<String?> row(int i) => [
          for (var c = 0; c < 5; c++) table[i * 5 + c]?.romaji,
        ];
        expect(row(7), ['ya', null, 'yu', null, 'yo']);
        expect(row(9), ['wa', null, null, null, 'wo']);
        expect(row(10), ['n', null, null, null, null]);
      });

      test('uses Hepburn romaji', () {
        final romaji = kana.map((k) => k.romaji);
        expect(romaji, containsAll(['shi', 'chi', 'tsu', 'fu', 'wo']));
      });

      test('every kana maps to an existing audio file', () {
        for (final k in kana) {
          expect(
            File('assets/${k.audioPath}').existsSync(),
            isTrue,
            reason: '${k.char} → ${k.audioPath}',
          );
        }
      });
    });
  }

  test('を and ヲ reuse the お audio', () {
    Kana wo(List<Kana?> t) =>
        t.whereType<Kana>().firstWhere((k) => k.romaji == 'wo');
    expect(wo(hiraganaTable).audioPath, '$kanaAudioDir/o.mp3');
    expect(wo(katakanaTable).audioPath, '$kanaAudioDir/o.mp3');
  });

  test('semantics label reads "char, romaji"', () {
    expect(hiraganaTable.first!.semanticsLabel, 'あ, a');
  });

  group('marked kana', () {
    for (final entry in {
      'hiragana': hiraganaMarkedTable,
      'katakana': katakanaMarkedTable,
    }.entries) {
      test('${entry.key} has 25 kana in 5 rows of 5', () {
        expect(entry.value, hasLength(25));
        expect(
          [for (var r = 0; r < 5; r++) entry.value[r * 5].mark],
          [
            KanaMark.tenten,
            KanaMark.tenten,
            KanaMark.tenten,
            KanaMark.tenten,
            KanaMark.maru,
          ],
        );
      });

      test(
        '${entry.key}: every kana has a base and an existing audio file',
        () {
          for (final k in entry.value) {
            expect(k.base, isNotNull, reason: k.char);
            expect(k.mark, isNot(KanaMark.none), reason: k.char);
            expect(
              File('assets/${k.audioPath}').existsSync(),
              isTrue,
              reason: '${k.char} → ${k.audioPath}',
            );
          }
        },
      );
    }

    test('ぢ and づ share the audio of じ and ず', () {
      Kana of(String char) =>
          hiraganaMarkedTable.firstWhere((k) => k.char == char);
      expect(of('ぢ').audioPath, of('じ').audioPath);
      expect(of('づ').audioPath, of('ず').audioPath);
      expect(of('ぢ').base!.char, 'ち');
      expect(of('づ').base!.char, 'つ');
    });

    test('kanaWithMark pairs base and mark in both scripts', () {
      expect(
        kanaWithMark(Syllabary.hiragana, 'ka', KanaMark.tenten)!.char,
        'が',
      );
      expect(kanaWithMark(Syllabary.hiragana, 'ha', KanaMark.maru)!.char, 'ぱ');
      expect(
        kanaWithMark(Syllabary.katakana, 'ha', KanaMark.tenten)!.char,
        'バ',
      );
      expect(kanaWithMark(Syllabary.hiragana, 'ka', KanaMark.maru), isNull);
      expect(kanaWithMark(Syllabary.hiragana, 'ka', KanaMark.none), isNull);
    });

    test('markOfConsonant names the mark of g, z, d, b and p', () {
      expect(markOfConsonant('g'), KanaMark.tenten);
      expect(markOfConsonant('b'), KanaMark.tenten);
      expect(markOfConsonant('p'), KanaMark.maru);
      expect(markOfConsonant('k'), KanaMark.none);
    });

    test('the gojūon tables are untouched', () {
      expect(hiraganaTable.whereType<Kana>(), hasLength(46));
      expect(
        hiraganaTable.whereType<Kana>().every((k) => k.base == null),
        isTrue,
      );
    });
  });
}
