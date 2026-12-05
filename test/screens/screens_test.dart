import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/app.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/screens/kana_table_screen.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';
import 'package:nihongo_learn_app/widgets/kana_cell.dart';

import '../support/content.dart';
import '../support/fake_audio_service.dart';
import '../support/fonts.dart';
import '../support/lesson_driver.dart';

void main() {
  // Real fonts, so text is as wide as on a device and overflows show up.
  setUpAll(loadAppFonts);

  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  Widget app() => NihongoApp(
    contentLoader: testContentLoader,
    audioService: FakeAudioService(),
  );

  void disableAnimations(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> useBigScreen(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  testWidgets('Home renders levels and opens the Kana route', (tester) async {
    await useBigScreen(tester);
    await tester.pumpWidget(app());

    expect(find.text('¿Qué estudiamos hoy?'), findsOneWidget);
    expect(find.text('N5'), findsOneWidget);
    expect(find.text('Se abre al terminar N5'), findsOneWidget);

    await tester.tap(find.text('Entrar a Kana'));
    await tester.pumpAndSettle();
    expect(
      find.text('Seguí la ruta en orden: aprendé y practicá'),
      findsOneWidget,
    );
    expect(find.text('0 de 3'), findsOneWidget);
    expect(find.text('¿Qué son los kana?'), findsOneWidget);
    expect(find.text('Práctica de kana'), findsOneWidget);
    expect(find.text('Tenten y maru'), findsOneWidget);
    expect(find.text('LECCIÓN'), findsNWidgets(2));
    expect(find.text('PRÁCTICA'), findsOneWidget);
  });

  testWidgets('route step 2 opens the Kana menu, then a table, then Inicio', (
    tester,
  ) async {
    await useBigScreen(tester);
    await tester.pumpWidget(app());
    await tester.tap(find.text('Entrar a Kana'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver tablas'));
    await tester.pumpAndSettle();
    expect(
      find.text('Elegí un silabario y cómo querés practicarlo'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Ver la tabla de katakana'));
    await tester.pumpAndSettle();
    expect(find.text('カタカナ · 46 caracteres'), findsOneWidget);

    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué estudiamos hoy?'), findsOneWidget);
  });

  testWidgets('back buttons walk Home ← route ← Kana menu', (tester) async {
    await useBigScreen(tester);
    await tester.pumpWidget(app());
    await tester.tap(find.text('Entrar a Kana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver tablas'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Volver a Kana'));
    await tester.pumpAndSettle();
    expect(
      find.text('Seguí la ruta en orden: aprendé y practicá'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('¿Qué estudiamos hoy?'), findsOneWidget);
  });

  testWidgets(
    'Home → route → Lesson 1 → Siguiente lección → Lesson 2 → Ir a practicar '
    '→ Kana menu → back → route',
    (tester) async {
      await useBigScreen(tester);
      disableAnimations(tester);
      await tester.pumpWidget(app());
      await tester.tap(find.text('Entrar a Kana'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Empezar').first);
      await tester.pumpAndSettle();
      expect(find.text('Lección 1 · ¿Qué son los kana?'), findsOneWidget);

      await tester.playLesson1();
      expect(
        find.text('Siguiente en tu ruta: Lección 2 · Tenten y maru'),
        findsOneWidget,
      );
      await tester.tapVisible(find.text('Siguiente lección'));
      expect(find.text('Lección 2 · Tenten y maru'), findsOneWidget);

      await tester.playLesson2();
      expect(
        find.text('Siguiente en tu ruta: Práctica de kana'),
        findsOneWidget,
      );
      await tester.tapVisible(find.text('Ir a practicar'));
      expect(
        find.text('Elegí un silabario y cómo querés practicarlo'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Volver a Kana'));
      await tester.pumpAndSettle();
      expect(
        find.text('Seguí la ruta en orden: aprendé y practicá'),
        findsOneWidget,
      );
    },
  );

  testWidgets('closing a lesson returns to the route', (tester) async {
    await useBigScreen(tester);
    disableAnimations(tester);
    await tester.pumpWidget(app());
    await tester.tap(find.text('Entrar a Kana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Empezar').first);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Salir de la lección'));
    await tester.pumpAndSettle();
    expect(
      find.text('Seguí la ruta en orden: aprendé y practicá'),
      findsOneWidget,
    );
  });

  for (final syllabary in Syllabary.values) {
    testWidgets('${syllabary.title} table plays the audio of the tapped cell', (
      tester,
    ) async {
      await useBigScreen(tester);
      final audio = FakeAudioService();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: KanaTableScreen(syllabary: syllabary, audioService: audio),
        ),
      );

      final first = kanaTableFor(syllabary).first!;
      expect(find.bySemanticsLabel(first.semanticsLabel), findsOneWidget);

      await tester.tap(find.byType(KanaCell).first);
      await tester.pumpAndSettle();
      expect(audio.played, [first.audioPath]);
    });
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets(
      'Home, route, menu, both tables and the lesson fit at ${scale}x',
      (tester) async {
        await useBigScreen(tester, textScale: scale);
        disableAnimations(tester);
        await tester.pumpWidget(app());
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Entrar a Kana'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tapVisible(find.text('Ver tablas'));
        expect(tester.takeException(), isNull);
        await tester.tapVisible(
          find.bySemanticsLabel('Ver la tabla de hiragana'),
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          NihongoApp(
            key: UniqueKey(),
            contentLoader: testContentLoader,
            audioService: FakeAudioService(),
          ),
        );
        await tester.tap(find.text('Entrar a Kana'));
        await tester.pumpAndSettle();
        await tester.tapVisible(find.text('Ver tablas'));
        await tester.tapVisible(
          find.bySemanticsLabel('Ver la tabla de katakana'),
        );
        expect(find.byType(KanaTableScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        // A fresh app, so the scrolled menu does not get in the way.
        await tester.pumpWidget(
          NihongoApp(
            key: UniqueKey(),
            contentLoader: testContentLoader,
            audioService: FakeAudioService(),
          ),
        );
        await tester.tap(find.text('Entrar a Kana'));
        await tester.pumpAndSettle();
        await tester.tapVisible(find.text('Empezar').first);
        expect(tester.takeException(), isNull);

        await tester.playLesson1();
        expect(find.text('Siguiente lección'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Lesson 2 from the route, on a fresh app, at the same text scale.
        await tester.pumpWidget(
          NihongoApp(
            key: UniqueKey(),
            contentLoader: testContentLoader,
            audioService: FakeAudioService(),
          ),
        );
        await tester.tap(find.text('Entrar a Kana'));
        await tester.pumpAndSettle();
        await tester.tapVisible(find.text('Empezar').at(1));
        expect(find.text('Lección 2 · Tenten y maru'), findsOneWidget);
        await tester.playLesson2();
        expect(find.text('Ir a practicar'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
