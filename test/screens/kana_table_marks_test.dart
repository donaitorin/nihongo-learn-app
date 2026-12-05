import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/app.dart';
import 'package:nihongo_learn_app/data/kana.dart';
import 'package:nihongo_learn_app/models/syllabary.dart';
import 'package:nihongo_learn_app/screens/kana_table_screen.dart';
import 'package:nihongo_learn_app/services/table_marks.dart';
import 'package:nihongo_learn_app/theme/app_colors.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';
import 'package:nihongo_learn_app/widgets/bottom_nav.dart';
import 'package:nihongo_learn_app/widgets/dashed_border.dart';
import 'package:nihongo_learn_app/widgets/kana_cell.dart';

import '../support/content.dart';
import '../support/fake_audio_service.dart';
import '../support/fonts.dart';
import '../support/lesson_driver.dart';

void main() {
  setUpAll(loadAppFonts);

  late FakeAudioService audio;

  Future<void> screen(
    WidgetTester tester,
    Syllabary syllabary, {
    TableMarks? marks,
    double width = 390,
    double textScale = 1,
    bool animations = false,
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = Size(width, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.view.viewPadding = FakeViewPadding(bottom: bottomInset * 3);
    tester.view.padding = FakeViewPadding(bottom: bottomInset * 3);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: !animations);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    audio = FakeAudioService();
    await tester.pumpWidget(
      MaterialApp(
        // A fresh tree each time, so a second call is a new screen.
        key: UniqueKey(),
        theme: AppTheme.light,
        home: KanaTableScreen(
          syllabary: syllabary,
          audioService: audio,
          marks: marks,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toggle(WidgetTester tester, String title) async {
    final label = find.bySemanticsLabel(RegExp('^$title, '));
    await tester.ensureVisible(label);
    await tester.tap(label);
    await tester.pumpAndSettle();
  }

  // A kana inside a table cell (the header also shows あ / ア).
  Finder cell(String char) =>
      find.descendant(of: find.byType(KanaCell), matching: find.text(char));

  double top(WidgetTester tester, String char) =>
      tester.getTopLeft(find.text(char)).dy;

  for (final syllabary in Syllabary.values) {
    final s = syllabary;
    group(s.title, () {
      String header(int n) => '${s.japaneseName} · $n caracteres';
      final tenten = kanaMarkedTableFor(s);
      String ch(String consonant, String vowel) =>
          kanaForSyllable(s, consonant, vowel)!.char;
      String base(String c) => kanaFor(s, c)!.char;

      testWidgets('counter and rows follow the toggles', (tester) async {
        await screen(tester, s);
        expect(find.text(header(46)), findsOneWidget);
        expect(find.text(tenten[0].char), findsNothing);

        await toggle(tester, 'Tenten');
        expect(find.text(header(66)), findsOneWidget);
        expect(find.text(tenten[0].char), findsOneWidget);
        // Each marked row sits right below its base row.
        expect(top(tester, base('ka')), lessThan(top(tester, ch('g', 'a'))));
        expect(top(tester, ch('g', 'a')), lessThan(top(tester, base('sa'))));
        expect(top(tester, base('ha')), lessThan(top(tester, ch('b', 'a'))));
        expect(top(tester, ch('b', 'a')), lessThan(top(tester, base('ma'))));

        await toggle(tester, 'Maru');
        expect(find.text(header(71)), findsOneWidget);
        expect(top(tester, ch('b', 'a')), lessThan(top(tester, ch('p', 'a'))));
        expect(top(tester, ch('p', 'a')), lessThan(top(tester, base('ma'))));

        await toggle(tester, 'Tenten');
        expect(find.text(header(51)), findsOneWidget);
        expect(find.text(ch('g', 'a')), findsNothing);
        expect(find.text(ch('p', 'a')), findsOneWidget);

        await toggle(tester, 'Maru');
        expect(find.text(header(46)), findsOneWidget);
        expect(find.text(ch('p', 'a')), findsNothing);
      });

      testWidgets('marked cells use the mark color, basic rows keep theirs', (
        tester,
      ) async {
        await screen(tester, s, marks: TableMarks(tenten: true, maru: true));
        Color? fill(String char) {
          final cell = find.ancestor(
            of: find.text(char),
            matching: find.byType(DecoratedBox),
          );
          return ((tester.widget<DecoratedBox>(cell.first)).decoration
                  as BoxDecoration)
              .color;
        }

        for (final c in 'aiueo'.split('')) {
          expect(fill(ch('g', c)), AppColors.tenten);
          expect(fill(ch('p', c)), AppColors.maru);
        }
        expect(fill(base('ka')), s.color);
        expect(fill(base('ki')), AppColors.white);
      });

      testWidgets('the ぢ/づ note shows only with tenten', (tester) async {
        final note =
            '${ch('d', 'i')} y ${ch('d', 'u')} suenan igual que '
            '${ch('z', 'i')} y ${ch('z', 'u')}.';
        await screen(tester, s);
        expect(find.text(note), findsNothing);
        await toggle(tester, 'Maru');
        expect(find.text(note), findsNothing);
        await toggle(tester, 'Tenten');
        expect(find.text(note), findsOneWidget);
        await toggle(tester, 'Tenten');
        expect(find.text(note), findsNothing);
      });

      testWidgets('toggles have toggle semantics and labels', (tester) async {
        await screen(tester, s);
        for (final title in ['Tenten', 'Maru']) {
          expect(
            tester.getSemantics(find.bySemanticsLabel('$title, desactivado')),
            isSemantics(
              isButton: true,
              hasToggledState: true,
              isToggled: false,
            ),
          );
          await toggle(tester, title);
          expect(
            tester.getSemantics(find.bySemanticsLabel('$title, activado')),
            isSemantics(isButton: true, hasToggledState: true, isToggled: true),
          );
        }
        // The hint moved into the card.
        expect(find.text('MOSTRAR TAMBIÉN'), findsOneWidget);
        expect(
          find.text('Tocá un carácter para escuchar cómo suena'),
          findsOneWidget,
        );
      });

      testWidgets('toggles are at least 44px tall', (tester) async {
        await screen(tester, s, textScale: 1.3);
        for (final title in ['Tenten', 'Maru']) {
          final rect = tester.getRect(
            find.bySemanticsLabel('$title, desactivado'),
          );
          expect(rect.height, greaterThanOrEqualTo(44));
          expect(rect.width, greaterThanOrEqualTo(44));
        }
      });

      testWidgets('tapping marked cells plays the right audio', (tester) async {
        await screen(tester, s, marks: TableMarks(tenten: true, maru: true));
        for (final char in [
          ch('g', 'a'),
          ch('d', 'i'),
          ch('d', 'u'),
          ch('z', 'i'),
          ch('p', 'o'),
        ]) {
          await tester.ensureVisible(find.text(char));
          await tester.tap(find.text(char));
          await tester.pump();
        }
        expect(audio.played, [
          'audio/kana/ga.mp3',
          'audio/kana/ji.mp3',
          'audio/kana/zu.mp3',
          'audio/kana/ji.mp3',
          'audio/kana/po.mp3',
        ]);
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('a tapped cell wears the ring until another is tapped or '
          '700 ms pass', (tester) async {
        await screen(tester, s);
        List<String> ringed() => [
          for (final c in tester.widgetList<KanaCell>(find.byType(KanaCell)))
            if (c.highlighted) c.kana.char,
        ];
        expect(ringed(), isEmpty);

        await tester.tap(cell(base('a')));
        await tester.pump();
        expect(ringed(), [base('a')]);
        await tester.pump(const Duration(milliseconds: 600));
        expect(ringed(), [base('a')]);

        await tester.tap(cell(base('ka')));
        await tester.pump();
        expect(ringed(), [base('ka')]);

        await tester.pump(const Duration(milliseconds: 750));
        expect(ringed(), isEmpty);
      });
    });
  }

  testWidgets('rows that appear with a toggle animate in, rows already there '
      'do not', (tester) async {
    await screen(tester, Syllabary.hiragana, animations: true);
    await tester.tap(find.bySemanticsLabel('Tenten, desactivado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    double opacityOf(String char) => tester
        .widgetList<Opacity>(
          find.ancestor(of: find.text(char), matching: find.byType(Opacity)),
        )
        .map((o) => o.opacity)
        .reduce((a, b) => a * b);
    // First cell has begun, the last one has barely started.
    expect(opacityOf('が'), lessThan(1));
    expect(opacityOf('ご'), lessThan(opacityOf('が')));
    await tester.pumpAndSettle();
    expect(opacityOf('ご'), 1);

    // Opening a screen with tenten already on shows the row at once.
    await screen(
      tester,
      Syllabary.katakana,
      animations: true,
      marks: TableMarks(tenten: true),
    );
    expect(find.text('ガ'), findsOneWidget);
    expect(opacityOf('ガ'), 1);
    expect(opacityOf('ゴ'), 1);
  });

  testWidgets('a settled marked row does not clip the ring of its cells', (
    tester,
  ) async {
    await screen(tester, Syllabary.hiragana, marks: TableMarks(tenten: true));
    final clips = tester.widgetList<ClipRect>(
      find.ancestor(of: cell('が'), matching: find.byType(ClipRect)),
    );
    expect(clips, isNotEmpty);
    for (final c in clips) {
      expect(c.clipBehavior, Clip.none);
    }
  });

  testWidgets('with reduced motion rows appear and vanish at once', (
    tester,
  ) async {
    await screen(tester, Syllabary.hiragana);
    await tester.tap(find.bySemanticsLabel('Tenten, desactivado'));
    await tester.pump();
    expect(find.text('が'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tenten, activado'));
    await tester.pump();
    expect(find.text('が'), findsNothing);
  });

  testWidgets('turning a toggle off fades the row out without a jump', (
    tester,
  ) async {
    await screen(
      tester,
      Syllabary.hiragana,
      animations: true,
      marks: TableMarks(tenten: true),
    );
    final before = top(tester, 'さ');
    final shortRow = before - top(tester, 'か');
    await tester.tap(find.bySemanticsLabel('Tenten, activado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Mid-way: still there, the rows below have moved up only part of the way.
    final mid = top(tester, 'さ');
    expect(mid, lessThan(before));
    expect(mid, greaterThan(top(tester, 'か') + 1));
    expect(before - mid, lessThan(shortRow));
    await tester.pumpAndSettle();
    expect(find.text('が'), findsNothing);
  });

  testWidgets('the toggle state is shared between Hiragana and Katakana', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      NihongoApp(
        contentLoader: testContentLoader,
        audioService: FakeAudioService(),
      ),
    );
    await tester.tap(find.text('Entrar a Kana'));
    await tester.pumpAndSettle();
    await tester.tapVisible(find.text('Ver tablas'));
    await tester.tapVisible(find.bySemanticsLabel('Ver la tabla de hiragana'));
    expect(find.byType(KanaTableScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Tenten, desactivado'));
    await tester.pumpAndSettle();
    expect(find.text('ひらがな · 66 caracteres'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Volver a Kana'));
    await tester.pumpAndSettle();
    await tester.tapVisible(find.bySemanticsLabel('Ver la tabla de katakana'));
    expect(find.text('カタカナ · 66 caracteres'), findsOneWidget);
    expect(find.bySemanticsLabel('Tenten, activado'), findsOneWidget);
    expect(find.bySemanticsLabel('Maru, desactivado'), findsOneWidget);
    expect(find.text('ガ'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Maru, desactivado'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Volver a Kana'));
    await tester.pumpAndSettle();
    await tester.tapVisible(find.bySemanticsLabel('Ver la tabla de hiragana'));
    expect(find.text('ひらがな · 71 caracteres'), findsOneWidget);
  });

  group('layout with both toggles on', () {
    for (final syllabary in Syllabary.values) {
      for (final width in [390.0, 430.0, 440.0]) {
        for (final scale in [1.0, 1.3]) {
          testWidgets(
            '${syllabary.title} at ${width}px, ${scale}x: equal cells, no '
            'overflow, last row above the nav',
            (tester) async {
              await screen(
                tester,
                syllabary,
                marks: TableMarks(tenten: true, maru: true),
                width: width,
                textScale: scale,
                bottomInset: 48,
              );
              expect(tester.takeException(), isNull);

              // Every slot, empty dashed ones included, is 1/5 of the row
              // minus the 6px gaps, and slots are 6px apart.
              final slots = [
                for (final f in [
                  find.byType(KanaCell),
                  find.byType(DashedBorderBox),
                ])
                  for (var i = 0; i < f.evaluate().length; i++)
                    tester.getRect(f.at(i)),
              ];
              final contentWidth = width - 36;
              final cellWidth = (contentWidth - 4 * 6) / 5;
              final byRow = <double, List<Rect>>{};
              for (final r in slots) {
                byRow.putIfAbsent(r.top.roundToDouble(), () => []).add(r);
              }
              // 16 rows: 11 base + 4 tenten + 1 maru.
              expect(byRow, hasLength(16));
              for (final row in byRow.values) {
                row.sort((a, b) => a.left.compareTo(b.left));
                expect(row, hasLength(5));
                for (final (i, r) in row.indexed) {
                  expect(r.width, closeTo(cellWidth, 0.01));
                  expect(r.height, closeTo(52, 0.01));
                  expect(r.left, closeTo(18 + i * (cellWidth + 6), 0.01));
                }
              }

              // Scroll to the end: the note and the last row clear the nav.
              await tester.drag(
                find.byType(SingleChildScrollView),
                const Offset(0, -5000),
              );
              await tester.pumpAndSettle();
              final navTop = tester.getTopLeft(find.byType(BottomNav)).dy;
              final lastRow = tester.getRect(
                find.text(kanaFor(syllabary, 'n')!.char),
              );
              final note = tester.getRect(find.textContaining('suenan igual'));
              expect(lastRow.bottom, lessThanOrEqualTo(navTop));
              expect(note.bottom, lessThanOrEqualTo(navTop));
              expect(
                tester.getBottomLeft(find.byType(BottomNav)).dy,
                closeTo(844, 0.01),
              );
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  });
}
