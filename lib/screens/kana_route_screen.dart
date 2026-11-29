import 'package:flutter/material.dart';

import '../models/route_step.dart';
import '../navigation/step_navigation.dart';
import '../services/app_services.dart';
import '../services/content_loader.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_text.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/dashed_border.dart';
import '../widgets/load_error.dart';
import '../widgets/route_node.dart';
import '../widgets/route_step_card.dart';

/// The Kana learning path: one numbered list where lessons and practices mix.
class KanaRouteScreen extends StatefulWidget {
  const KanaRouteScreen({super.key, this.contentLoader});

  /// Defaults to the one in [AppServices]; tests pass their own.
  final ContentLoader? contentLoader;

  @override
  State<KanaRouteScreen> createState() => _KanaRouteScreenState();
}

class _KanaRouteScreenState extends State<KanaRouteScreen> {
  late final Future<LearningRoute> _route =
      (widget.contentLoader ?? AppServices.contentLoaderOf(context))
          .loadKanaRoute();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<LearningRoute>(
          future: _route,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              debugPrint('KanaRouteScreen: ${snapshot.error}');
              return const LoadError();
            }
            final route = snapshot.data;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  const _TopRow(),
                  const _Title(),
                  if (route != null) ...[
                    // TODO(progress): count finished steps once progress is
                    // stored. Needs a persistence dependency, so it is 0 now.
                    _RouteDivider(done: 0, total: route.steps.length),
                    _StepList(route: route, currentIndex: 0),
                  ],
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const BackCircleButton(semanticsLabel: 'Volver al inicio'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.kana,
            border: AppDecorations.inkBorder,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Text('PASO 0', style: AppText.eyebrow(color: AppColors.ink)),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text('Kana', style: AppText.display(40, height: 1)),
        Text(
          'Seguí la ruta en orden: aprendé y practicá',
          style: AppText.body(14, height: 1.4, color: AppColors.accent),
        ),
      ],
    );
  }
}

class _RouteDivider extends StatelessWidget {
  const _RouteDivider({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        spacing: 8,
        children: [
          Text(
            'TU RUTA',
            style: AppText.body(
              13,
              weight: FontWeight.w800,
              letterSpacing: 0.78,
            ),
          ),
          const Expanded(child: DashedLine(color: AppColors.dividerDash)),
          Text(
            '$done de $total',
            style: AppText.body(
              12,
              weight: FontWeight.w800,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

const double _nodeColumnWidth = RouteNode.size;
const double _nodeGap = 12;
const double _rowGap = 16;

class _StepList extends StatelessWidget {
  const _StepList({required this.route, required this.currentIndex});

  final LearningRoute route;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final steps = route.steps;
    // A Stack, not an IntrinsicHeight row: intrinsic sizing measures text
    // unwrapped and makes the cards overflow. The node column takes the height
    // of the card through top/bottom constraints instead. Both the column and
    // the stack are tight on width (stretch + passthrough), so every row has the
    // same node column and the same card edges whatever its content.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          Stack(
            fit: StackFit.passthrough,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: _nodeColumnWidth + _nodeGap,
                  bottom: _rowGap,
                ),
                child: RouteStepCard(
                  step: steps[i],
                  onTap: () => openStepTarget(context, steps[i].target.raw),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: _nodeColumnWidth,
                child: RouteNode(
                  number: i + 1,
                  current: i == currentIndex,
                  hasConnector: i < steps.length - 1,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
