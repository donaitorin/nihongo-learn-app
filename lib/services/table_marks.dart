import 'package:flutter/foundation.dart';

import '../data/kana.dart';

/// Which marked rows the practice tables show. One instance is shared by the
/// Hiragana and Katakana screens during the session.
// TODO(settings): persist this across restarts once there is a settings store.
class TableMarks extends ChangeNotifier {
  TableMarks({bool tenten = false, bool maru = false})
    : _tenten = tenten,
      _maru = maru;

  bool _tenten;
  bool _maru;

  bool get tenten => _tenten;
  bool get maru => _maru;

  /// Whether the toggle for [mark] is on. [KanaMark.none] is always on.
  bool isOn(KanaMark mark) => switch (mark) {
    KanaMark.none => true,
    KanaMark.tenten => _tenten,
    KanaMark.maru => _maru,
  };

  void toggle(KanaMark mark) {
    switch (mark) {
      case KanaMark.tenten:
        _tenten = !_tenten;
      case KanaMark.maru:
        _maru = !_maru;
      case KanaMark.none:
        return;
    }
    notifyListeners();
  }
}
