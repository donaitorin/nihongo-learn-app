import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/models/route_step.dart';
import 'package:nihongo_learn_app/navigation/next_step.dart';

import '../support/content.dart';

void main() {
  Map<String, Object?> step(String id, String type, String target) => {
    'id': id,
    'type': type,
    'title': 'T $id',
    'subtitle': 's',
    'cta': 'c',
    'glyph': 'g',
    'target': target,
  };

  LearningRoute route(List<Map<String, Object?>> steps) =>
      LearningRoute.fromJson({'id': 'r', 'steps': steps});

  test('a lesson followed by a lesson offers "Siguiente lección"', () {
    final next = NextStep.after(
      route([step('a', 'lesson', 'lesson:a'), step('b', 'lesson', 'lesson:b')]),
      'a',
    );
    expect(next.label, 'Siguiente lección');
    expect(next.line, 'Siguiente en tu ruta: Lección 2 · T b');
    expect(next.target, 'lesson:b');
  });

  test('a lesson followed by a practice offers "Ir a practicar"', () {
    final next = NextStep.after(
      route([
        step('a', 'lesson', 'lesson:a'),
        step('p', 'practice', 'screen:kana_menu'),
      ]),
      'a',
    );
    expect(next.label, 'Ir a practicar');
    expect(next.line, 'Siguiente en tu ruta: T p');
    expect(next.target, 'screen:kana_menu');
  });

  test('the last step has no "next" line and goes back to the route', () {
    final next = NextStep.after(
      route([
        step('p', 'practice', 'screen:kana_menu'),
        step('a', 'lesson', 'lesson:a'),
      ]),
      'a',
    );
    expect(next.label, 'Volver a la ruta');
    expect(next.line, isNull);
    expect(next.target, isNull);
  });

  test('a lesson that is not in the route also goes back to it', () {
    final next = NextStep.after(
      route([step('a', 'lesson', 'lesson:a')]),
      'missing',
    );
    expect(next.label, 'Volver a la ruta');
    expect(next.target, isNull);
  });

  test('the Kana route chains Lesson 1 → Lesson 2 → practice', () {
    final kana = loadRouteSync();
    final first = NextStep.after(kana, 'lesson_01');
    expect(first.line, 'Siguiente en tu ruta: Lección 2 · Tenten y maru');
    expect(first.label, 'Siguiente lección');
    expect(first.target, 'lesson:lesson_02');
    final second = NextStep.after(kana, 'lesson_02');
    expect(second.line, 'Siguiente en tu ruta: Práctica de kana');
    expect(second.label, 'Ir a practicar');
    expect(second.target, 'screen:kana_menu');
  });
}
