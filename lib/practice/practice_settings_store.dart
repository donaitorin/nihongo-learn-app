import 'package:flutter/foundation.dart';

import 'practice_settings.dart';

/// The practice settings of the session, shared by both syllabaries and both
/// modes (the option style is stored per mode inside [PracticeSettings]).
// TODO(settings): persist this across restarts once there is a settings store.
class PracticeSettingsStore extends ChangeNotifier {
  PracticeSettingsStore([this._settings = const PracticeSettings()]);

  PracticeSettings _settings;

  PracticeSettings get settings => _settings;

  /// Replaces the settings. It always notifies, even when nothing changed,
  /// because "Aplicar" restarts the round either way.
  void apply(PracticeSettings settings) {
    _settings = settings;
    notifyListeners();
  }

  /// A copy to edit in the sheet. The store is untouched until [PracticeSettingsDraft.apply].
  PracticeSettingsDraft draft() => PracticeSettingsDraft(this);
}

/// Settings being edited. Closing the sheet simply drops it, which discards
/// the changes.
class PracticeSettingsDraft extends ChangeNotifier {
  PracticeSettingsDraft(this._store) : _settings = _store.settings;

  final PracticeSettingsStore _store;
  PracticeSettings _settings;

  PracticeSettings get settings => _settings;

  void edit(PracticeSettings Function(PracticeSettings current) change) {
    _settings = change(_settings);
    notifyListeners();
  }

  /// Hands the draft to the store, which restarts the round.
  void apply() => _store.apply(_settings);
}
