import 'dart:math';

import '../data/kana.dart';
import '../models/syllabary.dart';
import 'practice_pool.dart';
import 'practice_round.dart';
import 'practice_settings.dart';

/// Options per question: the answer plus three distractors.
const practiceOptionCount = 4;

/// Builds rounds. The [Random] is injectable so tests are deterministic.
class PracticeEngine {
  PracticeEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// A new round over the pool the settings describe.
  PracticeRound buildRound(
    Syllabary syllabary,
    PracticeMode mode,
    PracticeSettings settings,
  ) {
    final pool = practicePoolFor(syllabary, settings);
    final ordered = settings.order == PracticeOrder.seq
        ? pool
        : (List.of(pool)..shuffle(_random));
    final count = min(settings.questionCount.limit ?? pool.length, pool.length);
    return _round(syllabary, mode, settings, ordered.take(count), pool);
  }

  /// "Repasar errores": a round made only of the kana [previous] missed (all of
  /// them, shuffled). Distractors still come from the full pool.
  PracticeRound retryRound(PracticeRound previous) {
    if (previous.missed.isEmpty) {
      throw StateError('There is nothing to review.');
    }
    final pool = practicePoolFor(previous.syllabary, previous.settings);
    final answers = List.of(previous.missed)..shuffle(_random);
    return _round(
      previous.syllabary,
      previous.mode,
      previous.settings,
      answers,
      pool,
    );
  }

  PracticeRound _round(
    Syllabary syllabary,
    PracticeMode mode,
    PracticeSettings settings,
    Iterable<Kana> answers,
    List<Kana> pool,
  ) => PracticeRound(
    syllabary: syllabary,
    mode: mode,
    settings: settings,
    questions: [for (final a in answers) question(a, pool)],
  );

  /// One question about [answer] with distractors taken from [pool].
  ///
  /// Throws a [StateError] when the pool has fewer than four different sounds.
  PracticeQuestion question(Kana answer, List<Kana> pool) {
    final taken = {soundId(answer)};
    final options = <Kana>[answer];
    for (final candidate in List.of(pool)..shuffle(_random)) {
      if (options.length == practiceOptionCount) break;
      if (taken.add(soundId(candidate))) options.add(candidate);
    }
    // A release build must fail loudly too, so this is not an assert.
    if (options.length < practiceOptionCount) {
      throw StateError(
        'The pool has fewer than $practiceOptionCount different sounds.',
      );
    }
    options.shuffle(_random);
    return PracticeQuestion(
      options: List.unmodifiable(options),
      correctIndex: options.indexOf(answer),
    );
  }
}
