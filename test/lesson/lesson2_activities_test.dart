import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/lesson/activities/activity_registry.dart';
import 'package:nihongo_learn_app/lesson/activities/activity_scope.dart';
import 'package:nihongo_learn_app/models/lesson.dart';
import 'package:nihongo_learn_app/theme/app_colors.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';

import '../support/content.dart';
import '../support/fake_audio_service.dart';
import '../support/fonts.dart';
import '../support/lesson_driver.dart';

void main() {
  setUpAll(loadAppFonts);

  final lesson = loadLessonSync('lesson_02');

  Map<String, Object?> dataOf(String activity) => [
    for (final b in lesson.beats) ...[...b.msgs, ...b.after],
  ].whereType<ActivityMessage>().firstWhere((m) => m.activity == activity).data;

  var completions = 0;
  late FakeAudioService audio;

  Future<void> pump(
    WidgetTester tester,
    String activity, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    completions = 0;
    audio = FakeAudioService();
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
                onPlayKana: (kana) => audio.play(kana.audioPath),
                onPlayAudio: audio.play,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color? fillBehind(WidgetTester tester, Finder text) {
    final box = tester.widget<Container>(
      find.ancestor(of: text, matching: find.byType(Container)).first,
    );
    return (box.decoration as BoxDecoration?)?.color;
  }

  group('stamp', () {
    testWidgets('shows か, stamps on tap, plays が and completes', (
      tester,
    ) async {
      await pump(tester, 'stamp');
      expect(find.bySemanticsLabel('か, ka'), findsOneWidget);
      expect(completions, 0);

      await tester.tap(find.bySemanticsLabel('Tocá para agregar ゛'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('が, ga'), findsOneWidget);
      expect(find.text('か + ゛ = が · ka → ga'), findsOneWidget);
      expect(find.text('Tocá para agregar ゛'), findsNothing);
      expect(audio.played, ['audio/kana/ga.mp3']);
      expect(completions, 1);
    });

    testWidgets('result tile takes the tenten color', (tester) async {
      await pump(tester, 'stamp');
      await tester.tap(find.text('Tocá para agregar ゛'));
      await tester.pumpAndSettle();
      expect(fillBehind(tester, find.text('が')), AppColors.tenten);
    });
  });

  group('mark rows', () {
    testWidgets('each row reveals its result, counts and plays', (
      tester,
    ) async {
      await pump(tester, 'mark_rows');
      expect(find.text('0/4'), findsOneWidget);
      expect(find.text('?'), findsNWidgets(4));

      await tester.tap(find.bySemanticsLabel('か, tocá para ponerle tenten'));
      await tester.pumpAndSettle();
      expect(find.text('1/4'), findsOneWidget);
      expect(find.text('k → g'), findsOneWidget);
      expect(find.text('が'), findsOneWidget);
      expect(audio.played, ['audio/kana/ga.mp3']);
      expect(completions, 0);
      expect(find.bySemanticsLabel('か con tenten es が, k → g'), findsOneWidget);
    });

    testWidgets('tapping a revealed row plays it again, without completing', (
      tester,
    ) async {
      await pump(tester, 'mark_rows');
      await tester.tap(find.text('か'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('が'));
      await tester.pumpAndSettle();
      expect(audio.played, ['audio/kana/ga.mp3', 'audio/kana/ga.mp3']);
      expect(find.text('1/4'), findsOneWidget);
    });

    testWidgets('completes when all 4 rows are revealed, with h → b', (
      tester,
    ) async {
      await pump(tester, 'mark_rows');
      for (final base in ['か', 'さ', 'た', 'は']) {
        await tester.tap(find.text(base));
        await tester.pumpAndSettle();
      }
      expect(completions, 1);
      expect(find.text('4/4'), findsOneWidget);
      expect(find.text('h → b'), findsOneWidget);
      expect(find.text('ば'), findsOneWidget);
    });

    testWidgets('revealed rows announce the listen hint', (tester) async {
      await pump(tester, 'mark_rows');
      await tester.tap(find.text('か'));
      await tester.pumpAndSettle();
      final node = tester.getSemantics(
        find.bySemanticsLabel('か con tenten es が, k → g'),
      );
      expect(node.hint, 'Tocá para escuchar');
    });
  });

  group('mark selector', () {
    testWidgets('starts on は white, with the prompt caption', (tester) async {
      await pump(tester, 'mark_selector');
      expect(find.bySemanticsLabel('は, ha'), findsOneWidget);
      expect(find.text('Probá las dos marcas'), findsOneWidget);
      expect(fillBehind(tester, find.text('は')), AppColors.white);
    });

    testWidgets('plays on every option tap, colors the tile, gates on both', (
      tester,
    ) async {
      await pump(tester, 'mark_selector');

      await tester.tap(find.text('Tenten ゛'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('ば, ba'), findsOneWidget);
      expect(fillBehind(tester, find.text('ば')), AppColors.tenten);
      expect(completions, 0);
      expect(find.text('Probá las dos marcas'), findsOneWidget);

      await tester.tap(find.text('Maru ゜'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('ぱ, pa'), findsOneWidget);
      expect(fillBehind(tester, find.text('ぱ')), AppColors.maru);
      expect(completions, 1);
      expect(find.text('は ha · ば ba · ぱ pa'), findsOneWidget);

      await tester.tap(find.text('Sin marca'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sin marca'));
      await tester.pumpAndSettle();
      expect(audio.played, [
        'audio/kana/ba.mp3',
        'audio/kana/pa.mp3',
        'audio/kana/ha.mp3',
        'audio/kana/ha.mp3',
      ]);
      expect(completions, 1);
    });

    testWidgets('the same mark twice is not both marks', (tester) async {
      await pump(tester, 'mark_selector');
      await tester.tap(find.text('Tenten ゛'));
      await tester.tap(find.text('Tenten ゛'));
      await tester.pumpAndSettle();
      expect(completions, 0);
    });
  });

  group('syllable builder with marks', () {
    Future<void> build(WidgetTester tester, String c, String v) async {
      await tester.tapVisible(tester.inBuilder(c));
      await tester.tapVisible(tester.inBuilder(v));
    }

    testWidgets('z + i warns that «zi» is read «ji»', (tester) async {
      await pump(tester, 'syllable_builder');
      await build(tester, 'z', 'i');
      expect(find.text('¡Ojo! No se dice «zi», se dice «ji».'), findsOneWidget);
      expect(find.text('し + ゛'), findsOneWidget);
    });

    testWidgets('d + i and d + u use their own messages', (tester) async {
      await pump(tester, 'syllable_builder');
      await build(tester, 'd', 'i');
      expect(find.text('¡Ojo! ぢ se lee «ji», igual que じ.'), findsOneWidget);
      expect(find.text('ち + ゛'), findsOneWidget);
      await build(tester, 'd', 'u');
      expect(find.text('¡Ojo! づ se lee «zu», igual que ず.'), findsOneWidget);
      expect(find.textContaining('ぢ se lee'), findsNothing);
    });

    testWidgets('no other marked combination warns', (tester) async {
      await pump(tester, 'syllable_builder');
      const warn = {'zi', 'di', 'du'};
      for (final c in ['g', 'z', 'd', 'b', 'p']) {
        for (final v in ['a', 'i', 'u', 'e', 'o']) {
          if (warn.contains('$c$v')) continue;
          await build(tester, c, v);
          expect(find.textContaining('¡Ojo!'), findsNothing, reason: '$c$v');
        }
      }
    });

    testWidgets('consonant buttons show their mark and use its color', (
      tester,
    ) async {
      await pump(tester, 'syllable_builder');
      expect(find.text('゛'), findsNWidgets(4));
      expect(find.text('゜'), findsOneWidget);
      expect(find.bySemanticsLabel('g, Tenten'), findsOneWidget);
      expect(find.bySemanticsLabel('p, Maru'), findsOneWidget);

      expect(fillBehind(tester, find.text('g')), AppColors.tenten);
      await tester.tap(find.text('p'));
      await tester.pumpAndSettle();
      expect(fillBehind(tester, find.text('p')), AppColors.maru);
      expect(fillBehind(tester, find.text('g')), AppColors.white);
    });

    testWidgets('the result tile uses the mark color and plays', (
      tester,
    ) async {
      await pump(tester, 'syllable_builder');
      await build(tester, 'p', 'a');
      expect(fillBehind(tester, find.text('ぱ')), AppColors.maru);
      expect(find.text('は + ゜'), findsOneWidget);
      expect(audio.played, ['audio/kana/pa.mp3']);
    });

    testWidgets('plays every syllable, repeats included, and needs 3', (
      tester,
    ) async {
      await pump(tester, 'syllable_builder');
      await build(tester, 'g', 'a');
      await build(tester, 'g', 'a');
      await build(tester, 'g', 'i');
      expect(audio.played, [
        'audio/kana/ga.mp3',
        'audio/kana/ga.mp3',
        'audio/kana/gi.mp3',
      ]);
      expect(completions, 0);
      await build(tester, 'b', 'a');
      expect(completions, 1);
    });

    testWidgets('fits at 1.3x text with the warning showing', (tester) async {
      await pump(tester, 'syllable_builder', textScale: 1.3);
      await build(tester, 'd', 'i');
      expect(tester.takeException(), isNull);
    });
  });

  group('script toggle with the g row', () {
    testWidgets('swaps が…ご for ガ…ゴ and changes the caption', (tester) async {
      await pump(tester, 'script_toggle');
      expect(find.text('が'), findsOneWidget);
      expect(find.text('Tocá Katakana'), findsOneWidget);

      await tester.tap(find.text('カタカナ Katakana'));
      await tester.pumpAndSettle();
      for (final k in ['ガ', 'ギ', 'グ', 'ゲ', 'ゴ']) {
        expect(find.text(k), findsOneWidget);
      }
      expect(find.text('ga'), findsOneWidget);
      expect(
        find.text('Las marcas funcionan igual en los dos'),
        findsOneWidget,
      );
      expect(completions, 1);
    });

    testWidgets('the segmented control marks the selected option', (
      tester,
    ) async {
      await pump(tester, 'script_toggle');
      expect(
        tester.getSemantics(find.bySemanticsLabel('ひらがな Hiragana')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('カタカナ Katakana')),
        isSemantics(isSelected: false, isButton: true),
      );
    });
  });

  group('word reveal with marks', () {
    testWidgets('shows the mark note and plays the word', (tester) async {
      await pump(tester, 'word_reveal');
      expect(find.text('ご = こ + ゛'), findsNothing);

      await tester.tap(find.text('ごはん'));
      await tester.pumpAndSettle();
      expect(find.text('ご = こ + ゛'), findsOneWidget);
      expect(find.text('gohan · comida'), findsOneWidget);
      expect(audio.played, ['audio/words/gohan.mp3']);

      await tester.tap(find.text('ごはん'));
      await tester.pumpAndSettle();
      expect(audio.played, hasLength(2));
      expect(completions, 0);
    });

    testWidgets('semantics include the mark and the listen hint', (
      tester,
    ) async {
      await pump(tester, 'word_reveal');
      await tester.tap(find.text('パン'));
      await tester.pumpAndSettle();
      final node = tester.getSemantics(
        find.bySemanticsLabel('パン, pan, pan, Katakana, パ = ハ + ゜'),
      );
      expect(node.hint, 'Tocá para escuchar');
    });

    testWidgets('completes after the 4 words', (tester) async {
      await pump(tester, 'word_reveal');
      for (final w in ['ごはん', 'かぜ', 'ぶた', 'パン']) {
        await tester.tap(find.text(w));
        await tester.pumpAndSettle();
      }
      expect(completions, 1);
      expect(audio.played, [
        'audio/words/gohan.mp3',
        'audio/words/kaze.mp3',
        'audio/words/buta.mp3',
        'audio/words/pan.mp3',
      ]);
    });
  });

  group('quiz with glyph options', () {
    testWidgets('shows the glyphs and the feedback from the data', (
      tester,
    ) async {
      await pump(tester, 'quiz');
      expect(find.text('゛'), findsOneWidget);
      expect(find.text('゜'), findsOneWidget);
      expect(find.text('ひ + ゜ = ぴ'), findsNothing);

      await tester.tap(find.text('Maru'));
      await tester.pumpAndSettle();
      expect(find.text('¡Bien! Lleva maru.'), findsOneWidget);
      expect(find.text('ひ + ゜ = ぴ'), findsOneWidget);
      expect(
        find.text('Se lee «pi». Con tenten sería び (bi).'),
        findsOneWidget,
      );
      expect(completions, 1);
    });

    testWidgets('a wrong answer still completes and gives the second title', (
      tester,
    ) async {
      await pump(tester, 'quiz');
      await tester.tap(find.text('Tenten'));
      await tester.pumpAndSettle();
      expect(find.text('Casi: lleva maru.'), findsOneWidget);
      expect(completions, 1);
    });
  });

  group('every new activity fits at 1.3x text', () {
    for (final a in ['stamp', 'mark_rows', 'mark_selector', 'word_reveal']) {
      testWidgets(a, (tester) async {
        await pump(tester, a, textScale: 1.3);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
