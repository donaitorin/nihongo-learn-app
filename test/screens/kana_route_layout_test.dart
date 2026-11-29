import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nihongo_learn_app/screens/kana_route_screen.dart';
import 'package:nihongo_learn_app/theme/app_theme.dart';
import 'package:nihongo_learn_app/widgets/route_node.dart';
import 'package:nihongo_learn_app/widgets/route_step_card.dart';

import '../support/content.dart';
import '../support/fonts.dart';

void main() {
  // Real fonts: with the placeholder font every card is as wide as the row.
  setUpAll(loadAppFonts);

  // Wider phones matter: a card that shrinks to its content only shows once
  // the row is wider than the content.
  for (final width in [390.0, 430.0, 440.0]) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'route nodes and cards line up at ${width}px, ${scale}x text',
        (tester) async {
          tester.view.physicalSize = Size(width, 844) * 3;
          tester.view.devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.light,
              home: KanaRouteScreen(contentLoader: testContentLoader),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final nodes = find.byType(RouteNode);
          final cards = find.byType(RouteStepCard);
          expect(nodes, findsNWidgets(2));
          expect(cards, findsNWidgets(2));

          // The circle itself, not the column: the connector widens nothing.
          Rect circle(int i) {
            final c = find.descendant(
              of: nodes.at(i),
              matching: find.byType(Container),
            );
            return tester.getRect(c.first);
          }

          final n1 = circle(0);
          final n2 = circle(1);
          expect(n1.center.dx, closeTo(n2.center.dx, 0.01));
          expect(n1.width, RouteNode.size);
          expect(n2.width, RouteNode.size);

          // The circles start at the content's left edge, like "TU RUTA".
          final label = tester.getRect(find.text('TU RUTA'));
          expect(n1.left, closeTo(label.left, 0.01));

          final c1 = tester.getRect(cards.at(0));
          final c2 = tester.getRect(cards.at(1));
          expect(c1.left, closeTo(c2.left, 0.01));
          expect(c1.right, closeTo(c2.right, 0.01));
          expect(c1.left, greaterThan(n1.right));

          // The connector spans from node 1 down to node 2 (same node column).
          final col1 = tester.getRect(nodes.at(0));
          final col2 = tester.getRect(nodes.at(1));
          expect(col1.left, closeTo(col2.left, 0.01));
          expect(col1.width, col2.width);
          expect(col1.bottom, closeTo(col2.top, 0.01));
        },
      );
    }
  }
}
