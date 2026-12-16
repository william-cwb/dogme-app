import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/ui/auth/register/view_models/register_viewmodel.dart';
import 'package:dogme_app/ui/auth/register/widgets/register_screen.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/profile/view_models/profile_viewmodel.dart';
import 'package:dogme_app/ui/profile/widgets/partner_selection_screen.dart';
import 'package:dogme_app/ui/profile/widgets/profile_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';

class _TestAuthRepository extends AuthRepository {
  _TestAuthRepository({
    UserModel? initialUser,
    this.registerHandler,
    this.updateProfileHandler,
    this.loadTenantsHandler,
    this.joinTenantHandler,
    this.updateLangHandler,
  }) : _user =
           initialUser ??
           const UserModel(
             id: 'u-1',
             name: 'Carlos',
             email: 'carlos@example.com',
             phone: '+5511988887777',
           );

  UserModel? _user;
  final Future<Result<void>> Function()? registerHandler;
  final Future<Result<UserModel>> Function(UpdateProfileRequest)?
  updateProfileHandler;
  final Future<Result<List<TenantModel>>> Function()? loadTenantsHandler;
  final Future<Result<TenantModel>> Function(String)? joinTenantHandler;
  final Future<Result<void>> Function(String)? updateLangHandler;

  String? lastRegisteredName;
  String? lastRegisteredEmail;
  String? lastRegisteredPhone;
  String? lastRegisteredTenantCode;
  UpdateProfileRequest? lastProfileUpdate;

  @override
  bool get isAuthenticated => _user != null;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

  @override
  TenantModel? get currentTenant => null;

  @override
  Future<void> loadSession() async {}

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async => const Result.ok(null);

