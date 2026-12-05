import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/lesson/activities/activity_registry.dart';
import 'package:nihongo_learn_app/lesson/activities/activity_scope.dart';
import 'package:nihongo_learn_app/lesson/activities/syllable_builder_activity.dart';
import 'package:nihongo_learn_app/models/lesson.dart';
import 'package:nihongo_learn_app/theme/app_colors.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';

import '../support/content.dart';
import '../support/fonts.dart';
import '../support/fake_audio_service.dart';

void main() {
  // Real fonts, so text is as wide as on a device and overflows show up.
  setUpAll(loadAppFonts);

  final lesson = loadLessonSync();

  Map<String, Object?> dataOf(String activity) => [
    for (final b in lesson.beats) ...[...b.msgs, ...b.after],
  ].whereType<ActivityMessage>().firstWhere((m) => m.activity == activity).data;

  var completions = 0;

  Future<void> pumpActivity(
    WidgetTester tester,
    String activity, {
    FakeAudioService? audio,
  }) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: activityBuilders[activity]!(
              dataOf(activity),
              ActivityScope(
                onComplete: () => completions++,
                onOpenTarget: (_) {},
                onRestart: () {},
                onPlayKana: audio == null
                    ? null
                    : (kana) => audio.play(kana.audioPath),
                onPlayAudio: audio?.play,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color? colorOfText(WidgetTester tester, String text) {
    final box = tester.widget<Container>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Container))
          .first,
    );
    return (box.decoration as BoxDecoration?)?.color;
  }

  testWidgets('merge builds its button from the data and completes on tap', (
    tester,
  ) async {
    await pumpActivity(tester, 'merge');
    expect(find.text('¿Cuántos?'), findsOneWidget);
    expect(completions, 0);

    await tester.tap(find.text('Tocá para juntar k + a'));
    await tester.pumpAndSettle();
    expect(completions, 1);
    expect(find.text('1 carácter'), findsOneWidget);
    expect(find.text('ka = か · una sílaba, un solo carácter'), findsOneWidget);
  });

  testWidgets('vowels reveal romaji, count up and complete at 5/5', (
    tester,
  ) async {
    await pumpActivity(tester, 'vowels');
    expect(find.text('0/5'), findsOneWidget);
    expect(find.text('?'), findsNWidgets(5));

    final chars = ['あ', 'い', 'う', 'え', 'お'];
    for (final (i, char) in chars.indexed) {
      await tester.tap(
        find.bySemanticsLabel('$char, tocá para ver cómo suena'),
      );
      await tester.pumpAndSettle();
      expect(find.text('${i + 1}/5'), findsOneWidget);
      expect(completions, i == 4 ? 1 : 0);
    }
    expect(find.bySemanticsLabel('あ, a'), findsOneWidget);
  });

  group('syllable builder', () {
    Future<void> build(WidgetTester tester, String c, String v) async {
      await tester.tap(find.text(c).first);
      await tester.pump();
      await tester.tap(find.text(v).first);
      await tester.pumpAndSettle();
    }

    testWidgets('warns about shi, chi, tsu and fu only', (tester) async {
      await pumpActivity(tester, 'syllable_builder');
      for (final (c, v, shown) in [
        ('s', 'i', 'shi'),
        ('t', 'i', 'chi'),
        ('t', 'u', 'tsu'),
        ('h', 'u', 'fu'),
      ]) {
        await build(tester, c, v);
        expect(
          find.text('¡Ojo! No se dice «$c$v», se dice «$shown».'),
          findsOneWidget,
        );
      }
      await build(tester, 's', 'a');
      expect(find.textContaining('¡Ojo!'), findsNothing);
      await build(tester, 'k', 'i');
      expect(find.textContaining('¡Ojo!'), findsNothing);
    });

    testWidgets('needs 3 different syllables to complete', (tester) async {
      await pumpActivity(tester, 'syllable_builder');
      await build(tester, 'k', 'a');
      await build(tester, 'k', 'a');
      await build(tester, 'k', 'a');
      expect(find.text('Armaste 1/3:'), findsOneWidget);
      expect(completions, 0);

      await build(tester, 'k', 'i');
      await build(tester, 'k', 'u');
      expect(find.text('Armaste 3/3:'), findsOneWidget);
      expect(completions, 1);
    });

    testWidgets('changing the consonant clears the result', (tester) async {
      await pumpActivity(tester, 'syllable_builder');
      await build(tester, 'k', 'a');
      expect(find.text('k + a'), findsOneWidget);
      await tester.tap(find.text('s').first);
      await tester.pump();
      expect(find.text('Acá aparece tu sílaba'), findsOneWidget);
    });
  });

  testWidgets('script toggle swaps kana, keeps romaji, completes once', (
    tester,
  ) async {
    await pumpActivity(tester, 'script_toggle');
    expect(find.text('か'), findsOneWidget);
    expect(find.text('Tocá Katakana'), findsOneWidget);

    await tester.tap(find.text('カタカナ Katakana'));
    await tester.pumpAndSettle();
    expect(find.text('カ'), findsOneWidget);
    expect(find.text('か'), findsNothing);
    expect(find.text('ka'), findsOneWidget);
    expect(find.text('Mismos sonidos, distinta forma'), findsOneWidget);
    expect(completions, 1);

    // Tapping the active segment is not a switch.
    await tester.tap(find.text('カタカナ Katakana'));
    await tester.pumpAndSettle();
    expect(completions, 1);
  });

  testWidgets('word reveal completes after the 4th card', (tester) async {
    await pumpActivity(tester, 'word_reveal');
    for (final (i, word) in ['ねこ', 'テレビ', 'ありがとう', 'ピザ'].indexed) {
      await tester.tap(find.text(word));
      await tester.pumpAndSettle();
      expect(completions, i == 3 ? 1 : 0);
    }
    expect(find.text('arigatō · gracias'), findsOneWidget);
    expect(find.text('Katakana'), findsNWidgets(2));
  });

  group('quiz', () {
    testWidgets('right answer: mint option, positive feedback', (tester) async {
      await pumpActivity(tester, 'quiz');
      await tester.tap(find.text('Katakana'));
      await tester.pumpAndSettle();
      expect(completions, 1);
      expect(find.text('¡Bien! Katakana.'), findsOneWidget);
      expect(find.text('モンテビデオ'), findsOneWidget);
      expect(find.text('mo · n · te · bi · de · o'), findsOneWidget);
      expect(colorOfText(tester, 'Katakana'), AppColors.practice);
    });

    testWidgets('wrong answer: correct stays mint, pick turns lavender', (
      tester,
    ) async {
      await pumpActivity(tester, 'quiz');
      await tester.tap(find.text('Hiragana'));
      await tester.pumpAndSettle();
      expect(completions, 1, reason: 'either answer opens the gate');
      expect(find.text('Casi: va en katakana.'), findsOneWidget);
      expect(colorOfText(tester, 'Katakana'), AppColors.practice);
      expect(colorOfText(tester, 'Hiragana'), AppColors.quizWrong);

      // The answer is final.
      await tester.tap(find.text('Katakana'));
      await tester.pumpAndSettle();
      expect(completions, 1);
      expect(find.text('Casi: va en katakana.'), findsOneWidget);
    });
  });

  testWidgets('summary shows the takeaways and both actions', (tester) async {
    await pumpActivity(tester, 'summary');
    expect(find.text('Lo que aprendiste'), findsOneWidget);
    expect(find.text('Un carácter = una sílaba entera.'), findsOneWidget);
    // No route in this harness: the lesson counts as the last step.
    expect(find.text('Volver a la ruta'), findsOneWidget);
    expect(find.textContaining('Siguiente en tu ruta'), findsNothing);
    expect(find.text('Repetir'), findsOneWidget);
  });

  group('audio', () {
    testWidgets('a vowel plays on the first tap and again on the second', (
      tester,
    ) async {
      final audio = FakeAudioService();
      await pumpActivity(tester, 'vowels', audio: audio);

      await tester.tap(find.bySemanticsLabel('あ, tocá para ver cómo suena'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/kana/a.mp3']);

      // Now revealed: the label changes, the tap must still play.
      await tester.tap(find.text('あ'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/kana/a.mp3', 'audio/kana/a.mp3']);
      expect(completions, 0);
    });

    testWidgets('every formed syllable plays, repeats included', (
      tester,
    ) async {
      final audio = FakeAudioService();
      await pumpActivity(tester, 'syllable_builder', audio: audio);

      Finder key(String t) => find.descendant(
        of: find.byType(SyllableBuilderActivity),
        matching: find.text(t),
      );
      await tester.tap(key('a'));
      await tester.tap(key('a'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/kana/ka.mp3', 'audio/kana/ka.mp3']);

      await tester.tap(key('i'));
      await tester.pumpAndSettle();
      expect(audio.played.last, 'audio/kana/ki.mp3');
    });

    testWidgets('word cards play on reveal and on every later tap', (
      tester,
    ) async {
      final audio = FakeAudioService();
      await pumpActivity(tester, 'word_reveal', audio: audio);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);

      await tester.tap(find.text('ねこ'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/words/neko.mp3']);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

      await tester.tap(find.text('ねこ'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/words/neko.mp3', 'audio/words/neko.mp3']);
      expect(completions, 0);
    });

    testWidgets('tappable tiles and cards carry the listen hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpActivity(tester, 'word_reveal', audio: FakeAudioService());
      final node = tester.getSemantics(
        find.bySemanticsLabel('ねこ, tocá para ver'),
      );
      expect(node.hint, 'Tocá para escuchar');
      handle.dispose();
    });

    testWidgets('the speaker icon is excluded from semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpActivity(tester, 'word_reveal', audio: FakeAudioService());
      await tester.tap(find.text('ねこ'));
      await tester.pumpAndSettle();
      expect(
        find.ancestor(
          of: find.byIcon(Icons.volume_up_rounded),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      handle.dispose();
    });
  });
}
