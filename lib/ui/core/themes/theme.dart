import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'dimens.dart';

/// Paleta dinâmica enviada pelo tenant (`tenant.colors`) para personalização white-label.
@immutable
class TenantColorOverrides {
  const TenantColorOverrides({
    this.primary,
    this.secondary,
    this.tertiary,
    this.neutral,
  });

  final Color? primary;
  final Color? secondary;
  final Color? tertiary;
  final Color? neutral;

  factory TenantColorOverrides.fromJson(Map<String, dynamic> json) {
    return TenantColorOverrides(
      primary: AppColors.tryParseHex(json['primary'] as String?),
      secondary: AppColors.tryParseHex(json['secondary'] as String?),
      tertiary: AppColors.tryParseHex(json['tertiary'] as String?),
      neutral: AppColors.tryParseHex(json['neutral'] as String?),
    );
  }
}

/// Definição central de temas claro/escuro do Dogme, com suporte a sobrescrita white-label.
abstract final class AppTheme {
  static const _textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.2,
    ),
    headlineMedium: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.25,
    ),
    headlineSmall: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.3,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.4,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
    ),
  );

  static ThemeData lightTheme({TenantColorOverrides? overrides}) {
    final scheme = _applyOverrides(AppColors.lightColorScheme, overrides);
    return _buildTheme(
      colorScheme: scheme,
      dogmeColors: DogmeColors.light,
    );
  }

  static ThemeData darkTheme({TenantColorOverrides? overrides}) {
    final scheme = _applyOverrides(AppColors.darkColorScheme, overrides);
    return _buildTheme(
      colorScheme: scheme,
      dogmeColors: DogmeColors.dark,
    );
  }

  static ColorScheme _applyOverrides(
    ColorScheme base,
    TenantColorOverrides? overrides,
  ) {
    if (overrides == null) return base;

    final primary = overrides.primary ?? base.primary;
    final secondary = overrides.secondary ?? base.secondary;
    final tertiary = overrides.tertiary ?? base.tertiary;

    return base.copyWith(
      primary: primary,
      onPrimary: overrides.primary != null
          ? AppColors.contrastingOn(primary)
          : base.onPrimary,
      primaryContainer: overrides.primary != null
          ? primary.withValues(
              alpha: base.brightness == Brightness.light ? 0.12 : 0.24,
            )
          : base.primaryContainer,
      onPrimaryContainer: overrides.primary != null
          ? primary
          : base.onPrimaryContainer,
      secondary: secondary,
      onSecondary: overrides.secondary != null
          ? AppColors.contrastingOn(secondary)
          : base.onSecondary,
      tertiary: tertiary,
      onTertiary: overrides.tertiary != null
          ? AppColors.contrastingOn(tertiary)
          : base.onTertiary,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
  }) {
    final isLight = colorScheme.brightness == Brightness.light;
    final borderRadius = BorderRadius.circular(Dimens.radiusMd);

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: _textTheme.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      extensions: [dogmeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: dogmeColors.surfaceCard,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: dogmeColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusLg),
          side: BorderSide(color: dogmeColors.lineSubtle),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: dogmeColors.lineSubtle,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight
            ? dogmeColors.surfaceCard
            : dogmeColors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: _textTheme.bodyMedium?.copyWith(
          color: dogmeColors.inkMuted,
        ),
        labelStyle: _textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: _textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
        ),
        errorStyle: _textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.75),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: colorScheme.error, width: 1.75),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.primary.withValues(alpha: 0.5),
          disabledForegroundColor: colorScheme.onPrimary.withValues(alpha: 0.8),
          minimumSize: const Size(double.infinity, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.onSurface,
          minimumSize: const Size(double.infinity, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          textStyle: _textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: _textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.radiusSm),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        extendedTextStyle: _textTheme.labelLarge,
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: _textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dogmeColors.surfaceCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary, size: 24);
          }
          return IconThemeData(color: dogmeColors.inkMuted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            );
          }
          return _textTheme.labelSmall?.copyWith(
            color: dogmeColors.inkMuted,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primaryContainer;
            }
            return dogmeColors.surfaceCard;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return colorScheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: dogmeColors.lineSubtle),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimens.radiusMd),
            ),
          ),
          textStyle: WidgetStatePropertyAll(_textTheme.labelLarge),
        ),
      ),
    );
  }
}
