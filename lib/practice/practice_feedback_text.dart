import 'practice_round.dart';
import 'practice_settings.dart';

/// What the feedback panel says after confirming an answer.
class AnswerFeedbackText {
  const AnswerFeedbackText({
    required this.correct,
    required this.title,
    required this.line,
    this.sub,
  });

  final bool correct;

  /// "¡Bien!" or "Casi."
  final String title;
  final String line;

  /// Only when the answer was wrong.
  final String? sub;
}

/// The texts for [question] answered with option [selected], in [mode] with
/// options shown as [kind].
AnswerFeedbackText answerFeedbackText({
  required PracticeMode mode,
  required PracticeOptionKind kind,
  required PracticeQuestion question,
  required int selected,
}) {
  final answer = question.answer;
  final chosen = question.options[selected];
  final correct = selected == question.correctIndex;
  final String line;
  String? sub;
  if (mode == PracticeMode.reading) {
    line = '${answer.char} se lee «${answer.romaji}».';
    if (!correct) {
      sub = kind == PracticeOptionKind.audio
          ? 'La correcta era la opción ${question.correctIndex + 1}.'
          : 'Elegiste «${chosen.romaji}».';
    }
  } else {
    line = 'Era «${answer.romaji}»: ${answer.char}.';
    if (!correct) {
      sub =
          'Elegiste ${kind == PracticeOptionKind.kana ? '${chosen.char} (${chosen.romaji})' : '«${chosen.romaji}»'}.';
    }
  }
  return AnswerFeedbackText(
    correct: correct,
    title: correct ? '¡Bien!' : 'Casi.',
    line: line,
    sub: sub,
  );
}

/// "¡Excelente!" at 90% or more, "¡Muy bien!" at 70% or more.
String roundVerdict(int correct, int total) {
  final ratio = total == 0 ? 0 : correct / total;
  if (ratio >= 0.9) return '¡Excelente!';
  if (ratio >= 0.7) return '¡Muy bien!';
  return '¡Seguí practicando!';
}
