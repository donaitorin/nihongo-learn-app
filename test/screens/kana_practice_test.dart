import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/app.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/practice/practice_engine.dart';
import 'package:nihongo_learn_app/practice/practice_settings.dart';
import 'package:nihongo_learn_app/practice/practice_settings_store.dart';
import 'package:nihongo_learn_app/screens/kana_practice_screen.dart';
import 'package:nihongo_learn_app/screens/kana_table_screen.dart';
import 'package:nihongo_learn_app/theme/app_colors.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';
import 'package:nihongo_learn_app/widgets/practice/feedback_panel.dart';
import 'package:nihongo_learn_app/widgets/practice/option_tile.dart';
import 'package:nihongo_learn_app/widgets/practice/prompt_card.dart';

import '../support/content.dart';
import '../support/fake_audio_service.dart';
import '../support/fake_ui_sound_service.dart';
import '../support/fonts.dart';
import '../support/lesson_driver.dart';
import '../support/slow_audio_service.dart';

const _delay = Duration(milliseconds: 500);
const _autoplay = Duration(milliseconds: 700);

class _Rig {
  _Rig(this.audio, this.ui, this.log, this.store, this.size);
  final FakeAudioService audio;
  final FakeUiSoundService ui;
  final List<String> log;
  final PracticeSettingsStore store;
  final Size size;
}

