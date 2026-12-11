import 'package:material_ui/material_ui.dart';

/// Textos localizados do Dogme App com fallback padrão em `es_MX`.
class AppStrings {
  const AppStrings._(this.localeCode);

  final String localeCode;

  static AppStrings of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return fromLocale(locale);
  }

  static AppStrings fromLocale(Locale? locale) {
    final code = switch (locale?.languageCode) {
      'pt' => 'pt_BR',
      'en' => 'en_US',
      _ => 'es_MX',
    };
    return AppStrings._(code);
  }

  static AppStrings fromCode(String? code) {
    return switch (code) {
      'pt_BR' => const AppStrings._('pt_BR'),
      'en_US' => const AppStrings._('en_US'),
      _ => const AppStrings._('es_MX'),
    };
  }

  String _t({
    required String esMx,
    required String ptBr,
    required String enUs,
  }) {
    return switch (localeCode) {
      'pt_BR' => ptBr,
      'en_US' => enUs,
      _ => esMx,
    };
  }

  String get appName => 'Dogme';

  String get loginTitle => _t(
    esMx: 'Bienvenido de nuevo',
    ptBr: 'Bem-vindo de volta',
    enUs: 'Welcome back',
  );

  String get loginSubtitle => _t(
    esMx: 'Inicia sesión para cuidar a tu mascota con los mejores especialistas.',
    ptBr: 'Entre para cuidar do seu pet com os melhores especialistas.',
    enUs: 'Sign in to care for your pet with trusted specialists.',
  );

  String get emailLabel => _t(
    esMx: 'Correo electrónico',
    ptBr: 'E-mail',
    enUs: 'Email',
  );

  String get emailHint => 'nombre@ejemplo.com';

  String get emailRequired => _t(
    esMx: 'Ingresa tu correo electrónico.',
    ptBr: 'Informe seu e-mail.',
    enUs: 'Enter your email address.',
  );

  String get emailInvalid => _t(
    esMx: 'Ingresa un correo electrónico válido.',
    ptBr: 'Informe um e-mail válido.',
    enUs: 'Enter a valid email address.',
  );

  String get passwordLabel => _t(
    esMx: 'Contraseña',
    ptBr: 'Senha',
    enUs: 'Password',
  );

  String get passwordHint => '••••••••';

  String get passwordRequired => _t(
    esMx: 'Ingresa tu contraseña.',
    ptBr: 'Informe sua senha.',
    enUs: 'Enter your password.',
  );

  String get forgotPassword => _t(
    esMx: '¿Olvidaste tu contraseña?',
    ptBr: 'Esqueceu sua senha?',
    enUs: 'Forgot password?',
  );

  String get forgotPasswordSoon => _t(
    esMx: 'Recuperación de contraseña próximamente.',
    ptBr: 'Recuperação de senha em breve.',
    enUs: 'Password recovery coming soon.',
  );

  String get loginButton => _t(
    esMx: 'Iniciar sesión',
    ptBr: 'Entrar',
    enUs: 'Sign in',
  );

  String get loggingIn => _t(
    esMx: 'Iniciando sesión...',
    ptBr: 'Entrando...',
    enUs: 'Signing in...',
  );

  String get loginGenericError => _t(
    esMx: 'No se pudo iniciar sesión. Intenta nuevamente.',
    ptBr: 'Não foi possível entrar. Tente novamente.',
    enUs: 'Could not sign in. Please try again.',
  );

  String get showPasswordTooltip => _t(
    esMx: 'Mostrar contraseña',
    ptBr: 'Mostrar senha',
    enUs: 'Show password',
  );

  String get hidePasswordTooltip => _t(
    esMx: 'Ocultar contraseña',
    ptBr: 'Ocultar senha',
    enUs: 'Hide password',
  );

  String get noAccountPrompt => _t(
    esMx: '¿Aún no tienes cuenta?',
    ptBr: 'Ainda não tem conta?',
    enUs: "Don't have an account?",
  );

  String get createAccount => _t(
    esMx: 'Crear cuenta',
    ptBr: 'Criar conta',
    enUs: 'Sign up',
  );

  String get createAccountSoon => _t(
    esMx: 'Registro de cuenta próximamente.',
    ptBr: 'Cadastro de conta em breve.',
    enUs: 'Account registration coming soon.',
  );

  String get homeGreeting => _t(
    esMx: 'Hola,',
    ptBr: 'Olá,',
    enUs: 'Hello,',
  );

  String get activeBrandLabel => _t(
    esMx: 'Marca activa',
    ptBr: 'Marca ativa',
    enUs: 'Active brand',
  );

  String get logoutButton => _t(
    esMx: 'Cerrar sesión',
    ptBr: 'Sair',
    enUs: 'Sign out',
  );
}
