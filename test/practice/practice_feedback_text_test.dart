import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/practice/practice_feedback_text.dart';
import 'package:nihongo_learn_app/practice/practice_round.dart';
import 'package:nihongo_learn_app/practice/practice_settings.dart';

void main() {
  Kana k(String r) => kanaFor(Syllabary.hiragana, r)!;
  final q = PracticeQuestion(
    options: [k('ra'), k('ne'), k('me'), k('nu')],
    correctIndex: 1,
  );

  AnswerFeedbackText text(PracticeMode m, PracticeOptionKind kind, int sel) =>
      answerFeedbackText(mode: m, kind: kind, question: q, selected: sel);

  test('reading, right answer: title and line, no sub-line', () {
    final t = text(PracticeMode.reading, PracticeOptionKind.romaji, 1);
    expect(t.correct, isTrue);
    expect(t.title, '¡Bien!');
    expect(t.line, 'ね se lee «ne».');
    expect(t.sub, isNull);
  });

  test('reading, wrong answer names the chosen romaji', () {
    final t = text(PracticeMode.reading, PracticeOptionKind.romaji, 0);
    expect(t.title, 'Casi.');
    expect(t.line, 'ね se lee «ne».');
    expect(t.sub, 'Elegiste «ra».');
  });

  test('reading with audio options points at the right option', () {
    final t = text(PracticeMode.reading, PracticeOptionKind.audio, 3);
    expect(t.sub, 'La correcta era la opción 2.');
  });

  test('listening, wrong answer shows kana with its reading or romaji', () {
    final kana = text(PracticeMode.listening, PracticeOptionKind.kana, 0);
    expect(kana.line, 'Era «ne»: ね.');
    expect(kana.sub, 'Elegiste ら (ra).');
    final romaji = text(PracticeMode.listening, PracticeOptionKind.romaji, 2);
    expect(romaji.sub, 'Elegiste «me».');
  });

  test('the verdict: 90% excellent, 70% very good, else keep practicing', () {
    expect(roundVerdict(10, 10), '¡Excelente!');
    expect(roundVerdict(9, 10), '¡Excelente!');
    expect(roundVerdict(8, 10), '¡Muy bien!');
    expect(roundVerdict(7, 10), '¡Muy bien!');
    expect(roundVerdict(6, 10), '¡Seguí practicando!');
    expect(roundVerdict(0, 10), '¡Seguí practicando!');
    expect(roundVerdict(18, 20), '¡Excelente!');
    expect(roundVerdict(14, 20), '¡Muy bien!');
    expect(roundVerdict(13, 20), '¡Seguí practicando!');
  });
}
