import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Controlador de tema do aplicativo (suporta light/dark e sobrescrita white-label por tenant).
class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  TenantColorOverrides? _tenantColors;

  ThemeMode get themeMode => _themeMode;
  TenantColorOverrides? get tenantColors => _tenantColors;

  ThemeData get lightTheme => AppTheme.lightTheme(overrides: _tenantColors);
  ThemeData get darkTheme => AppTheme.darkTheme(overrides: _tenantColors);

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void applyTenantColors(TenantColorOverrides? colors) {
    _tenantColors = colors;
    notifyListeners();
  }

  void resetTenantColors() {
    if (_tenantColors == null) return;
    _tenantColors = null;
    notifyListeners();
  }
}
