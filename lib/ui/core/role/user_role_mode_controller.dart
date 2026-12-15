import 'package:flutter/foundation.dart';

import '../../../utils/prefs.dart';

/// Modo de atuação do usuário no aplicativo.
enum AppRoleMode {
  petOwner('pet_owner'),
  provider('provider');

  const AppRoleMode(this.storageValue);

  final String storageValue;

  static AppRoleMode fromStorage(String? value) {
    return switch (value) {
      'provider' => AppRoleMode.provider,
      _ => AppRoleMode.petOwner,
    };
  }
}

/// Controla e persiste se o usuário está navegando como proprietário de pet ou fornecedor.
class UserRoleModeController extends ChangeNotifier {
  UserRoleModeController({
    AppRoleMode initialMode = AppRoleMode.petOwner,
    Future<String> Function(String key)? readPreference,
    void Function(String key, String value)? writePreference,
  }) : _mode = initialMode,
       _readPreference = readPreference ?? Prefs.getString,
       _writePreference = writePreference ?? Prefs.setString;

  static const _storageKey = 'dogme_user_role_mode';

  final Future<String> Function(String key) _readPreference;
  final void Function(String key, String value) _writePreference;

  AppRoleMode _mode;
  DateTime? _lastModeChangedAt;

  AppRoleMode get mode => _mode;
  bool get isPetOwner => _mode == AppRoleMode.petOwner;
  bool get isProvider => _mode == AppRoleMode.provider;
  DateTime? get lastModeChangedAt => _lastModeChangedAt;

  Future<void> loadSavedMode() async {
    final stored = await _readPreference(_storageKey);
    if (stored.isEmpty) return;

    final parsed = AppRoleMode.fromStorage(stored);
    if (parsed != _mode) {
      _mode = parsed;
      notifyListeners();
    }
  }

  void setMode(AppRoleMode nextMode) {
    if (_mode == nextMode) return;
    _mode = nextMode;
    _lastModeChangedAt = DateTime.now();
    _writePreference(_storageKey, nextMode.storageValue);
    notifyListeners();
  }

  void toggleMode() {
    setMode(isPetOwner ? AppRoleMode.provider : AppRoleMode.petOwner);
  }
}
