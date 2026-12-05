import '../data/kana.dart';
import '../models/syllabary.dart';
import 'practice_settings.dart';

/// One question: the answer and four options with four different sounds.
class PracticeQuestion {
  const PracticeQuestion({required this.options, required this.correctIndex});

  /// Four kana in the order they are shown.
  final List<Kana> options;
  final int correctIndex;

  Kana get answer => options[correctIndex];
}

/// A round in progress: the questions and the score.
///
/// Call [submit] once per question, then [advance] to move on.
class PracticeRound {
  PracticeRound({
    required this.syllabary,
    required this.mode,
    required this.settings,
    required this.questions,
  }) : assert(questions.isNotEmpty);

  final Syllabary syllabary;
  final PracticeMode mode;

  /// The settings the round was built with (its pool and option style).
  final PracticeSettings settings;
  final List<PracticeQuestion> questions;

  int _index = 0;
  int _correct = 0;
  bool _submitted = false;
  final _missed = <Kana>[];

  int get total => questions.length;

  /// Position of the current question, from 0.
  int get index => _index;

  /// Questions confirmed so far.
  int get answered => _index + (_submitted ? 1 : 0);

  int get correctCount => _correct;

  /// Whether the current question was already confirmed.
  bool get isSubmitted => _submitted;

  bool get isFinished => _submitted && _index == total - 1;

  PracticeQuestion get current => questions[_index];

  /// Kana answered wrong, in the order they were missed, without duplicates.
  List<Kana> get missed => List.unmodifiable(_missed);

  /// Confirms [optionIndex] for the current question; true when it is right.
  bool submit(int optionIndex) {
    if (_submitted) throw StateError('The question was already answered.');
    RangeError.checkValidIndex(optionIndex, current.options);
    _submitted = true;
    final right = optionIndex == current.correctIndex;
    if (right) {
      _correct++;
    } else if (!_missed.any((k) => k.char == current.answer.char)) {
      _missed.add(current.answer);
    }
    return right;
  }

  /// Moves to the next question, which must be after [submit].
  void advance() {
    if (!_submitted) throw StateError('Answer the question first.');
    if (isFinished) throw StateError('The round is over.');
    _index++;
    _submitted = false;
  }
}