  @override
  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String? phone,
    String? tenantCode,
  }) async {
    if (registerHandler != null) {
      return registerHandler!();
    }
    lastRegisteredName = name;
    lastRegisteredEmail = email;
    lastRegisteredPhone = phone;
    lastRegisteredTenantCode = tenantCode;
    _user = UserModel(id: 'u-new', name: name, email: email, phone: phone);
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<UserModel>> updateProfile(UpdateProfileRequest request) async {
    lastProfileUpdate = request;
    if (updateProfileHandler != null) {
      return updateProfileHandler!(request);
    }
    _user = _user!.copyWith(
      name: request.name,
      phone: request.phone,
    );
    notifyListeners();
    return Result.ok(_user!);
  }

  @override
  Future<Result<List<TenantModel>>> loadAccessibleTenants() async {
    if (loadTenantsHandler != null) return loadTenantsHandler!();
    return const Result.ok([]);
  }

  @override
  Future<Result<TenantModel>> switchTenant(String tenantId) async {
    return const Result.error('Erro ao trocar');
  }

  @override
  Future<Result<TenantModel>> joinTenantByCode(String code) async {
    if (joinTenantHandler != null) return joinTenantHandler!(code);
    return const Result.error('Código inválido');
  }

  @override
  Future<Result<void>> updateLanguage(String lang) async {
    if (updateLangHandler != null) return updateLangHandler!(lang);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> logout() async {
    _user = null;
    notifyListeners();
    return const Result.ok(null);
  }
}

void main() {
  testWidgets('RegisterScreen valida senhas e registra nova conta', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    final viewModel = RegisterViewModel(authRepository: authRepo);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: RegisterScreen(viewModel: viewModel),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('register_name_field')),
      'Ana Silva',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_email_field')),
      'ana@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_phone_field')),
      '123',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_partner_code_field')),
      'PETCLUB',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_password_field')),
      'secret1234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_confirm_password_field')),
      'diferente',
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('register_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('register_submit_button')));
    await tester.pumpAndSettle();
    expect(authRepo.lastRegisteredEmail, isNull);
    expect(find.textContaining('E.164'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('register_phone_field')),
      '+5511999998888',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_confirm_password_field')),
      'secret1234',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('register_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('register_submit_button')));
    await tester.pumpAndSettle();

    expect(authRepo.lastRegisteredName, 'Ana Silva');
    expect(authRepo.lastRegisteredEmail, 'ana@example.com');
    expect(authRepo.lastRegisteredPhone, '+5511999998888');
    expect(authRepo.lastRegisteredTenantCode, 'PETCLUB');
  });

  testWidgets('ProfileScreen abre edição de perfil e atualiza nome e telefone', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    final localeController = LocaleController();
    final roleController = UserRoleModeController();
    final notifRepo = FakeNotificationRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepo,
      localeController: localeController,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
          ChangeNotifierProvider<LocaleController>.value(
            value: localeController,
          ),
          ChangeNotifierProvider<UserRoleModeController>.value(
            value: roleController,
          ),
          ChangeNotifierProvider<NotificationRepository>.value(
            value: notifRepo,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('pt', 'BR'),
          theme: AppTheme.lightTheme(),
          home: ProfileScreen(viewModel: viewModel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile_edit_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('profile_edit_name_field')),
      'Carlos Atualizado',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_edit_phone_field')),
      '+5511977776666',
    );
    await tester.tap(find.byKey(const ValueKey('profile_edit_save_button')));
    await tester.pumpAndSettle();

    expect(authRepo.lastProfileUpdate?.name, 'Carlos Atualizado');
    expect(authRepo.lastProfileUpdate?.phone, '+5511977776666');
    expect(find.text('Carlos Atualizado'), findsOneWidget);
    expect(find.text('+5511977776666'), findsOneWidget);
  });

  testWidgets(
    'RegisterScreen valida todos os campos, alterna visibilidade, exibe loading e erro',
    (tester) async {
      final completer = Completer<Result<void>>();
      final authRepo = _TestAuthRepository(
        registerHandler: () => completer.future,
      );
      final viewModel = RegisterViewModel(authRepository: authRepo);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: RegisterScreen(viewModel: viewModel),
        ),
      );

      // Submete vazio para validar todos os campos obrigatórios
      await tester.ensureVisible(
        find.byKey(const ValueKey('register_submit_button')),
      );
      await tester.tap(find.byKey(const ValueKey('register_submit_button')));
      await tester.pump();
      expect(find.text('Informe seu nome.'), findsOneWidget);
      expect(find.text('Informe seu e-mail.'), findsOneWidget);
      expect(find.text('Informe sua senha.'), findsOneWidget);

      // E-mail inválido e senha curta
      await tester.enterText(
        find.byKey(const ValueKey('register_name_field')),
        'Ana',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register_email_field')),
        'email-invalido',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register_password_field')),
        '123',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register_confirm_password_field')),
        '123',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('register_submit_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('register_submit_button')));
      await tester.pump();
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(
        find.text('A senha deve ter pelo menos 8 caracteres.'),
        findsOneWidget,
      );

      // Alterna visibilidade das duas senhas
      final toggles = find.byIcon(Icons.visibility_outlined);
      await tester.ensureVisible(toggles.first);
      await tester.pumpAndSettle();
      await tester.tap(toggles.first);
      await tester.pump();
      await tester.ensureVisible(find.byIcon(Icons.visibility_outlined).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.visibility_outlined).first);
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));

      // Preenche válido e entra em estado running
      await tester.enterText(
        find.byKey(const ValueKey('register_email_field')),
        'ana@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register_password_field')),
        'secret1234',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register_confirm_password_field')),
        'secret1234',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('register_submit_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('register_submit_button')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Conclui com erro -> exibe banner e limpa ao editar
      completer.complete(const Result.error('E-mail já cadastrado.'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('register_error_banner')),
        findsOneWidget,
      );
      expect(find.text('E-mail já cadastrado.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('register_name_field')),
        'Ana B',
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('register_error_banner')), findsNothing);

      // didUpdateWidget com novo ViewModel e botão Entrar
      final viewModel2 = RegisterViewModel(authRepository: authRepo);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: RegisterScreen(viewModel: viewModel2),
        ),
      );
      await tester.pump();
      await tester.ensureVisible(find.text('Entrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar'));
      await tester.pump();
    },
  );

  testWidgets(
    'ProfileScreen valida campos no sheet e exibe erro ao salvar',
    (tester) async {
      final authRepo = _TestAuthRepository(
        initialUser: const UserModel(
          id: 'u-1',
          name: 'Carlos',
          email: 'carlos@example.com',
          phone: '+5511988887777',
        ),
        updateProfileHandler: (_) async =>
            const Result.error('Falha ao atualizar perfil.'),
      );
      final localeController = LocaleController();
      final roleController = UserRoleModeController();
      final notifRepo = FakeNotificationRepository();
      final viewModel = ProfileViewModel(
        authRepository: authRepo,
        localeController: localeController,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: notifRepo,
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            home: ProfileScreen(
              viewModel: viewModel,
              avatarPicker: () async => XFile.fromData(
                Uint8List.fromList(
                  base64Decode(
                    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
                  ),
                ),
                name: 'avatar.png',
                mimeType: 'image/png',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('profile_edit_button')));
      await tester.pumpAndSettle();

      // Seleciona nova foto e depois remove
      await tester.tap(
        find.byKey(const ValueKey('profile_change_photo_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile_remove_photo_button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('profile_remove_photo_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile_remove_photo_button')),
        findsNothing,
      );

      // Valida nome vazio e telefone inválido
      await tester.enterText(
        find.byKey(const ValueKey('profile_edit_name_field')),
        '',
      );
      await tester.enterText(
        find.byKey(const ValueKey('profile_edit_phone_field')),
        '123',
      );
      await tester.tap(find.byKey(const ValueKey('profile_edit_save_button')));
      await tester.pump();
      expect(find.text('Informe seu nome.'), findsOneWidget);
      expect(find.textContaining('E.164'), findsOneWidget);

      // Preenche válido -> recebe erro e exibe SnackBar
      await tester.enterText(
        find.byKey(const ValueKey('profile_edit_name_field')),
        'Carlos',
      );
      await tester.enterText(
        find.byKey(const ValueKey('profile_edit_phone_field')),
        '+5511988887777',
      );
      await tester.tap(find.byKey(const ValueKey('profile_edit_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Falha ao atualizar perfil.'), findsOneWidget);

      // Troca de idioma com estado running (spinner)
      final langCompleter = Completer<Result<void>>();
      final langRepo = _TestAuthRepository(
        updateLangHandler: (_) => langCompleter.future,
      );
      final langVm = ProfileViewModel(
        authRepository: langRepo,
        localeController: localeController,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: langRepo),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: notifRepo,
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            home: ProfileScreen(viewModel: langVm),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_locale_selector')),
      );
      await tester.tap(find.text('EN'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      langCompleter.complete(const Result.ok(null));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'PartnerSelectionScreen exibe estado vazio, erro de carga, validação e loading de entrada',
    (tester) async {
      final joinCompleter = Completer<Result<TenantModel>>();
      final authRepo = _TestAuthRepository(
        loadTenantsHandler: () async =>
            const Result.error('Falha ao listar parceiros.'),
        joinTenantHandler: (_) => joinCompleter.future,
      );
      final localeController = LocaleController();
      final viewModel = ProfileViewModel(
        authRepository: authRepo,
        localeController: localeController,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            home: PartnerSelectionScreen(viewModel: viewModel),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Falha ao listar parceiros.'), findsOneWidget);
      expect(find.byType(Card), findsAtLeastNWidgets(2));

      // Valida código vazio
      await tester.ensureVisible(
        find.byKey(const ValueKey('partner_join_button')),
      );
      await tester.tap(find.byKey(const ValueKey('partner_join_button')));
      await tester.pump();
      expect(find.text('Informe o código do parceiro.'), findsOneWidget);

      // Submete código -> estado joining (spinner) -> erro
      await tester.enterText(
        find.byKey(const ValueKey('partner_code_field')),
        'INVALID',
      );
      await tester.tap(find.byKey(const ValueKey('partner_join_button')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      joinCompleter.complete(const Result.error('Código não encontrado.'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('partner_join_error_banner')),
        findsOneWidget,
      );
      expect(find.text('Código não encontrado.'), findsOneWidget);
    },
  );
}
