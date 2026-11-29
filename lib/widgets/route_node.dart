import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';

/// Numbered circle of a route step, with the dashed connector going down to
/// the next step unless it is the last one.
class RouteNode extends StatelessWidget {
  const RouteNode({
    super.key,
    required this.number,
    required this.current,
    required this.hasConnector,
  });

  /// Width of the node column, which is also the circle's diameter.
  static const double size = 40;

  final int number;

  /// The step to do next: filled with ink.
  final bool current;
  final bool hasConnector;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        child: Column(
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: current ? AppColors.ink : AppColors.white,
                shape: BoxShape.circle,
                border: current ? null : AppDecorations.inkBorder,
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1,
                child: Text(
                  '$number',
                  style: AppText.display(
                    18,
                    height: 1,
                    color: current ? AppColors.n5 : AppColors.ink,
                  ),
                ),
              ),
            ),
            if (hasConnector)
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: CustomPaint(
                    size: Size(3, double.infinity),
                    painter: _VerticalDashes(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VerticalDashes extends CustomPainter {
  const _VerticalDashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 3;
    for (var y = 0.0; y < size.height; y += 9) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + 5).clamp(0, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_VerticalDashes old) => false;
}
