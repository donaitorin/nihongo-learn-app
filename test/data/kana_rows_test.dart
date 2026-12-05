import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';

void main() {
  // (mark, romaji of the first kana) of every row, in display order.
  const base = [
    (KanaMark.none, 'a'),
    (KanaMark.none, 'ka'),
    (KanaMark.none, 'sa'),
    (KanaMark.none, 'ta'),
    (KanaMark.none, 'na'),
    (KanaMark.none, 'ha'),
    (KanaMark.none, 'ma'),
    (KanaMark.none, 'ya'),
    (KanaMark.none, 'ra'),
    (KanaMark.none, 'wa'),
    (KanaMark.none, 'n'),
  ];
  const ga = (KanaMark.tenten, 'ga');
  const za = (KanaMark.tenten, 'za');
  const da = (KanaMark.tenten, 'da');
  const ba = (KanaMark.tenten, 'ba');
  const pa = (KanaMark.maru, 'pa');

  final cases = {
    'off': (false, false, 46, [...base]),
    'tenten': (
      true,
      false,
      66,
      [
        base[0], base[1], ga, base[2], za, base[3], da, //
        base[4], base[5], ba, base[6], base[7], base[8], base[9], base[10],
      ],
    ),
    'maru': (
      false,
      true,
      51,
      [
        base[0], base[1], base[2], base[3], base[4], base[5], pa, //
        base[6], base[7], base[8], base[9], base[10],
      ],
    ),
    'both': (
      true,
      true,
      71,
      [
        base[0], base[1], ga, base[2], za, base[3], da, base[4], //
        base[5], ba, pa, base[6], base[7], base[8], base[9], base[10],
      ],
    ),
  };

  for (final syllabary in Syllabary.values) {
    for (final entry in cases.entries) {
      final (tenten, maru, count, order) = entry.value;
      group('${syllabary.title} with ${entry.key}', () {
        final rows = kanaTableRows(syllabary, tenten: tenten, maru: maru);

        test('has the rows in order', () {
          expect([
            for (final r in rows) (r.mark, r.cells.first!.romaji),
          ], order);
        });

        test('has $count characters', () {
          expect(kanaRowsCount(rows), count);
        });

        test('every cell has an existing audio file', () {
          for (final row in rows) {
            expect(row.cells, hasLength(kanaTableColumns));
            for (final k in row.cells.whereType<Kana>()) {
              expect(
                File('assets/${k.audioPath}').existsSync(),
                isTrue,
                reason: '${k.char} → ${k.audioPath}',
              );
            }
          }
        });
      });
    }

    test('${syllabary.title} with no marks is exactly the gojūon table', () {
      final rows = kanaTableRows(syllabary);
      expect([for (final r in rows) ...r.cells], kanaTableFor(syllabary));
    });

    test('${syllabary.title} marked rows hold only kana with their mark', () {
      for (final row in kanaTableRows(syllabary, tenten: true, maru: true)) {
        for (final k in row.cells.whereType<Kana>()) {
          expect(k.mark, row.mark, reason: k.char);
        }
      }
    });
  }

  test('samples come from the marked table', () {
    expect(kanaMarkSample(Syllabary.hiragana, KanaMark.tenten), 'が ざ だ ば');
    expect(kanaMarkSample(Syllabary.hiragana, KanaMark.maru), 'ぱ ぴ ぷ ぺ ぽ');
    expect(kanaMarkSample(Syllabary.katakana, KanaMark.tenten), 'ガ ザ ダ バ');
    expect(kanaMarkSample(Syllabary.katakana, KanaMark.maru), 'パ ピ プ ペ ポ');
  });
}
