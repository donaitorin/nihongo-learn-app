import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/lesson/activities/activity_registry.dart';
import 'package:nihongo_learn_app/models/lesson.dart';
import 'package:nihongo_learn_app/models/route_step.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';

import '../support/content.dart';

void main() {
  group('Kana route', () {
    test('loads as an ordered list with unique steps', () {
      final route = loadRouteSync();
      expect(route.steps.map((s) => s.id), [
        'lesson_01',
        'practice_kana_tables',
      ]);
      expect(route.steps.map((s) => s.type), [
        StepType.lesson,
        StepType.practice,
      ]);
      expect(route.steps.first.meta, '5 min · Empezá acá');
      expect(route.steps.last.meta, isNull);
    });

    test('lets lessons and practices interleave', () {
      final route = LearningRoute.fromJson({
        'id': 'x',
        'steps': [
          for (final (i, type) in [
            'lesson',
            'practice',
            'lesson',
            'lesson',
          ].indexed)
            {
              'id': 's$i',
              'type': type,
              'title': 't',
              'subtitle': 's',
              'cta': 'c',
              'glyph': 'g',
              'target': 'lesson:l$i',
            },
        ],
      });
      expect(route.steps.map((s) => s.type.name), [
        'lesson',
        'practice',
        'lesson',
        'lesson',
      ]);
    });

    test('rejects a bad target', () {
      expect(() => StepTarget.parse('nonsense'), throwsFormatException);
    });
  });

  group('Lesson 1 script', () {
    final lesson = loadLessonSync();

    test('loads and validates', () {
      expect(lesson.beats, hasLength(7));
      expect(lesson.guide.name, 'Tomo');
    });

    test('every beat with a gate has a hint', () {
      for (final beat in lesson.beats.where((b) => b.gate != null)) {
        expect(beat.hint, isNotEmpty);
      }
    });

    test('only the last beat has no chip', () {
      for (final (i, beat) in lesson.beats.indexed) {
        expect(beat.chip == null, i == lesson.beats.length - 1, reason: '$i');
      }
    });

    test('every activity is registered', () {
      final all = [
        for (final b in lesson.beats) ...b.msgs,
        for (final b in lesson.beats) ...b.after,
      ];
      for (final m in all.whereType<ActivityMessage>()) {
        expect(activityBuilders, contains(m.activity));
      }
    });

    test('every kana id it references exists in the kana tables', () {
      final ids = <String>[];
      for (final m in [
        for (final b in lesson.beats) ...b.msgs,
      ].whereType<ActivityMessage>()) {
        final d = m.data;
        switch (m.activity) {
          case 'merge':
            ids.add(d['result']! as String);
          case 'vowels':
            ids.addAll((d['kana']! as List).cast<String>());
          case 'script_toggle':
            ids.addAll((d['row']! as List).cast<String>());
        }
      }
      expect(ids, isNotEmpty);
      for (final id in ids) {
        for (final s in Syllabary.values) {
          expect(kanaFor(s, id), isNotNull, reason: '$id in ${s.title}');
        }
      }
    });

    test('every consonant + vowel of the builder maps to a kana', () {
      final builder = [for (final b in lesson.beats) ...b.msgs]
          .whereType<ActivityMessage>()
          .firstWhere((m) => m.activity == 'syllable_builder');
      final consonants = (builder.data['consonants']! as List).cast<String>();
      final vowels = (builder.data['vowels']! as List).cast<String>();
      for (final c in consonants) {
        for (final v in vowels) {
          expect(
            kanaForSyllable(Syllabary.hiragana, c, v),
            isNotNull,
            reason: '$c$v',
          );
        }
      }
    });

    test('words are written with kana of their script', () {
      final words = [for (final b in lesson.beats) ...b.msgs]
          .whereType<ActivityMessage>()
          .firstWhere((m) => m.activity == 'word_reveal');
      // Voiced and semi-voiced kana are not in the 46-character tables yet.
      const voiced = {'が', 'ザ', 'ビ', 'ピ'};
      final missing = <String>{};
      for (final w
          in (words.data['words']! as List).cast<Map<String, Object?>>()) {
        final script = Syllabary.values.firstWhere(
          (s) => s.name == w['script'],
        );
        final chars = kanaTableFor(script).whereType<Kana>().map((k) => k.char);
        for (final ch in (w['jp']! as String).split('')) {
          if (!chars.contains(ch)) missing.add(ch);
        }
      }
      expect(missing, voiced);
    });
  });

  group('Lesson validation', () {
    Map<String, Object?> lessonWith(List<Map<String, Object?>> beats) => {
      'id': 'x',
      'number': 1,
      'title': 't',
      'guide': {'name': 'g', 'glyph': 'g'},
      'beats': beats,
    };
    const text = {'type': 'text', 'text': 'hola'};

    test('rejects a gate without a hint', () {
      expect(
        () => Lesson.fromJson(
          lessonWith([
            {
              'gate': 'merge',
              'chip': 'c',
              'msgs': [
                {'type': 'activity', 'activity': 'merge'},
              ],
            },
            {
              'msgs': [text],
            },
          ]),
        ),
        throwsFormatException,
      );
    });

    test('rejects a missing chip before the last beat', () {
      expect(
        () => Lesson.fromJson(
          lessonWith([
            {
              'msgs': [text],
            },
            {
              'msgs': [text],
            },
          ]),
        ),
        throwsFormatException,
      );
    });

    test('rejects a chip on the last beat', () {
      expect(
        () => Lesson.fromJson(
          lessonWith([
            {
              'chip': 'c',
              'msgs': [text],
            },
          ]),
        ),
        throwsFormatException,
      );
    });

    test('rejects a gate with no matching activity', () {
      expect(
        () => Lesson.fromJson(
          lessonWith([
            {
              'gate': 'quiz',
              'hint': 'h',
              'msgs': [text],
            },
          ]),
        ),
        throwsFormatException,
      );
    });
  });
}
