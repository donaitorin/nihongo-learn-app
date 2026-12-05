import 'package:flutter/painting.dart';

import 'app_colors.dart';

abstract final class AppRadii {
  static const double homeKanaCard = 24;
  static const double kanaMenuCard = 26;
  static const double levelCard = 20;
  static const double levelCode = 16;
  static const double box = 14;
  static const double appLogo = 10;
  static const double menuGlyph = 18;
  static const double pill = 999;
  static const double routeCard = 22;
  static const double summaryCard = 22;
  static const double activityCard = 20;
  static const double bubble = 18;
  static const double bubbleTail = 6;
  static const double tile = 12;
  static const double chip = 22;
}

abstract final class AppDecorations {
  static const double borderWidth = 2;

  static const inkBorder = Border.fromBorderSide(
    BorderSide(color: AppColors.ink, width: borderWidth),
  );

  /// Hard shadow of the signature look: offset (0, 5), no blur.
  static const hardShadow = [
    BoxShadow(color: AppColors.ink, offset: Offset(0, 5)),
  ];

  /// Smaller hard shadow used by cards inside a lesson chat.
  static const hardShadowSmall = [
    BoxShadow(color: AppColors.ink, offset: Offset(0, 4)),
  ];

  /// Even smaller one, for the reply chip and word cards.
  static const hardShadowTiny = [
    BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
  ];

  /// 3px ring in the accent color around a cell, no offset and no blur.
  static const ring = [BoxShadow(color: AppColors.accent, spreadRadius: 3)];

  /// The ink border alone, for `foregroundDecoration`. Children that fill or
  /// overflow a clipped card (tinted buttons, giant glyphs) would otherwise
  /// paint over the curved corners of a border drawn by [card].
  static BoxDecoration borderOverlay(double radius) => BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: inkBorder,
  );

  static BoxDecoration card({
    required Color color,
    required double radius,
    bool shadow = false,
    List<BoxShadow>? shadows,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: inkBorder,
    boxShadow: shadows ?? (shadow ? hardShadow : null),
  );
}
