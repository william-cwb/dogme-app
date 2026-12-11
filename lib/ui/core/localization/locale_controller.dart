import 'package:material_ui/material_ui.dart';

import '../../../config/api_config.dart';
import '../../../utils/prefs.dart';

/// Idiomas suportados pelo Dogme App (padrão `es_MX`).
enum AppLocale {
  esMx(
    code: 'es_MX',
    locale: Locale('es', 'MX'),
    shortLabel: 'ES',
    nativeName: 'Español (MX)',
  ),
  ptBr(
    code: 'pt_BR',
    locale: Locale('pt', 'BR'),
    shortLabel: 'PT',
    nativeName: 'Português (BR)',
  ),
  enUs(
    code: 'en_US',
    locale: Locale('en', 'US'),
    shortLabel: 'EN',
    nativeName: 'English (US)',
  );

  const AppLocale({
    required this.code,
    required this.locale,
    required this.shortLabel,
    required this.nativeName,
  });

  final String code;
  final Locale locale;
  final String shortLabel;
  final String nativeName;

  static AppLocale fromCode(String? code) {
    return switch (code) {
      'pt_BR' || 'pt' => AppLocale.ptBr,
      'en_US' || 'en' => AppLocale.enUs,
      _ => AppLocale.esMx,
    };
  }

  static AppLocale? tryFromCode(String? code) {
    return switch (code) {
      'es_MX' => AppLocale.esMx,
      'pt_BR' => AppLocale.ptBr,
      'en_US' => AppLocale.enUs,
      _ => null,
    };
  }
}

/// Controla e persiste o idioma ativo do aplicativo (fallback `es_MX`).
class LocaleController extends ChangeNotifier {
  LocaleController({
    AppLocale? initialLocale,
    Future<String> Function(String key)? readPreference,
    void Function(String key, String value)? writePreference,
  }) : _appLocale =
           initialLocale ?? AppLocale.fromCode(ApiConfig.defaultLocale),
       _readPreference = readPreference ?? Prefs.getString,
       _writePreference = writePreference ?? Prefs.setString;

  static const _storageKey = 'dogme_app_locale';

  final Future<String> Function(String key) _readPreference;
  final void Function(String key, String value) _writePreference;

  AppLocale _appLocale;

  AppLocale get appLocale => _appLocale;
  Locale get locale => _appLocale.locale;
  String get localeCode => _appLocale.code;

  Future<void> loadSavedLocale() async {
    final stored = await _readPreference(_storageKey);
    final parsed = AppLocale.tryFromCode(stored);
    if (parsed != null && parsed != _appLocale) {
      _appLocale = parsed;
      notifyListeners();
    }
  }

  void setLocale(AppLocale nextLocale) {
    if (_appLocale == nextLocale) return;
    _appLocale = nextLocale;
    _writePreference(_storageKey, nextLocale.code);
    notifyListeners();
  }

  void syncFromUserLang(String? lang) {
    final parsed = AppLocale.tryFromCode(lang);
    if (parsed == null) return;
    setLocale(parsed);
  }
}
