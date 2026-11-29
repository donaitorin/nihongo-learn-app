import 'package:flutter/widgets.dart';

/// Whether the user asked for no animations (system setting).
bool reducedMotionOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// [ms] milliseconds, or zero when animations are disabled.
Duration motionDuration(BuildContext context, int ms) =>
    reducedMotionOf(context) ? Duration.zero : Duration(milliseconds: ms);
