import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/data/asset_paths.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/lesson/activities/word_reveal_activity.dart';
import 'package:nihongo_learn_app/models/lesson.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';

import '../support/content.dart';

void main() {
  for (final id in ['lesson_01', 'lesson_02']) {
    group(id, () => _lessonAudioTests(id));
  }
  test('both chat sounds are bundled and the folder is registered', () {
    for (final path in [messageSentSound, messageReceivedSound]) {
      expect(exists(path), isTrue, reason: path);
    }
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('assets/audio/ui/'),
    );
  });
}

bool exists(String assetPath) => File('assets/$assetPath').existsSync();

void _lessonAudioTests(String lessonId) {
  final lesson = loadLessonSync(lessonId);
  final activities = [
    for (final b in lesson.beats) ...[...b.msgs, ...b.after],
  ].whereType<ActivityMessage>();

  test('every word has an audio file that is bundled', () {
    final words = [
      for (final a in activities.where((a) => a.activity == 'word_reveal'))
        for (final w in a.data['words']! as List<Object?>)
          RevealWord.fromJson(w! as Map<String, Object?>),
    ];
    expect(words, hasLength(4));
    for (final w in words) {
      expect(w.audio, isNotNull, reason: '${w.jp} has no audio');
      expect(exists(w.audio!), isTrue, reason: '${w.jp} → ${w.audio}');
    }
  });

  test('the words folder is registered in pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('assets/audio/words/'),
    );
  });

  test('every kana the lesson can play has a bundled file', () {
    final romaji = <String>{};
    for (final a in activities) {
      switch (a.activity) {
        case 'vowels':
          romaji.addAll((a.data['kana']! as List).cast<String>());
        case 'syllable_builder':
          // Every consonant + vowel combination the builder can form.
          for (final c in (a.data['consonants']! as List).cast<String>()) {
            for (final v in (a.data['vowels']! as List).cast<String>()) {
              final k = kanaForSyllable(Syllabary.hiragana, c, v);
              if (k != null) romaji.add(k.romaji);
            }
          }
        case 'script_toggle':
          romaji.addAll((a.data['row']! as List).cast<String>());
        case 'stamp' || 'mark_selector':
          romaji.add(a.data['base']! as String);
        case 'mark_rows':
          for (final r in (a.data['rows']! as List).cast<Map>()) {
            romaji.add(r['base']! as String);
          }
        case 'merge':
          // The merged kana is not played yet (see the worklog proposals).
          break;
      }
    }
    expect(romaji, isNotEmpty);
    // Marked kana a stamp, row or selector can play, resolved by base + mark.
    final marked = <String>{};
    for (final a in activities) {
      final bases = switch (a.activity) {
        'stamp' || 'mark_selector' => [a.data['base']! as String],
        'mark_rows' => [
          for (final r in (a.data['rows']! as List).cast<Map>())
            r['base']! as String,
        ],
        _ => const <String>[],
      };
      for (final base in bases) {
        for (final s in Syllabary.values) {
          for (final mark in [KanaMark.tenten, KanaMark.maru]) {
            final k = kanaWithMark(s, base, mark);
            if (k != null) marked.add(k.audioPath);
          }
        }
      }
    }
    for (final path in marked) {
      expect(exists(path), isTrue, reason: path);
    }
    for (final r in romaji) {
      for (final s in Syllabary.values) {
        final k = kanaFor(s, r);
        if (k == null) continue;
        expect(exists(k.audioPath), isTrue, reason: '$r → ${k.audioPath}');
      }
    }
  });
}
