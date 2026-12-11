import 'package:material_ui/material_ui.dart';

/// Paleta base white-label do Dogme (alinhada ao design system do dogme-web).
abstract final class AppColors {
  // Brand Primary (Dogme Orange)
  static const primary = Color(0xFFEA580C);
  static const primaryHover = Color(0xFFC2410C);
  static const primarySoft = Color(0xFFFFF7ED);
  static const primaryMuted = Color(0xFFFED7AA);
  static const onPrimary = Color(0xFFFFFFFF);

  // Brand Secondary (Deep Teal)
  static const secondary = Color(0xFF0D9488);
  static const secondaryHover = Color(0xFF0F766E);
  static const secondarySoft = Color(0xFFF0FDFA);
  static const onSecondary = Color(0xFFFFFFFF);

  // Brand Tertiary (Warm Amber)
  static const tertiary = Color(0xFFF59E0B);
  static const tertiarySoft = Color(0xFFFFFBEB);
  static const onTertiary = Color(0xFF0F172A);

  // Brand Neutral (Slate 900)
  static const neutral = Color(0xFF0F172A);

  // Light Surfaces & Ink
  static const surfacePageLight = Color(0xFFF8FAFC);
  static const surfaceCardLight = Color(0xFFFFFFFF);
  static const surfaceSubtleLight = Color(0xFFF1F5F9);
  static const inkPrimaryLight = Color(0xFF0F172A);
  static const inkSecondaryLight = Color(0xFF475569);
  static const inkMutedLight = Color(0xFF64748B);
  static const lineSubtleLight = Color(0xFFE2E8F0);
  static const lineStrongLight = Color(0xFFCBD5E1);

  // Dark Surfaces & Ink
  static const surfacePageDark = Color(0xFF0B1120);
  static const surfaceCardDark = Color(0xFF111827);
  static const surfaceSubtleDark = Color(0xFF1E293B);
  static const inkPrimaryDark = Color(0xFFF8FAFC);
  static const inkSecondaryDark = Color(0xFFCBD5E1);
  static const inkMutedDark = Color(0xFF94A3B8);
  static const lineSubtleDark = Color(0xFF1E293B);
  static const lineStrongDark = Color(0xFF334155);

  // Semantic Status
  static const success = Color(0xFF10B981);
  static const successSoft = Color(0xFFECFDF5);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFFFBEB);
  static const danger = Color(0xFFEF4444);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const dangerSoftDark = Color(0xFF3B1518);
  static const info = Color(0xFF0EA5E9);
  static const infoSoft = Color(0xFFF0F9FF);

  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: primarySoft,
    onPrimaryContainer: primaryHover,
    secondary: secondary,
    onSecondary: onSecondary,
    secondaryContainer: secondarySoft,
    onSecondaryContainer: secondaryHover,
    tertiary: tertiary,
    onTertiary: onTertiary,
    tertiaryContainer: tertiarySoft,
    onTertiaryContainer: neutral,
    error: danger,
    onError: Colors.white,
    errorContainer: dangerSoft,
    onErrorContainer: Color(0xFF991B1B),
    surface: surfacePageLight,
    onSurface: inkPrimaryLight,
    surfaceContainerLowest: surfaceCardLight,
    surfaceContainerLow: surfaceCardLight,
    surfaceContainer: surfaceSubtleLight,
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    onSurfaceVariant: inkSecondaryLight,
    outline: lineStrongLight,
    outlineVariant: lineSubtleLight,
    shadow: Color(0x140F172A),
    scrim: Color(0x660F172A),
    inverseSurface: neutral,
    onInverseSurface: surfacePageLight,
    inversePrimary: primaryMuted,
  );

  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFB923C),
    onPrimary: Color(0xFF1C0A00),
    primaryContainer: Color(0xFF431407),
    onPrimaryContainer: primaryMuted,
    secondary: Color(0xFF2DD4BF),
    onSecondary: Color(0xFF042F2E),
    secondaryContainer: Color(0xFF134E4A),
    onSecondaryContainer: Color(0xFFCCFBF1),
    tertiary: Color(0xFFFBBF24),
    onTertiary: Color(0xFF451A03),
    tertiaryContainer: Color(0xFF78350F),
    onTertiaryContainer: tertiarySoft,
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    errorContainer: dangerSoftDark,
    onErrorContainer: Color(0xFFFECACA),
    surface: surfacePageDark,
    onSurface: inkPrimaryDark,
    surfaceContainerLowest: Color(0xFF060A14),
    surfaceContainerLow: surfaceCardDark,
    surfaceContainer: surfaceSubtleDark,
    surfaceContainerHigh: Color(0xFF273549),
    surfaceContainerHighest: Color(0xFF334155),
    onSurfaceVariant: inkSecondaryDark,
    outline: lineStrongDark,
    outlineVariant: lineSubtleDark,
    shadow: Color(0x66000000),
    scrim: Color(0x99000000),
    inverseSurface: surfacePageLight,
    onInverseSurface: neutral,
    inversePrimary: primary,
  );

  /// Converte um hex CSS (`#EA580C` ou `EA580C`) em [Color].
  static Color? tryParseHex(String? hex) {
    if (hex == null) return null;
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6 && cleaned.length != 8) return null;
    final value = int.tryParse(
      cleaned.length == 6 ? 'FF$cleaned' : cleaned,
      radix: 16,
    );
    return value != null ? Color(value) : null;
  }

  /// Escolhe branco ou slate-900 para garantir bom contraste sobre [background].
  static Color contrastingOn(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : neutral;
  }
}

/// Tokens semânticos extras do Dogme acessíveis via `Theme.of(context).extension<DogmeColors>()`.
@immutable
class DogmeColors extends ThemeExtension<DogmeColors> {
  const DogmeColors({
    required this.surfaceCard,
    required this.surfaceSubtle,
    required this.inkMuted,
    required this.lineSubtle,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.infoSoft,
  });

  final Color surfaceCard;
  final Color surfaceSubtle;
  final Color inkMuted;
  final Color lineSubtle;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color info;
  final Color infoSoft;

  static const light = DogmeColors(
    surfaceCard: AppColors.surfaceCardLight,
    surfaceSubtle: AppColors.surfaceSubtleLight,
    inkMuted: AppColors.inkMutedLight,
    lineSubtle: AppColors.lineSubtleLight,
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    info: AppColors.info,
    infoSoft: AppColors.infoSoft,
  );

  static const dark = DogmeColors(
    surfaceCard: AppColors.surfaceCardDark,
    surfaceSubtle: AppColors.surfaceSubtleDark,
    inkMuted: AppColors.inkMutedDark,
    lineSubtle: AppColors.lineSubtleDark,
    success: Color(0xFF34D399),
    successSoft: Color(0xFF064E3B),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF78350F),
    info: Color(0xFF38BDF8),
    infoSoft: Color(0xFF0C4A6E),
  );

  @override
  DogmeColors copyWith({
    Color? surfaceCard,
    Color? surfaceSubtle,
    Color? inkMuted,
    Color? lineSubtle,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? info,
    Color? infoSoft,
  }) {
    return DogmeColors(
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      inkMuted: inkMuted ?? this.inkMuted,
      lineSubtle: lineSubtle ?? this.lineSubtle,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      info: info ?? this.info,
      infoSoft: infoSoft ?? this.infoSoft,
    );
  }

  @override
  DogmeColors lerp(ThemeExtension<DogmeColors>? other, double t) {
    if (other is! DogmeColors) return this;
    return DogmeColors(
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      lineSubtle: Color.lerp(lineSubtle, other.lineSubtle, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
    );
  }
}
