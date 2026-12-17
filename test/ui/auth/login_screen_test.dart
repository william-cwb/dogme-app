import 'dart:async';

import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/auth/login/view_models/login_viewmodel.dart';
import 'package:dogme_app/ui/auth/login/widgets/login_screen.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/colors.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({
    this.loginHandler,
    bool initialized = true,
  }) : _isInitialized = initialized;

  Future<Result<void>> Function(String email, String password)? loginHandler;

  bool _isAuthenticated = false;
  bool _isInitialized;
  UserModel? _currentUser;
  TenantModel? _currentTenant;

  @override
  bool get isAuthenticated => _isAuthenticated;

  @override
  bool get isInitialized => _isInitialized;

  @override
  UserModel? get currentUser => _currentUser;

  @override
  TenantModel? get currentTenant => _currentTenant;

  @override
  Future<void> loadSession() async {
    _isInitialized = true;
    notifyListeners();
  }

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async {
    if (loginHandler != null) {
      final result = await loginHandler!(email, password);
      if (result is Ok<void>) {
        _setAuthenticated(email);
      }
      return result;
    }
    _setAuthenticated(email);
    return const Result.ok(null);
  }

  void _setAuthenticated(String email) {
    _isAuthenticated = true;
    _currentUser = UserModel(
      id: 'user-1',
      name: 'Ana Pet',
      email: email,
      lang: 'es_MX',
    );
    _currentTenant = const TenantModel(
      id: 'tenant-1',
      code: 'dogme-main',
      name: 'Dogme MX',
      isMain: true,
      colors: TenantColorOverrides(primary: Color(0xFF0D9488)),
    );
    notifyListeners();
  }

  @override
  Future<Result<void>> logout() async {
    _isAuthenticated = false;
    _currentUser = null;
    _currentTenant = null;
    notifyListeners();
    return const Result.ok(null);
  }
}

void main() {
  testWidgets('valida campos obrigatórios antes de executar o Command', (
    tester,
  ) async {
    var called = false;
    final repo = FakeAuthRepository(
      loginHandler: (_, _) async {
        called = true;
        return const Result.ok(null);
      },
    );
    final viewModel = LoginViewModel(authRepository: repo);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es', 'MX'),
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme(),
        home: LoginScreen(viewModel: viewModel),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pump();

    expect(called, isFalse);
    expect(find.text('Ingresa tu correo electrónico.'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña.'), findsOneWidget);
  });

  testWidgets('renderiza estado running e error do Command1 no LoginScreen', (
    tester,
  ) async {
    final completer = Completer<Result<void>>();
    final repo = FakeAuthRepository(
      loginHandler: (_, _) => completer.future,
    );
    final viewModel = LoginViewModel(authRepository: repo);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es', 'MX'),
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme(),
        home: LoginScreen(viewModel: viewModel),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'ana@dogme.pet',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pump();

    // Estado running do Command
    expect(viewModel.login.running, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Conclui com erro
    completer.complete(const Result.error('Credenciales inválidas.'));
    await tester.pumpAndSettle();

    expect(viewModel.login.running, isFalse);
    expect(viewModel.login.error, isTrue);
    expect(find.byKey(const ValueKey('login_error_banner')), findsOneWidget);
    expect(find.text('Credenciales inválidas.'), findsOneWidget);

    // Editar o campo limpa o erro do Command
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );
    await tester.pump();

    expect(viewModel.login.error, isFalse);
    expect(find.byKey(const ValueKey('login_error_banner')), findsNothing);
  });

  testWidgets('autentica, navega para HomeScreen e aplica cores do tenant', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final themeController = ThemeController();
    final localeController = LocaleController(
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );
    final roleController = UserRoleModeController(
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeController>.value(value: themeController),
          ChangeNotifierProvider<LocaleController>.value(
            value: localeController,
          ),
          ChangeNotifierProvider<UserRoleModeController>.value(
            value: roleController,
          ),
          ChangeNotifierProvider<AuthRepository>.value(value: repo),
          ChangeNotifierProvider<NotificationRepository>.value(
            value: FakeNotificationRepository(),
          ),
          ChangeNotifierProvider<ProviderRepository>.value(
            value: FakeProviderRepository(),
          ),
        ],
        child: const DogmeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'ana@dogme.pet',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Dogme MX'), findsAtLeastNWidgets(1));
    expect(find.byKey(const ValueKey('explore_search_field')), findsOneWidget);
    expect(
      themeController.lightTheme.colorScheme.primary,
      const Color(0xFF0D9488),
    );

    // Logout via aba Menu redireciona de volta para /login e reseta o tema
    await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile_logout_button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('profile_logout_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('login_submit_button')), findsOneWidget);
    expect(
      themeController.lightTheme.colorScheme.primary,
      AppColors.primary,
    );
  });

  testWidgets('valida e-mail inválido, alterna visibilidade e exibe esqueci senha', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final viewModel = LoginViewModel(authRepository: repo);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme(),
        home: LoginScreen(viewModel: viewModel),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('login_email_field')),
      'invalido',
    );
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('login_submit_button')));
    await tester.pump();
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);

    // Alterna visibilidade da senha
    await tester.tap(find.byKey(const ValueKey('login_toggle_password')));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Clica em Esqueci minha senha
    await tester.tap(find.byKey(const ValueKey('login_forgot_password_button')));
    await tester.pump();

    // Botão criar conta e didUpdateWidget com novo ViewModel
    await tester.ensureVisible(
      find.byKey(const ValueKey('login_create_account_button')),
    );
    await tester.tap(find.byKey(const ValueKey('login_create_account_button')));
    await tester.pump();

    final viewModel2 = LoginViewModel(authRepository: repo);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.lightTheme(),
        home: LoginScreen(viewModel: viewModel2),
      ),
    );
    await tester.pump();
  });

  testWidgets('permite alterar o idioma diretamente na tela de login', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    final localeController = LocaleController(
      initialLocale: AppLocale.esMx,
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );
    final viewModel = LoginViewModel(authRepository: repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<LocaleController>.value(
        value: localeController,
        child: ListenableBuilder(
          listenable: localeController,
          builder: (context, _) {
            return MaterialApp(
              locale: localeController.locale,
              supportedLocales: const [
                Locale('es', 'MX'),
                Locale('pt', 'BR'),
                Locale('en', 'US'),
              ],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: AppTheme.lightTheme(),
              home: LoginScreen(viewModel: viewModel),
            );
          },
        ),
      ),
    );

    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.byKey(const ValueKey('login_locale_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('login_locale_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('login_locale_option_pt_BR')));
    await tester.pumpAndSettle();

    expect(localeController.appLocale, AppLocale.ptBr);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
