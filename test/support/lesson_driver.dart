import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/lesson/activities/syllable_builder_activity.dart';

/// Taps what the user would tap to finish Lesson 1, up to the summary card.
/// Expects animations to be disabled, so everything appears at once.
extension LessonDriver on WidgetTester {
  Future<void> tapVisible(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> reply(String chip) async {
    // The chip lives in the footer; the same text becomes a bubble afterwards.
    await tap(find.text(chip));
    await pumpAndSettle();
  }

  Finder inBuilder(String text) => find.descendant(
    of: find.byType(SyllableBuilderActivity),
    matching: find.text(text),
  );

  Future<void> playLesson1() async {
    await reply('¿Y en japonés no es igual?');

    await tapVisible(find.text('Tocá para juntar k + a'));
    await reply('¿Y cómo se arman esas sílabas?');

    for (final char in ['あ', 'い', 'う', 'え', 'お']) {
      await tapVisible(
        find.bySemanticsLabel('$char, tocá para ver cómo suena'),
      );
    }
    await reply('¿Y las consonantes?');

    for (final v in ['a', 'i', 'u']) {
      await tapVisible(inBuilder(v));
    }
    await reply('¿Hay un solo silabario?');

    await tapVisible(find.text('カタカナ Katakana'));
    await reply('¿Y cuándo uso cada uno?');

    for (final word in ['ねこ', 'テレビ', 'ありがとう', 'ピザ']) {
      await tapVisible(find.text(word));
    }
    await reply('¡Probame!');

    await tapVisible(find.text('Hiragana').last);
  }

  /// Plays Lesson 2 up to its summary card.
  Future<void> playLesson2() async {
    await reply('¿Qué marquitas?');

    await tapVisible(find.text('Tocá para agregar ゛'));
    await reply('¿Funciona con otros kana?');

    for (final base in ['か', 'さ', 'た', 'は']) {
      await tapVisible(
        find.bySemanticsLabel('$base, tocá para ponerle tenten'),
      );
    }
    await reply('¿Y la otra marquita?');

    await tapVisible(find.text('Tenten ゛'));
    await tapVisible(find.text('Maru ゜'));
    await reply('¿Hay alguna que se lea raro?');

    for (final v in ['a', 'i', 'u']) {
      await tapVisible(inBuilder(v));
    }
    await reply('¿En katakana también?');

    await tapVisible(find.text('カタカナ Katakana'));
    await reply('¡Quiero ver palabras!');

    for (final word in ['ごはん', 'かぜ', 'ぶた', 'パン']) {
      await tapVisible(find.text(word));
    }
    await reply('¡Probame!');

    await tapVisible(find.text('Maru'));
  }
}
