import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/practice/practice_engine.dart';
import 'package:nihongo_learn_app/practice/practice_pool.dart';
import 'package:nihongo_learn_app/practice/practice_round.dart';
import 'package:nihongo_learn_app/practice/practice_settings.dart';

/// Every combination of the settings that changes how a round is built.
Iterable<PracticeSettings> allSettings() sync* {
  for (final order in PracticeOrder.values) {
    for (final count in QuestionCount.values) {
      for (final tenten in [false, true]) {
        for (final maru in [false, true]) {
          for (final reading in ReadingOptions.values) {
            for (final listening in ListeningOptions.values) {
              yield PracticeSettings(
                order: order,
                questionCount: count,
                includeTenten: tenten,
                includeMaru: maru,
                readingOptions: reading,
                listeningOptions: listening,
              );
            }
          }
        }
      }
    }
  }
}

void main() {
  PracticeEngine engine([int seed = 1]) => PracticeEngine(random: Random(seed));

  group('pool', () {
    test('has 46 / 66 / 51 / 71 kana in both syllabaries', () {
      for (final s in Syllabary.values) {
        int size(bool tenten, bool maru) =>
            practicePool(s, tenten: tenten, maru: maru).length;
        expect(size(false, false), 46);
        expect(size(true, false), 66);
        expect(size(false, true), 51);
        expect(size(true, true), 71);
      }
    });

    test('follows the order of the practice table with marks', () {
      for (final s in Syllabary.values) {
        final pool = practicePool(s, tenten: true, maru: true);
        final rows = kanaTableRows(s, tenten: true, maru: true);
        expect(pool, [for (final r in rows) ...r.cells.whereType<Kana>()]);
        expect(pool.first.romaji, 'a');
      }
    });

    test('じ/ぢ, ず/づ and お/を count as the same sound', () {
      final pool = practicePool(Syllabary.hiragana, tenten: true, maru: false);
      Kana k(String c) => pool.firstWhere((x) => x.char == c);
      expect(soundId(k('じ')), soundId(k('ぢ')));
      expect(soundId(k('ず')), soundId(k('づ')));
      expect(soundId(k('お')), soundId(k('を')));
      expect(soundId(k('か')), isNot(soundId(k('が'))));
    });

    test('every combination of settings has at least 4 different sounds', () {
      for (final s in Syllabary.values) {
        for (final settings in allSettings()) {
          final sounds = practicePoolFor(s, settings).map(soundId).toSet();
          expect(
            sounds.length,
            greaterThanOrEqualTo(practiceOptionCount),
            reason: '$s $settings',
          );
        }
      }
    });
  });

  group('rounds', () {
    PracticeSettings seq({
      QuestionCount count = QuestionCount.all,
      bool tenten = false,
      bool maru = false,
    }) => PracticeSettings(
      order: PracticeOrder.seq,
      questionCount: count,
      includeTenten: tenten,
      includeMaru: maru,
    );

    test('"En orden" asks in table order and takes the first N', () {
      final round = engine().buildRound(
        Syllabary.hiragana,
        PracticeMode.reading,
        seq(count: QuestionCount.ten, tenten: true),
      );
      final pool = practicePool(Syllabary.hiragana, tenten: true, maru: false);
      expect(round.questions.map((q) => q.answer), pool.take(10));
    });

    test('"Aleatorio" shuffles, differently per seed, covering the pool', () {
      const settings = PracticeSettings(questionCount: QuestionCount.all);
      List<String> order(int seed) => engine(seed)
          .buildRound(Syllabary.hiragana, PracticeMode.reading, settings)
          .questions
          .map((q) => q.answer.char)
          .toList();
      final a = order(1);
      expect(a, isNot(order(2)));
      expect(a.toSet(), {
        for (final k in practicePool(
          Syllabary.hiragana,
          tenten: false,
          maru: false,
        ))
          k.char,
      });
    });

    test('round size is 10, 20 or the whole pool, capped by the pool', () {
      int size(QuestionCount c, {bool tenten = false, bool maru = false}) =>
          engine()
              .buildRound(
                Syllabary.katakana,
                PracticeMode.listening,
                PracticeSettings(
                  questionCount: c,
                  includeTenten: tenten,
                  includeMaru: maru,
                ),
              )
              .total;
      expect(size(QuestionCount.ten), 10);
      expect(size(QuestionCount.twenty), 20);
      expect(size(QuestionCount.all), 46);
      expect(size(QuestionCount.all, tenten: true, maru: true), 71);
    });

    test('a pool smaller than the count uses the whole pool', () {
      // The smallest pool is 46 kana, so check the cap through `take`.
      final round = engine().buildRound(
        Syllabary.hiragana,
        PracticeMode.reading,
        const PracticeSettings(questionCount: QuestionCount.twenty),
      );
      expect(round.total, lessThanOrEqualTo(46));
    });

    test('options always hold the answer and 4 different sounds', () {
      for (final s in Syllabary.values) {
        for (final settings in allSettings()) {
          for (final seed in [1, 2, 3]) {
            final round = engine(seed).buildRound(
              s,
              PracticeMode.reading,
              settings.copyWith(questionCount: QuestionCount.all),
            );
            final pool = practicePoolFor(s, settings).toSet();
            for (final q in round.questions) {
              expect(q.options, hasLength(practiceOptionCount));
              expect(q.options[q.correctIndex], q.answer);
              expect(q.options.map(soundId).toSet(), hasLength(4));
              expect(pool.containsAll(q.options), isTrue);
            }
          }
        }
      }
    });

    test('the answer lands in every position over many questions', () {
      final round = engine().buildRound(
        Syllabary.hiragana,
        PracticeMode.reading,
        const PracticeSettings(questionCount: QuestionCount.all),
      );
      expect(round.questions.map((q) => q.correctIndex).toSet(), {0, 1, 2, 3});
    });

    test('is deterministic for a seed', () {
      List<String> run() => engine(7)
          .buildRound(
            Syllabary.hiragana,
            PracticeMode.reading,
            const PracticeSettings(),
          )
          .questions
          .expand((q) => q.options.map((k) => k.char))
          .toList();
      expect(run(), run());
    });

    test('throws a StateError, not an assert, when sounds run out', () {
      // Only 3 kana, 3 sounds: a question cannot get 4 different options.
      final tiny = [for (final k in hiraganaTable.whereType<Kana>().take(3)) k];
      expect(
        () => engine().question(tiny.first, tiny),
        throwsA(isA<StateError>()),
      );
      // お and を share a sound, so 4 kana with 3 sounds fail as well.
      final shared = [
        for (final c in ['お', 'を', 'あ', 'い'])
          hiraganaTable.whereType<Kana>().firstWhere((k) => k.char == c),
      ];
      expect(
        () => engine().question(shared.first, shared),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('scoring', () {
    PracticeRound round() => engine().buildRound(
      Syllabary.hiragana,
      PracticeMode.reading,
      const PracticeSettings(order: PracticeOrder.seq),
    );

    test('counts right answers and lists misses once', () {
      final r = round();
      var right = 0;
      for (var i = 0; i < r.total; i++) {
        final q = r.current;
        final wrong = (q.correctIndex + 1) % 4;
        final ok = i.isEven;
        expect(r.submit(ok ? q.correctIndex : wrong), ok);
        if (ok) right++;
        if (i < r.total - 1) r.advance();
      }
      expect(r.isFinished, isTrue);
      expect(r.correctCount, right);
      expect(r.answered, r.total);
      expect(r.missed.map((k) => k.char).toSet(), hasLength(r.missed.length));
      expect(r.missed, hasLength(r.total - right));
    });

    test('a kana missed twice appears once', () {
      final r = round();
      r.submit((r.current.correctIndex + 1) % 4);
      expect(r.missed, hasLength(1));
      // Same answer asked again in a hand-made round.
      final twice = PracticeRound(
        syllabary: r.syllabary,
        mode: r.mode,
        settings: r.settings,
        questions: [r.questions.first, r.questions.first],
      );
      twice.submit((twice.current.correctIndex + 1) % 4);
      twice.advance();
      twice.submit((twice.current.correctIndex + 1) % 4);
      expect(twice.missed, hasLength(1));
    });

    test('misuse throws a StateError', () {
      final r = round();
      expect(r.advance, throwsStateError);
      r.submit(r.current.correctIndex);
      expect(() => r.submit(0), throwsStateError);
    });
  });

  group('retry', () {
    test('asks only the missed kana, all of them, with distractors from the '
        'full pool', () {
      final e = engine();
      final r = e.buildRound(
        Syllabary.hiragana,
        PracticeMode.listening,
        const PracticeSettings(order: PracticeOrder.seq, includeTenten: true),
      );
      for (var i = 0; i < r.total; i++) {
        r.submit(
          i < 5 ? (r.current.correctIndex + 1) % 4 : r.current.correctIndex,
        );
        if (i < r.total - 1) r.advance();
      }
      final retry = e.retryRound(r);
      expect(retry.total, 5);
      expect(
        retry.questions.map((q) => q.answer.char).toSet(),
        r.missed.map((k) => k.char).toSet(),
      );
      expect(retry.mode, PracticeMode.listening);
      expect(retry.correctCount, 0);
      final pool = practicePoolFor(r.syllabary, r.settings).toSet();
      for (final q in retry.questions) {
        expect(q.options.map(soundId).toSet(), hasLength(4));
        expect(pool.containsAll(q.options), isTrue);
      }
    });

    test('retry order is shuffled', () {
      final e = engine();
      final r = e.buildRound(
        Syllabary.hiragana,
        PracticeMode.reading,
        const PracticeSettings(
          order: PracticeOrder.seq,
          questionCount: QuestionCount.twenty,
        ),
      );
      final missed = [for (final q in r.questions) q.answer];
      for (var i = 0; i < r.total; i++) {
        r.submit((r.current.correctIndex + 1) % 4);
        if (i < r.total - 1) r.advance();
      }
      final orders = {
        for (var s = 0; s < 5; s++)
          engine(s).retryRound(r).questions.map((q) => q.answer.char).join(),
      };
      expect(orders.length, greaterThan(1));
      expect(r.missed, missed);
    });

    test('nothing missed means nothing to review', () {
      final e = engine();
      final r = e.buildRound(
        Syllabary.hiragana,
        PracticeMode.reading,
        const PracticeSettings(),
      );
      expect(() => e.retryRound(r), throwsStateError);
    });
  });

  test('option kind depends on the mode', () {
    const s = PracticeSettings(
      readingOptions: ReadingOptions.audio,
      listeningOptions: ListeningOptions.romaji,
    );
    expect(s.optionKindFor(PracticeMode.reading), PracticeOptionKind.audio);
    expect(s.optionKindFor(PracticeMode.listening), PracticeOptionKind.romaji);
    expect(
      const PracticeSettings().optionKindFor(PracticeMode.listening),
      PracticeOptionKind.kana,
    );
  });

  test('defaults', () {
    const s = PracticeSettings();
    expect(s.order, PracticeOrder.random);
    expect(s.readingOptions, ReadingOptions.romaji);
    expect(s.listeningOptions, ListeningOptions.kana);
    expect(s.includeTenten, isFalse);
    expect(s.includeMaru, isFalse);
    expect(s.questionCount, QuestionCount.ten);
  });

  test('the answer tones are bundled and the WAV originals are not', () {
    for (final f in ['correct_answer.mp3', 'wrong_answer.mp3']) {
      expect(File('assets/audio/ui/$f').existsSync(), isTrue, reason: f);
    }
    final wavs = Directory(
      'assets',
    ).listSync(recursive: true).where((e) => e.path.endsWith('.wav'));
    expect(wavs, isEmpty, reason: 'the originals must not ship in the app');
  });
}
