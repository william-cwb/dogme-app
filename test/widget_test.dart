import 'package:dogme_app/ui/core/themes/colors.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AppTheme aplica paleta padrão e sobrescrita white-label do tenant', () {
    final defaultTheme = AppTheme.lightTheme();
    expect(defaultTheme.colorScheme.primary, AppColors.primary);
    expect(defaultTheme.extension<DogmeColors>(), isNotNull);

    final customTheme = AppTheme.lightTheme(
      overrides: TenantColorOverrides.fromJson({
        'primary': '#0D9488',
        'secondary': '#EA580C',
      }),
    );
    expect(customTheme.colorScheme.primary, const Color(0xFF0D9488));
    expect(customTheme.colorScheme.secondary, const Color(0xFFEA580C));
  });
}