void main() {
  setUpAll(loadAppFonts);

  Future<_Rig> open(
    WidgetTester tester, {
    PracticeMode mode = PracticeMode.reading,
    Syllabary syllabary = Syllabary.hiragana,
    PracticeSettings settings = const PracticeSettings(),
    int seed = 3,
    double width = 390,
    double scale = 1,
    bool animations = false,
    double inset = 0,
    FakeAudioService Function(List<String> log)? audioFor,
    bool settle = true,
  }) async {
    tester.view.physicalSize = Size(width, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.viewPadding = FakeViewPadding(bottom: inset * 3);
    tester.view.padding = FakeViewPadding(bottom: inset * 3);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: !animations);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final log = <String>[];
    final audio = audioFor?.call(log) ?? FakeAudioService(log: log);
    final ui = FakeUiSoundService(log: log);
    final store = PracticeSettingsStore(settings);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => KanaPracticeScreen(
                      syllabary: syllabary,
                      mode: mode,
                      audioService: audio,
                      uiSoundService: ui,
                      settings: store,
                      engine: PracticeEngine(random: Random(seed)),
                    ),
                  ),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    if (!settle) {
      // Timing tests: the screen's timers start at its first frame, so do not
      // let settling the route transition use up part of the wait.
      await tester.pump();
      await tester.pump();
    } else if (audioFor == null) {
      await tester.pumpAndSettle();
    } else {
      // A sound that never ends keeps the play button pulsing: no settling.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
    log.clear();
    return _Rig(audio, ui, log, store, Size(width, 844));
  }

  // The first prompt autoplays after a delay; this helper waits it out.
  Future<_Rig> openListening(
    WidgetTester tester, {
    PracticeSettings settings = const PracticeSettings(),
    bool animations = false,
  }) async {
    final rig = await open(
      tester,
      mode: PracticeMode.listening,
      settings: settings,
      animations: animations,
    );
    // Let the autoplay of the first question go by, then start from a clean log.
    await tester.pump(_autoplay);
    rig.log.clear();
    return rig;
  }

  PromptCard prompt(WidgetTester tester) =>
      tester.widget<PromptCard>(find.byType(PromptCard));
  List<PracticeOptionTile> tiles(WidgetTester tester) => tester
      .widgetList<PracticeOptionTile>(find.byType(PracticeOptionTile))
      .toList();
  int correctIndex(WidgetTester tester) =>
      tiles(tester).indexWhere((t) => t.kana.char == prompt(tester).kana.char);
  int wrongIndex(WidgetTester tester) => (correctIndex(tester) + 1) % 4;

  /// Left edge of the painted tile, shake included (the semantics wrapper
  /// above it does not move).
  double tileX(WidgetTester tester, int i) => tester
      .getTopLeft(
        find
            .descendant(
              of: find.byType(PracticeOptionTile).at(i),
              matching: find.byType(AnimatedContainer),
            )
            .first,
      )
      .dx;

  /// Answers the current question right and moves on, without settling, so
  /// the fake clock only advances where the test says.
  Future<void> quickNext(WidgetTester tester) async {
    await tester.tap(find.byType(PracticeOptionTile).at(correctIndex(tester)));
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pump();
    await tester.tap(find.text('Siguiente'));
    await tester.pump();
  }

  Future<void> pick(WidgetTester tester, int i) async {
    await tester.tap(find.byType(PracticeOptionTile).at(i));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(
      find.text(
        find.text('Ver resultado').evaluate().isNotEmpty
            ? 'Ver resultado'
            : 'Siguiente',
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, {required bool right}) async {
    await pick(tester, right ? correctIndex(tester) : wrongIndex(tester));
    await confirm(tester);
    await next(tester);
  }

  /// Plays a whole round; [right] says whether question `i` is answered right.
  Future<void> playRound(
    WidgetTester tester,
    bool Function(int i) right, {
    int count = 10,
  }) async {
    for (var i = 0; i < count; i++) {
      await answer(tester, right: right(i));
    }
  }

  group('kana menu', () {
    for (final s in Syllabary.values) {
      testWidgets('${s.title}: Tabla, Lectura and Escucha open their screens', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.pumpWidget(
          NihongoApp(
            contentLoader: testContentLoader,
            audioService: FakeAudioService(),
            uiSoundService: FakeUiSoundService(),
          ),
        );
        await tester.tap(find.text('Entrar a Kana'));
        await tester.pumpAndSettle();
        await tester.tapVisible(find.text('Ver tablas'));
        final name = s.title.toLowerCase();

        await tester.tapVisible(find.bySemanticsLabel('Ver la tabla de $name'));
        expect(find.byType(KanaTableScreen), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Volver a Kana'));
        await tester.pumpAndSettle();

        await tester.tapVisible(
          find.bySemanticsLabel('Practicar lectura de $name'),
        );
        expect(find.byType(KanaPracticeScreen), findsOneWidget);
        expect(find.text('PRÁCTICA DE LECTURA'), findsOneWidget);
        expect(find.text('¿CÓMO SE LEE?'), findsOneWidget);
        expect(find.text(s.title), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
        await tester.pumpAndSettle();
        expect(find.byType(KanaPracticeScreen), findsNothing);

        await tester.tapVisible(
          find.bySemanticsLabel('Practicar escucha de $name'),
        );
        expect(find.text('PRÁCTICA DE ESCUCHA'), findsOneWidget);
        expect(find.text('¿QUÉ ESCUCHASTE?'), findsOneWidget);
        await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
        await tester.pumpAndSettle();
        expect(
          find.text('Elegí un silabario y cómo querés practicarlo'),
          findsOneWidget,
        );
      });
    }
  });

  group('a full round', () {
    // (mode, options, expected sub-line of a wrong answer for the option kind)
    final cases = <(PracticeMode, PracticeSettings, String)>[
      (PracticeMode.reading, const PracticeSettings(), 'romaji'),
      (
        PracticeMode.reading,
        const PracticeSettings(readingOptions: ReadingOptions.audio),
        'audio',
      ),
      (PracticeMode.listening, const PracticeSettings(), 'kana'),
      (
        PracticeMode.listening,
        const PracticeSettings(listeningOptions: ListeningOptions.romaji),
        'romaji',
      ),
    ];
    for (final (mode, settings, label) in cases) {
      testWidgets('${mode.name} with $label options', (tester) async {
        final rig = await open(tester, mode: mode, settings: settings);
        final reading = mode == PracticeMode.reading;

        expect(find.text('1 / 10'), findsOneWidget);
        expect(find.text('Elegí una opción'), findsOneWidget);
        expect(find.text('Confirmar'), findsNothing);
        expect(find.text('Correctas: 0'), findsNothing);

        var right = 0;
        for (var i = 0; i < 10; i++) {
          expect(find.text('${i + 1} / 10'), findsOneWidget);
          final ok = i.isOdd;
          final chosen = ok ? correctIndex(tester) : wrongIndex(tester);
          final answerKana = prompt(tester).kana;
          final picked = tiles(tester)[chosen].kana;

          await pick(tester, chosen);
          expect(find.text('Confirmar'), findsOneWidget);
          await confirm(tester);

          expect(find.byType(FeedbackPanel), findsOneWidget);
          expect(find.text(ok ? '¡Bien!' : 'Casi.'), findsOneWidget);
          final line = reading
              ? '${answerKana.char} se lee «${answerKana.romaji}».'
              : 'Era «${answerKana.romaji}»: ${answerKana.char}.';
          expect(find.text(line), findsOneWidget);
          final sub = !reading
              ? 'Elegiste ${label == 'kana' ? '${picked.char} (${picked.romaji})' : '«${picked.romaji}»'}.'
              : label == 'audio'
              ? 'La correcta era la opción ${correctIndex(tester) + 1}.'
              : 'Elegiste «${picked.romaji}».';
          expect(find.text(sub), ok ? findsNothing : findsOneWidget);
          expect(
            find.text(i == 9 ? 'Ver resultado' : 'Siguiente'),
            findsOneWidget,
          );
          if (ok) right++;
          expect(find.bySemanticsLabel('Correctas: $right'), findsOneWidget);
          await next(tester);
        }

        expect(find.text('RONDA TERMINADA'), findsOneWidget);
        expect(find.text('5/10'), findsOneWidget);
        expect(find.text('¡Seguí practicando!'), findsOneWidget);
        expect(find.text('PARA REPASAR'), findsOneWidget);
        expect(find.text('Repasar errores (5)'), findsOneWidget);
        expect(rig.ui.correct, 5);
        expect(rig.ui.wrong, 5);

        // Retry: only the five missed kana.
        await tester.tap(find.text('Repasar errores (5)'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 5'), findsOneWidget);
        await playRound(tester, (_) => true, count: 5);
        expect(find.text('5/5'), findsOneWidget);
        expect(find.text('¡Excelente!'), findsOneWidget);
        expect(find.text('PARA REPASAR'), findsNothing);
        expect(
          find.text(
            'No te equivocaste en ninguna. ¡Probá subir la dificultad en los ajustes!',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Repasar errores'), findsNothing);

        await tester.tap(find.text('Otra ronda'));
        await tester.pumpAndSettle();
        expect(find.text('1 / 10'), findsOneWidget);
        expect(find.byType(PracticeOptionTile), findsNWidgets(4));
      });
    }

    testWidgets('verdicts: 9/10 excellent, 7/10 very good', (tester) async {
      await open(tester);
      await playRound(tester, (i) => i != 0);
      expect(find.text('9/10'), findsOneWidget);
      expect(find.text('¡Excelente!'), findsOneWidget);
      await tester.tap(find.text('Otra ronda'));
      await tester.pumpAndSettle();
      await playRound(tester, (i) => i > 2);
      expect(find.text('7/10'), findsOneWidget);
      expect(find.text('¡Muy bien!'), findsOneWidget);
    });

    testWidgets('missed kana play on tap and "Volver a Kana" leaves', (
      tester,
    ) async {
      final rig = await open(tester);
      await playRound(tester, (i) => i > 1);
      expect(find.text('Repasar errores (2)'), findsOneWidget);
      final missedTiles = find.bySemanticsLabel(RegExp('tocá para escuchar'));
      expect(missedTiles, findsNWidgets(2));
      rig.log.clear();
      await tester.tap(missedTiles.first);
      await tester.pump();
      expect(rig.audio.played.last, startsWith('audio/kana/'));
      await tester.tap(find.text('Volver a Kana'));
      await tester.pumpAndSettle();
      expect(find.byType(KanaPracticeScreen), findsNothing);
    });

    testWidgets('the last question says "Ver resultado"', (tester) async {
      await open(tester);
      await playRound(tester, (_) => true, count: 9);
      await pick(tester, correctIndex(tester));
      await confirm(tester);
      expect(find.text('Ver resultado'), findsOneWidget);
      expect(find.text('Siguiente'), findsNothing);
    });
  });

  group('audio options', () {
    testWidgets('tapping plays and selects; the answer reveals the romaji', (
      tester,
    ) async {
      final rig = await open(
        tester,
        settings: const PracticeSettings(readingOptions: ReadingOptions.audio),
      );
      expect(
        find.text('Tocá cada opción para escucharla y elegila'),
        findsOneWidget,
      );
      for (var n = 1; n <= 4; n++) {
        expect(find.text('Opción $n'), findsOneWidget);
      }
      final options = tiles(tester);
      await pick(tester, 2);
      expect(rig.audio.played.last, options[2].kana.audioPath);
      expect(find.text('Confirmar'), findsOneWidget);

      await pick(tester, 0);
      expect(rig.audio.played.last, options[0].kana.audioPath);
      await confirm(tester);
      expect(
        find.text('Tocá cada opción para escucharla y elegila'),
        findsNothing,
      );
      for (final o in options) {
        expect(find.text(o.kana.romaji), findsWidgets);
      }
    });
  });

  group('answer sounds', () {
    testWidgets('confirm: one tone now, then the pronunciation of the answer', (
      tester,
    ) async {
      final rig = await open(tester);
      final answerPath = prompt(tester).kana.audioPath;
      await pick(tester, wrongIndex(tester));
      rig.log.clear();
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      expect(rig.log, ['wrong']);
      await tester.pump(_delay);
      expect(rig.log, ['wrong', 'play:$answerPath']);
    });

    testWidgets(
      'Siguiente in listening: no answer tone overlaps the autoplay',
      (tester) async {
        final rig = await openListening(tester);
        expect(rig.log, isEmpty, reason: 'cleared by open()');
        final first = prompt(tester).kana.audioPath;
        await pick(tester, correctIndex(tester));
        await tester.tap(find.text('Confirmar'));
        await tester.pump();
        expect(rig.log, ['correct']);

        // Before the delayed pronunciation had a chance to play:
        await tester.tap(find.text('Siguiente'));
        await tester.pump();
        final second = prompt(tester).kana.audioPath;
        expect(rig.log, ['correct', 'stop-tones'], reason: 'autoplay waits');
        await tester.pump(_autoplay);
        expect(rig.log, ['correct', 'stop-tones', 'play:$second']);

        // The cancelled pronunciation never plays.
        await tester.pump(_delay * 3);
        expect(rig.log, ['correct', 'stop-tones', 'play:$second']);
        expect(first, isNotEmpty);
      },
    );

    testWidgets('Siguiente after the pronunciation also cuts the tone first', (
      tester,
    ) async {
      final rig = await openListening(tester);
      final answerPath = prompt(tester).kana.audioPath;
      await pick(tester, wrongIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump(_delay);
      await tester.tap(find.text('Siguiente'));
      await tester.pump();
      await tester.pump(_autoplay);
      final second = prompt(tester).kana.audioPath;
      expect(rig.log, [
        'wrong',
        'play:$answerPath',
        'stop-tones',
        'play:$second',
      ]);
    });

    testWidgets('the first listening prompt autoplays after the delay', (
      tester,
    ) async {
      final log = <String>[];
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final audio = FakeAudioService(log: log);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: KanaPracticeScreen(
            syllabary: Syllabary.hiragana,
            mode: PracticeMode.listening,
            audioService: audio,
            uiSoundService: FakeUiSoundService(log: log),
            settings: PracticeSettingsStore(),
            engine: PracticeEngine(random: Random(1)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(_autoplay - const Duration(milliseconds: 1));
      expect(log, isEmpty, reason: 'still waiting');
      await tester.pump(const Duration(milliseconds: 1));
      expect(log, ['play:${prompt(tester).kana.audioPath}']);
      await tester.pump(_autoplay * 3);
      expect(log, hasLength(1), reason: 'plays once');
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('reading does not autoplay anything', (tester) async {
      final rig = await open(tester);
      expect(rig.log, isEmpty);
    });

    testWidgets('the replay button stops a pending pronunciation and plays it '
        'once', (tester) async {
      final rig = await open(tester);
      final answerPath = prompt(tester).kana.audioPath;
      await pick(tester, correctIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      rig.log.clear();
      await tester.tap(find.bySemanticsLabel('Escuchar la respuesta correcta'));
      await tester.pump(_delay * 2);
      expect(rig.log, ['stop-tones', 'play:$answerPath']);
    });

    testWidgets('reduced motion does not change the sounds', (tester) async {
      for (final animations in [false, true]) {
        final rig = await open(tester, animations: animations);
        await pick(tester, correctIndex(tester));
        await tester.tap(find.text('Confirmar'));
        await tester.pump();
        await tester.pump(_delay);
        expect(rig.log.first, 'correct', reason: 'animations: $animations');
        expect(rig.log, hasLength(2));
      }
    });
  });

  group('listening autoplay delay', () {
    testWidgets('entering: nothing before the delay, one play after it', (
      tester,
    ) async {
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        settle: false,
      );
      await tester.pump(_autoplay - const Duration(milliseconds: 1));
      expect(rig.log, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(rig.log, ['play:${prompt(tester).kana.audioPath}']);
      await tester.pump(_autoplay * 3);
      expect(rig.log, hasLength(1));
    });

    testWidgets('after Siguiente: one play after the delay', (tester) async {
      final rig = await openListening(tester);
      await quickNext(tester);
      expect(rig.log, ['correct', 'stop-tones']);
      await tester.pump(_autoplay - const Duration(milliseconds: 1));
      expect(rig.log, ['correct', 'stop-tones']);
      await tester.pump(const Duration(milliseconds: 1));
      expect(rig.log.last, 'play:${prompt(tester).kana.audioPath}');
      await tester.pump(_autoplay * 3);
      expect(rig.log, hasLength(3));
    });

    testWidgets('the replay button plays at once and the autoplay does not '
        'play afterwards', (tester) async {
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        settle: false,
      );
      final path = prompt(tester).kana.audioPath;
      await tester.tap(find.byType(PlayPromptButton));
      await tester.pump();
      expect(rig.log, ['play:$path']);
      await tester.pump(_autoplay * 3);
      expect(rig.log, ['play:$path'], reason: 'played once, not twice');
    });

    testWidgets('tapping Siguiente during the wait cancels it', (tester) async {
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        settle: false,
      );
      // Answer quickly, before the first autoplay: it must never play.
      await quickNext(tester);
      await tester.pump(_autoplay);
      final plays = rig.log.where((e) => e.startsWith('play:')).toList();
      expect(plays, ['play:${prompt(tester).kana.audioPath}']);
      // And again during the wait of the second question.
      await quickNext(tester);
      await quickNext(tester);
      await tester.pump(_autoplay * 3);
      expect(
        rig.log.where((e) => e.startsWith('play:')).last,
        'play:${prompt(tester).kana.audioPath}',
      );
      expect(rig.log.where((e) => e.startsWith('play:')), hasLength(2));
    });

    testWidgets('leaving during the wait cancels it', (tester) async {
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        settle: false,
      );
      await tester.pump(_autoplay ~/ 2);
      await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
      await tester.pumpAndSettle();
      await tester.pump(_autoplay * 3);
      expect(rig.log.where((e) => e.startsWith('play:')), isEmpty);
    });

    testWidgets('the system back button cancels it as the route leaves', (
      tester,
    ) async {
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        animations: true,
        settle: false,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(_autoplay * 3);
      expect(rig.log.where((e) => e.startsWith('play:')), isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('the iOS swipe-back cancels it', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        // Settled first: the swipe only works once the push has finished.
        final rig = await openListening(tester, animations: true);
        await tester.tap(
          find.byType(PracticeOptionTile).at(correctIndex(tester)),
        );
        await tester.pump();
        await tester.tap(find.text('Confirmar'));
        // Long enough for the panel to slide in, short of the pronunciation.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Siguiente'));
        await tester.pump();
        // A new question's autoplay is now waiting.
        await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
        await tester.pump();
        await tester.pump(_autoplay * 3);
        expect(rig.log.where((e) => e.startsWith('play:')), isEmpty);
        await tester.pumpAndSettle();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('reduced motion does not shorten the wait', (tester) async {
      // `open` runs with animations disabled by default.
      final rig = await open(
        tester,
        mode: PracticeMode.listening,
        settle: false,
      );
      await tester.pump(_autoplay ~/ 2);
      expect(rig.log, isEmpty);
      await tester.pump(_autoplay ~/ 2);
      expect(rig.log, hasLength(1));
    });

    testWidgets('the pulse starts with the sound, not during the wait', (
      tester,
    ) async {
      late SlowAudioService slow;
      await open(
        tester,
        mode: PracticeMode.listening,
        animations: false,
        audioFor: (log) => slow = SlowAudioService(log: log),
      );
      // open() waited a second: the autoplay already started. Start over.
      slow.finish();
      await tester.pump();
      await quickNext(tester);
      bool pulsing() {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(PlayPromptButton),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).boxShadow!.length > 1;
      }

      await tester.pump(_autoplay ~/ 2);
      expect(pulsing(), isFalse, reason: 'waiting');
      await tester.pump(_autoplay);
      await tester.pump(const Duration(milliseconds: 100));
      expect(pulsing(), isTrue, reason: 'sounding');
      slow.finish();
      await tester.pump();
    });

    testWidgets('reading mode never autoplays', (tester) async {
      final rig = await open(tester);
      await tester.pump(_autoplay * 3);
      expect(rig.log, isEmpty);
      await answer(tester, right: true);
      await tester.pump(_autoplay * 3);
      expect(rig.log.where((e) => e.startsWith('play:')), isEmpty);
    });
  });

  group('leaving the screen', () {
    testWidgets('the close button cancels a pending pronunciation', (
      tester,
    ) async {
      final rig = await open(tester);
      await pick(tester, correctIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
      await tester.pump();
      expect(rig.log, ['correct', 'stop-tones']);
      await tester.pumpAndSettle();
      await tester.pump(_delay * 3);
      expect(rig.audio.played, isEmpty);
      expect(find.byType(KanaPracticeScreen), findsNothing);
    });

    testWidgets('the system back button stops it as the route starts to '
        'leave, not when the transition ends', (tester) async {
      final rig = await open(tester, animations: true);
      await pick(tester, wrongIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump();
      // The route is still animating out.
      expect(find.byType(KanaPracticeScreen), findsOneWidget);
      expect(rig.log, ['wrong', 'stop-tones']);
      await tester.pump(_delay * 3);
      expect(rig.audio.played, isEmpty);
      await tester.pumpAndSettle();
    });

    testWidgets('the iOS swipe-back gesture stops it too', (tester) async {
      // Reset before the test ends: the binding checks it after the body.
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final rig = await open(tester, animations: true);
        await pick(tester, correctIndex(tester));
        await tester.tap(find.text('Confirmar'));
        await tester.pump();
        await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
        await tester.pump();
        expect(rig.log, contains('stop-tones'));
        await tester.pump(_delay * 3);
        expect(rig.audio.played, isEmpty);
        await tester.pumpAndSettle();
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('leaving from the result screen is clean', (tester) async {
      final rig = await open(tester);
      await playRound(tester, (_) => true);
      await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
      await tester.pumpAndSettle();
      expect(find.byType(KanaPracticeScreen), findsNothing);
      await tester.pump(_delay * 3);
      expect(rig.audio.played, isEmpty);
    });
  });

  group('settings sheet', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('Ajustes de práctica'));
      await tester.pumpAndSettle();
    }

    testWidgets('has the sections, controls and notes of the design', (
      tester,
    ) async {
      await open(tester);
      await openSheet(tester);
      for (final t in [
        'Ajustes de práctica',
        'ORDEN DE LOS KANA',
        'En orden',
        'Aleatorio',
        'OPCIONES DE RESPUESTA',
        'Romaji',
        'Audio',
        'INCLUIR ADEMÁS DE LOS BÁSICOS',
        'Tenten',
        'Maru',
        '46 kana en juego',
        'PREGUNTAS POR RONDA',
        '10',
        '20',
        'Todas',
        'Al aplicar, la ronda empieza de nuevo.',
        'Aplicar',
      ]) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      expect(find.text('Kana'), findsNothing);
    });

    testWidgets('listening offers Kana and Romaji instead', (tester) async {
      await open(tester, mode: PracticeMode.listening);
      await openSheet(tester);
      expect(find.text('Kana'), findsOneWidget);
      expect(find.text('Romaji'), findsOneWidget);
      expect(find.text('Audio'), findsNothing);
    });

    testWidgets('the pool count follows the toggles', (tester) async {
      await open(tester);
      await openSheet(tester);
      await tester.tap(find.bySemanticsLabel('Tenten, no incluido'));
      await tester.pumpAndSettle();
      expect(find.text('66 kana en juego'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Maru, no incluido'));
      await tester.pumpAndSettle();
      expect(find.text('71 kana en juego'), findsOneWidget);
      expect(find.bySemanticsLabel('Tenten, incluido'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Tenten, incluido'));
      await tester.pumpAndSettle();
      expect(find.text('51 kana en juego'), findsOneWidget);
    });

    testWidgets('Aplicar restarts the round with the new settings', (
      tester,
    ) async {
      final rig = await open(tester);
      await answer(tester, right: true);
      await answer(tester, right: true);
      expect(find.text('3 / 10'), findsOneWidget);
      await pick(tester, wrongIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      rig.log.clear();

      await openSheet(tester);
      await tester.tap(find.text('En orden'));
      await tester.tap(find.text('Todas'));
      await tester.tap(find.bySemanticsLabel('Tenten, no incluido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(find.text('Ajustes de práctica'), findsNothing);
      expect(find.text('1 / 66'), findsOneWidget);
      expect(find.text('あ'), findsWidgets, reason: 'in order: starts at あ');
      expect(find.bySemanticsLabel('Correctas: 0'), findsOneWidget);
      expect(rig.store.settings.order, PracticeOrder.seq);
      expect(rig.store.settings.questionCount, QuestionCount.all);
      expect(rig.store.settings.includeTenten, isTrue);
      expect(rig.log, ['stop-tones'], reason: 'the pending answer is cut');
      await tester.pump(_delay * 3);
      expect(rig.audio.played, isEmpty);
    });

    testWidgets('Aplicar in listening cuts the tone before the autoplay', (
      tester,
    ) async {
      final rig = await open(tester, mode: PracticeMode.listening);
      await pick(tester, correctIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      rig.log.clear();
      await openSheet(tester);
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(rig.log, ['stop-tones'], reason: 'autoplay waits');
      await tester.pump(_autoplay);
      expect(rig.log.first, 'stop-tones');
      expect(rig.log[1], startsWith('play:'));
      expect(rig.log, hasLength(2));
    });

    testWidgets('closing the sheet discards the draft', (tester) async {
      final rig = await open(tester);
      await answer(tester, right: true);
      await openSheet(tester);
      await tester.tap(find.text('Todas'));
      await tester.tap(find.bySemanticsLabel('Maru, no incluido'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Cerrar'));
      await tester.pumpAndSettle();

      expect(rig.store.settings, const PracticeSettings());
      expect(find.text('2 / 10'), findsOneWidget, reason: 'round untouched');
      await openSheet(tester);
      expect(find.text('46 kana en juego'), findsOneWidget);
      expect(find.bySemanticsLabel('Maru, no incluido'), findsOneWidget);
    });

    testWidgets('the barrier closes it without applying', (tester) async {
      final rig = await open(tester);
      await openSheet(tester);
      await tester.tap(find.text('Todas'));
      await tester.tapAt(const Offset(195, 40));
      await tester.pumpAndSettle();
      expect(find.text('Ajustes de práctica'), findsNothing);
      expect(rig.store.settings.questionCount, QuestionCount.ten);
    });

    testWidgets('settings are shared by both syllabaries and both modes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        NihongoApp(
          contentLoader: testContentLoader,
          audioService: FakeAudioService(),
          uiSoundService: FakeUiSoundService(),
        ),
      );
      await tester.tap(find.text('Entrar a Kana'));
      await tester.pumpAndSettle();
      await tester.tapVisible(find.text('Ver tablas'));

      await tester.tapVisible(
        find.bySemanticsLabel('Practicar lectura de hiragana'),
      );
      await openSheet(tester);
      await tester.tap(find.bySemanticsLabel('Maru, no incluido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Salir de la práctica'));
      await tester.pumpAndSettle();

      await tester.tapVisible(
        find.bySemanticsLabel('Practicar escucha de katakana'),
      );
      await openSheet(tester);
      expect(find.text('51 kana en juego'), findsOneWidget);
      expect(find.bySemanticsLabel('Maru, incluido'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('options are one radio group, the selected one is checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      expect(
        tester.getSemantics(find.byType(PracticeOptionTile).at(0)),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      await pick(tester, 2);
      expect(
        tester.getSemantics(find.byType(PracticeOptionTile).at(2)),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byType(PracticeOptionTile).at(0)),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Opciones'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('option labels carry their state after confirming', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      final right = tiles(tester)[correctIndex(tester)].kana.romaji;
      final wrong = tiles(tester)[wrongIndex(tester)].kana.romaji;
      await pick(tester, wrongIndex(tester));
      expect(find.bySemanticsLabel('$wrong, seleccionada'), findsOneWidget);
      await confirm(tester);
      expect(find.bySemanticsLabel('$right, correcta'), findsOneWidget);
      expect(
        find.bySemanticsLabel('$wrong, tu respuesta, incorrecta'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('progress bar, counter chip and buttons have labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      final bar = tester.getSemantics(
        find.bySemanticsLabel('Progreso de la ronda'),
      );
      expect(bar.value, '0 de 10');
      await answer(tester, right: true);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Progreso de la ronda'))
            .value,
        '1 de 10',
      );
      expect(find.bySemanticsLabel('Correctas: 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Ajustes de práctica'), findsOneWidget);
      expect(find.bySemanticsLabel('Salir de la práctica'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('listening: the replay button is labeled and replays', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rig = await openListening(tester);
      final path = prompt(tester).kana.audioPath;
      await tester.tap(find.bySemanticsLabel('Escuchar el sonido otra vez'));
      await tester.pump();
      expect(rig.log, ['play:$path']);
      expect(find.text('Tocá para escuchar otra vez'), findsOneWidget);
      handle.dispose();
    });
  });

  group('motion', () {
    testWidgets('feedback slides up with motion, and is there at once '
        'without it', (tester) async {
      await open(tester, animations: true);
      await pick(tester, correctIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('¡Bien!')).dy,
        greaterThan(800),
        reason: 'starts below the screen',
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('¡Bien!')).dy, lessThan(800));

      await open(tester);
      await pick(tester, correctIndex(tester));
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      expect(tester.getTopLeft(find.text('¡Bien!')).dy, lessThan(800));
    });

    testWidgets('a wrong answer shakes with motion and stays still without', (
      tester,
    ) async {
      await open(tester, animations: true);
      final wrong = wrongIndex(tester);
      await pick(tester, wrong);
      final before = tester
          .getTopLeft(find.byType(PracticeOptionTile).at(wrong))
          .dx;
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tileX(tester, wrong), isNot(before));
      await tester.pumpAndSettle();
      expect(tileX(tester, wrong), before);

      await open(tester);
      final w2 = wrongIndex(tester);
      await pick(tester, w2);
      final b2 = tileX(tester, w2);
      await tester.tap(find.text('Confirmar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tileX(tester, w2), b2);
    });

    testWidgets('the play button pulses while sounding, a still ring with '
        'reduced motion', (tester) async {
      for (final animations in [true, false]) {
        late SlowAudioService slow;
        await open(
          tester,
          mode: PracticeMode.listening,
          animations: animations,
          audioFor: (log) => slow = SlowAudioService(log: log),
        );
        List<BoxShadow> shadows() {
          final box = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(PlayPromptButton),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          return (box.decoration as BoxDecoration).boxShadow!;
        }

        await tester.tap(find.bySemanticsLabel('Escuchar el sonido otra vez'));
        await tester.pump(const Duration(milliseconds: 300));
        final playing = shadows();
        if (animations) {
          expect(playing.last.spreadRadius, greaterThan(0));
          expect(playing.last.color, isNot(AppColors.accent));
        } else {
          expect(playing.any((s) => s.spreadRadius == 4), isTrue);
          await tester.pump(const Duration(milliseconds: 300));
          expect(shadows().length, playing.length, reason: 'no pulse');
        }
        slow.finish();
        await tester.pumpAndSettle();
        expect(shadows().length, 1, reason: 'idle: only the hard shadow');
      }
    });
  });

  group('layout', () {
    for (final width in [390.0, 430.0, 440.0]) {
      for (final scale in [1.0, 1.3]) {
        for (final (mode, options) in [
          (PracticeMode.reading, const PracticeSettings()),
          (
            PracticeMode.reading,
            const PracticeSettings(readingOptions: ReadingOptions.audio),
          ),
          (PracticeMode.listening, const PracticeSettings()),
          (
            PracticeMode.listening,
            const PracticeSettings(listeningOptions: ListeningOptions.romaji),
          ),
        ]) {
          testWidgets(
            '${mode.name} ${options.optionKindFor(mode).name} at ${width}px, '
            '${scale}x: question, feedback, sheet and result fit above a 48px '
            'inset',
            (tester) async {
              await open(
                tester,
                mode: mode,
                syllabary: scale == 1 ? Syllabary.hiragana : Syllabary.katakana,
                settings: options.copyWith(
                  includeTenten: true,
                  includeMaru: true,
                ),
                width: width,
                scale: scale,
                inset: 48,
              );
              const limit = 844 - 48;
              double bottomOf(Finder f) => tester.getBottomLeft(f).dy;

              // Question.
              expect(tester.takeException(), isNull);
              expect(
                bottomOf(find.text('Elegí una opción')),
                lessThanOrEqualTo(limit),
              );

              // Feedback after a wrong answer.
              await pick(tester, wrongIndex(tester));
              await confirm(tester);
              expect(tester.takeException(), isNull);
              expect(
                bottomOf(find.text('Siguiente')),
                lessThanOrEqualTo(limit),
              );
              await next(tester);

              // Settings sheet: everything reachable above the inset.
              await tester.tap(find.bySemanticsLabel('Ajustes de práctica'));
              await tester.pumpAndSettle();
              await tester.ensureVisible(find.text('Aplicar'));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expect(bottomOf(find.text('Aplicar')), lessThanOrEqualTo(limit));
              await tester.tap(find.bySemanticsLabel('Cerrar'));
              await tester.pumpAndSettle();

              // Result with a lot to review.
              for (var i = 1; i < 10; i++) {
                await answer(tester, right: i == 1);
              }
              expect(tester.takeException(), isNull);
              expect(find.text('RONDA TERMINADA'), findsOneWidget);
              await tester.ensureVisible(find.text('Volver a Kana'));
              await tester.pumpAndSettle();
              expect(
                bottomOf(find.text('Volver a Kana')),
                lessThanOrEqualTo(limit),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    testWidgets('the menu cards fit at 1.3x and 440px', (tester) async {
      tester.view.physicalSize = const Size(440, 844) * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        NihongoApp(
          contentLoader: testContentLoader,
          audioService: FakeAudioService(),
        ),
      );
      await tester.tap(find.text('Entrar a Kana'));
      await tester.pumpAndSettle();
      await tester.tapVisible(find.text('Ver tablas'));
      expect(tester.takeException(), isNull);
      for (final label in [
        'Ver la tabla de katakana',
        'Practicar lectura de katakana',
        'Practicar escucha de katakana',
      ]) {
        await tester.ensureVisible(find.bySemanticsLabel(label));
        final size = tester.getSize(find.bySemanticsLabel(label));
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
        expect(size.width, greaterThanOrEqualTo(44), reason: label);
      }
    });
  });

  test('every syllabary can run a round with every combination', () {
    // The engine side of "no combination breaks a screen".
    for (final s in Syllabary.values) {
      for (final t in [false, true]) {
        for (final m in [false, true]) {
          final settings = PracticeSettings(includeTenten: t, includeMaru: m);
          for (final mode in PracticeMode.values) {
            final round = PracticeEngine(
              random: Random(1),
            ).buildRound(s, mode, settings);
            expect(round.total, 10);
            expect(
              round.current.options.map((k) => k.audioPath).toSet(),
              hasLength(4),
            );
          }
        }
      }
    }
    expect(kanaFor(Syllabary.hiragana, 'ka'), isNotNull);
  });
}
