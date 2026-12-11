import 'package:material_ui/material_ui.dart';

/// Dimensões responsivas no padrão do Flutter Compass App.
abstract final class Dimens {
  const Dimens();

  /// Espaçamento horizontal padrão entre elementos.
  static const paddingHorizontal = 20.0;

  /// Espaçamento vertical padrão entre elementos.
  static const paddingVertical = 20.0;

  /// Raios de borda padronizados.
  static const radiusSm = 8.0;
  static const radiusMd = 12.0;
  static const radiusLg = 16.0;
  static const radiusXl = 24.0;

  /// Largura máxima de formulários centralizados (ex.: login em tablets/desktop).
  static const maxFormWidth = 440.0;

  /// Padding horizontal das bordas da tela.
  double get paddingScreenHorizontal;

  /// Padding vertical das bordas da tela.
  double get paddingScreenVertical;

  EdgeInsets get edgeInsetsScreenHorizontal =>
      EdgeInsets.symmetric(horizontal: paddingScreenHorizontal);

  EdgeInsets get edgeInsetsScreenSymmetric => EdgeInsets.symmetric(
    horizontal: paddingScreenHorizontal,
    vertical: paddingScreenVertical,
  );

  static const Dimens desktop = _DimensDesktop();
  static const Dimens mobile = _DimensMobile();

  /// Retorna as dimensões adequadas para o tamanho atual da tela.
  factory Dimens.of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 600 ? desktop : mobile;
  }
}

final class _DimensMobile extends Dimens {
  const _DimensMobile();

  @override
  double get paddingScreenHorizontal => Dimens.paddingHorizontal;

  @override
  double get paddingScreenVertical => Dimens.paddingVertical;
}

final class _DimensDesktop extends Dimens {
  const _DimensDesktop();

  @override
  double get paddingScreenHorizontal => 48.0;

  @override
  double get paddingScreenVertical => 40.0;
}
