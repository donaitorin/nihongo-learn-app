import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/screens/lesson_screen.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';

import '../support/content.dart';
import '../support/fake_audio_service.dart';
import '../support/fake_ui_sound_service.dart';
import '../support/lesson_driver.dart';
import '../support/fonts.dart';

void main() {
  // Real fonts, so text is as wide as on a device and overflows show up.
  setUpAll(loadAppFonts);

  Future<void> pumpLesson(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LessonScreen(
          lessonId: 'lesson_01',
          contentLoader: testContentLoader,
        ),
      ),
    );
    await tester.pump();
  }

  // Frames are only drawn when pumped, so the auto-scroll that follows a new
  // message needs a couple of pumps before the new card is on screen.
  Future<void> letScrollSettle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 16));
    // The delayed second scroll starts an animation that needs its own frames.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('footer goes typing → reply chip, then user bubble, then hint', (
    tester,
  ) async {
    await pumpLesson(tester);
    expect(find.text('Tomo está escribiendo…'), findsOneWidget);
    expect(find.text('TOCÁ PARA RESPONDER'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.textContaining('¡Hola! Soy Tomo.'), findsOneWidget);
    expect(find.text('Tomo está escribiendo…'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('Tomo está escribiendo…'), findsNothing);
    expect(find.text('TOCÁ PARA RESPONDER'), findsOneWidget);

    await tester.tap(find.text('¿Y en japonés no es igual?'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('¿Y en japonés no es igual?'), findsOneWidget);

    // Text 1000 ms, then the card 650 ms: the chip must wait for the gate.
    await tester.pump(const Duration(seconds: 2));
    await letScrollSettle(tester);
    expect(find.text('Juntá k + a en la tarjeta'), findsOneWidget);
    expect(find.text('TOCÁ PARA RESPONDER'), findsNothing);
    expect(find.text('¿Y cómo se arman esas sílabas?'), findsNothing);

    await tester.tap(find.text('Tocá para juntar k + a'));
    await tester.pump(const Duration(seconds: 2));
    await letScrollSettle(tester);
    expect(find.textContaining('¡Eso!'), findsOneWidget);
    expect(find.text('¿Y cómo se arman esas sílabas?'), findsOneWidget);
    expect(find.text('Juntá k + a en la tarjeta'), findsNothing);

    // Leave the lesson so the typing/scroll timers are cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the header shows the guide, the title and 7 segments', (
    tester,
  ) async {
    await pumpLesson(tester);
    expect(find.text('Tomo'), findsOneWidget);
    expect(find.text('Lección 1 · ¿Qué son los kana?'), findsOneWidget);
    expect(find.bySemanticsLabel('Progreso: parte 1 de 7'), findsOneWidget);
    expect(find.bySemanticsLabel('Salir de la lección'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('message sounds and pronunciation are independent channels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final audio = FakeAudioService();
    final ui = FakeUiSoundService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LessonScreen(
          lessonId: 'lesson_01',
          contentLoader: testContentLoader,
          audioService: audio,
          uiSoundService: ui,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(ui.received, 1, reason: 'first batch of guide texts');

    await tester.reply('¿Y en japonés no es igual?');
    await tester.tapVisible(find.text('Tocá para juntar k + a'));
    await tester.reply('¿Y cómo se arman esas sílabas?');
    expect(ui.sent, 2);
    final soundsBefore = ui.received;

    await tester.tapVisible(
      find.bySemanticsLabel('あ, tocá para ver cómo suena'),
    );
    // Pronunciation went to the audio service; the chat tones are untouched.
    expect(audio.played, ['audio/kana/a.mp3']);
    expect(ui.received, soundsBefore);
    expect(ui.sent, 2);
  });
}
