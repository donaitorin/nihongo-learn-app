import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/lesson/lesson_controller.dart';
import 'package:nihongo_learn_app/models/lesson.dart';

import '../support/content.dart';

void main() {
  final lesson = loadLessonSync();

  Future<void> wait(WidgetTester tester, int seconds) =>
      tester.pump(Duration(seconds: seconds));

  LessonController make(WidgetTester tester, {bool reduced = false}) {
    final c = LessonController(lesson, reducedMotion: reduced);
    addTearDown(c.dispose);
    return c;
  }

  testWidgets('shows typing before each guide message, with the right delays', (
    tester,
  ) async {
    final c = make(tester)..start();
    expect(c.shown, 0);
    expect(c.isTyping, isTrue);

    await tester.pump(const Duration(milliseconds: 999));
    expect(c.shown, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(c.shown, 1);
    expect(c.isTyping, isTrue);

    await wait(tester, 1);
    expect(c.shown, 2);
    expect(c.isTyping, isFalse);
  });

  testWidgets('a beat without a gate offers its chip once caught up', (
    tester,
  ) async {
    final c = make(tester)..start();
    expect(c.showChip, isFalse);
    await wait(tester, 2);
    expect(c.showChip, isTrue);
    expect(c.showHint, isFalse);
  });

  testWidgets('the user reply is appended and starts the next beat', (
    tester,
  ) async {
    final c = make(tester)..start();
    await wait(tester, 2);
    c.reply();
    expect(c.beat, 1);
    expect(c.caughtUp, isFalse);

    // User bubble after 120 ms, then text (1000 ms) and card (650 ms).
    await tester.pump(LessonTiming.reply);
    expect(c.visibleItems.last.sender, ChatSender.user);
    expect(c.visibleItems.last.text, '¿Y en japonés no es igual?');
    await tester.pump(LessonTiming.text + LessonTiming.card);
    expect(c.caughtUp, isTrue);
  });

  testWidgets('the chip never appears before the gate is satisfied', (
    tester,
  ) async {
    final c = make(tester)..start();
    await wait(tester, 2);
    c.reply();
    await wait(tester, 5);

    expect(c.caughtUp, isTrue);
    expect(c.gateDone, isFalse);
    expect(c.showChip, isFalse);
    expect(c.showHint, isTrue);

    // A reply attempt is ignored while the gate is pending.
    c.reply();
    expect(c.beat, 1);
  });

  testWidgets('after messages wait for the gate, then the chip follows', (
    tester,
  ) async {
    final c = make(tester)..start();
    await wait(tester, 2);
    c.reply();
    await wait(tester, 5);

    final afterText = (lesson.beats[1].after.single as TextMessage).text;
    bool shows() => c.visibleItems
        .map((i) => i.message)
        .whereType<TextMessage>()
        .any((m) => m.text == afterText);
    expect(shows(), isFalse);

    c.completeGate(1);
    expect(c.showChip, isFalse, reason: 'the after message is still coming');
    expect(c.isTyping, isTrue);
    expect(shows(), isFalse);

    await wait(tester, 1);
    expect(shows(), isTrue);
    expect(c.showChip, isTrue);
    expect(c.showHint, isFalse);
  });

  testWidgets('a gate of another beat does not unlock the current one', (
    tester,
  ) async {
    final c = make(tester)..start();
    await wait(tester, 2);
    c.reply();
    await wait(tester, 5);

    c.completeGate(0);
    c.completeGate(3);
    expect(c.gateDone, isFalse);
  });

  testWidgets('reduced motion shows the current beat at once but keeps gates', (
    tester,
  ) async {
    final c = make(tester, reduced: true)..start();
    expect(c.caughtUp, isTrue);
    expect(c.isTyping, isFalse);
    expect(c.showChip, isTrue);

    c.reply();
    expect(c.caughtUp, isTrue, reason: 'no waiting at all');
    expect(c.showHint, isTrue);
    expect(c.showChip, isFalse);
    final before = c.visibleItems.length;

    c.completeGate(1);
    expect(c.visibleItems.length, before + 1, reason: 'the after message');
    expect(c.showChip, isTrue);
  });

  testWidgets('progress segments: done, current and pending', (tester) async {
    final c = make(tester, reduced: true)..start();
    expect(c.segmentDone(0), isTrue);
    c.reply();
    expect(c.segmentDone(0), isTrue);
    expect(c.segmentDone(1), isFalse);
    c.completeGate(1);
    expect(c.segmentDone(1), isTrue);
    expect(c.segmentDone(2), isFalse);
  });

  testWidgets('restart goes back to the first beat', (tester) async {
    final c = make(tester, reduced: true)..start();
    c.reply();
    c.completeGate(1);
    c.restart();
    expect(c.beat, 0);
    expect(c.restarts, 1);
    expect(c.gateDone, isTrue, reason: 'beat 0 has no gate');
    expect(c.visibleItems, hasLength(2));
  });
}
