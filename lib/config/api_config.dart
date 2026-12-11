/// Configuração da API do Dogme carregada via `--dart-define-from-file=.env`
/// (ou `--dart-define=API_BASE_URL=...`).
///
/// Exemplos:
/// `flutter run --dart-define-from-file=.env`
/// `flutter build apk --dart-define-from-file=.env`
/// `flutter build ios --dart-define-from-file=.env`
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8001/api',
  );

  /// Idioma padrão da API e do app quando nenhum idioma está definido.
  static const String defaultLocale = String.fromEnvironment(
    'DEFAULT_LOCALE',
    defaultValue: 'es_MX',
  );

  static const Duration timeout = Duration(seconds: 15);
}
