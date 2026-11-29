import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';
import 'package:nihongo_learn_app/widgets/lesson/lesson_footer.dart';

import '../../support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  const screenHeight = 844.0;
  const chipLabel = 'Respuesta';

  /// Bottom edge of the reply chip text, in logical pixels.
  Future<double> chipBottom(
    WidgetTester tester, {
    required double inset,
  }) async {
    tester.view.physicalSize = const Size(390, screenHeight);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, screenHeight),
            padding: EdgeInsets.only(bottom: inset),
          ),
          child: const Align(
            alignment: Alignment.bottomCenter,
            child: LessonFooter(
              state: FooterState.chip,
              typingLabel: 'Tomo está escribiendo…',
              chip: chipLabel,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return tester.getBottomLeft(find.text(chipLabel)).dy;
  }

  testWidgets('without a system inset the designed padding is kept', (
    tester,
  ) async {
    final bottom = await chipBottom(tester, inset: 0);
    expect(bottom, lessThanOrEqualTo(screenHeight - 22));
  });

  testWidgets('the reply chip clears a 3-button navigation bar (48)', (
    tester,
  ) async {
    // Regression: on Android with 3-button navigation the chip was half hidden
    // under the system bar because the footer ignored the bottom inset.
    final bottom = await chipBottom(tester, inset: 48);
    expect(bottom, lessThanOrEqualTo(screenHeight - 48));
  });
}
