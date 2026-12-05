import 'package:flutter/painting.dart';

import '../data/kana.dart';
import 'app_colors.dart';

/// Colors of the marks live here, not in `lib/data`.
extension KanaMarkColor on KanaMark {
  /// Fill of tiles and buttons that show a kana with this mark; white when
  /// there is none.
  Color get color => switch (this) {
    KanaMark.none => AppColors.white,
    KanaMark.tenten => AppColors.tenten,
    KanaMark.maru => AppColors.maru,
  };
}
