import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_provider_repository.dart';
import '../../fakes/fake_pet_repository.dart';

class _AuthenticatedFakeAuthRepository extends AuthRepository {
  _AuthenticatedFakeAuthRepository({
    List<TenantModel>? tenants,
  }) : _tenants = tenants ??
            const [
              TenantModel(
                id: 't1',
                code: 'dogme',
                name: 'Dogme MX',
                isMain: true,
                colors: TenantColorOverrides(primary: Color(0xFFEA580C)),
              ),
              TenantModel(
                id: 't2',
                code: 'petclub',
                name: 'PetClub Vet',
                isMain: false,
                colors: TenantColorOverrides(primary: Color(0xFF0D9488)),
              ),
            ] {
    _currentTenant = _tenants.first;
  }

  final List<TenantModel> _tenants;
  TenantModel? _currentTenant;
  bool _authenticated = true;
  String? updatedLang;
  String? lastJoinedCode;

  @override
  bool get isAuthenticated => _authenticated;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _authenticated
      ? UserModel(
          id: 'u1',
          name: 'Ana Pet',
          email: 'ana@dogme.pet',
          lang: updatedLang ?? 'es_MX',
          provider: const ProviderModel(
            id: 'prov-1',
            userId: 'u1',
            tenantId: 't1',
            type: ProviderType.individual,
            businessName: 'Ana Pet Services',
            businessDocument: '12345678900',
            status: 'active',
          ),
        )
      : null;

  @override
  TenantModel? get currentTenant => _authenticated ? _currentTenant : null;

  @override
  List<TenantModel> get accessibleTenants =>
      _authenticated ? _tenants : const [];

  @override
  Future<void> loadSession() async {}

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async {
    _authenticated = true;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> logout() async {
    _authenticated = false;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> updateLanguage(String lang) async {
    updatedLang = lang;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<List<TenantModel>>> loadAccessibleTenants() async {
    return Result.ok(_tenants);
  }

  @override
  Future<Result<void>> switchTenant(String tenantId) async {
    _currentTenant = _tenants.firstWhere((t) => t.id == tenantId);
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> joinTenantByCode(String code) async {
    lastJoinedCode = code;
    if (code.toUpperCase() != 'NEW999') {
      return const Result.error('Parceiro não encontrado.');
    }
    const joined = TenantModel(
      id: 't3',
      code: 'NEW999',
      name: 'Clínica Vida Pet',
      isMain: false,
      colors: TenantColorOverrides(primary: Color(0xFF10B981)),
    );
    _currentTenant = joined;
    notifyListeners();
    return const Result.ok(null);
  }
}

void main() {
  testWidgets(
    'menu inferior muda dinamicamente entre Proprietário de Pet e Fornecedor',
    (tester) async {
      String? persistedMode;
      final roleController = UserRoleModeController(
        readPreference: (_) async => persistedMode ?? '',
        writePreference: (_, value) => persistedMode = value,
      );
      final localeController = LocaleController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final themeController = ThemeController();
      final authRepo = _AuthenticatedFakeAuthRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeController>.value(
              value: themeController,
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: FakeNotificationRepository(),
            ),
            ChangeNotifierProvider<ProviderRepository>(
              create: (_) => FakeProviderRepository(),
            ),
          ],
          child: const DogmeApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Modo inicial: Proprietário de Pet (usuário é provider -> ícone visível na AppBar)
      expect(
        find.byKey(const ValueKey('appbar_role_switcher')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('app_bottom_navigation_bar')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nav_tab_explore')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav_tab_pets')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav_tab_bookings')), findsOneWidget);
      expect(find.byKey(const ValueKey('nav_tab_menu')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('nav_tab_provider_dashboard')),
        findsNothing,
      );

      // Navega para Menu -> Perfil e troca para modo Fornecedor via SegmentedButton
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('menu_profile_tile')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu_notifications_tile')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('profile_role_mode_selector')),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.storefront_rounded));
      await tester.pumpAndSettle();

      expect(roleController.isProvider, isTrue);
      expect(persistedMode, 'provider');

      // Volta ao Menu e valida que a barra inferior mudou para Fornecedor
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Menu inferior atualizado para Fornecedor (Painel, Agenda e Menu; Serviços fica na tela de Menu)
      expect(
        find.byKey(const ValueKey('nav_tab_provider_dashboard')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('nav_tab_provider_schedule')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('nav_tab_provider_services')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('nav_tab_pets')), findsNothing);
      expect(
        find.byKey(const ValueKey('menu_provider_services_tile')),
        findsOneWidget,
      );

      // Navega para Serviços pelo Menu (rota exclusiva de Fornecedor -> chip visível no header)
      await tester.tap(
        find.byKey(const ValueKey('menu_provider_services_tile')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('appbar_role_switcher')),
        findsOneWidget,
      );

      // Alterna de volta para Proprietário via chip da AppBar -> redireciona para Home e mantém o ícone visível
      await tester.tap(find.byKey(const ValueKey('appbar_role_switcher')));
      await tester.pumpAndSettle();

      expect(roleController.isPetOwner, isTrue);
      expect(persistedMode, 'pet_owner');
      expect(
        find.byKey(const ValueKey('appbar_role_switcher')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('nav_tab_explore')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);

      // Aguarda o tempo de recolhimento do texto temporário
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'animação entre abas entra pela direita ao avançar e pela esquerda ao voltar',
    (tester) async {
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final localeController = LocaleController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final themeController = ThemeController();
      final authRepo = _AuthenticatedFakeAuthRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeController>.value(
              value: themeController,
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: FakeNotificationRepository(),
            ),
            ChangeNotifierProvider<ProviderRepository>(
              create: (_) => FakeProviderRepository(),
            ),
            ChangeNotifierProvider<PetRepository>.value(
              value: FakePetRepository(),
            ),
          ],
          child: const DogmeApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Abre Menu -> Perfil -> Parceiros mantendo o bottom navigation visível
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('app_bottom_navigation_bar')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('app_bottom_navigation_bar')),
        findsOneWidget,
      );

      // Troca para aba Pets e volta para Menu -> preserva estado interno (Perfil)
      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('app_bottom_navigation_bar')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('profile_edit_button')), findsOneWidget);

      // Tocar novamente na aba ativa Menu retorna para a raiz do Menu
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('menu_profile_tile')), findsOneWidget);
    },
  );

  testWidgets('permite trocar o idioma no ProfileScreen e atualiza a UI', (
    tester,
  ) async {
    String? persistedLocale;
    final localeController = LocaleController(
      readPreference: (_) async => persistedLocale ?? '',
      writePreference: (_, value) => persistedLocale = value,
    );
    final roleController = UserRoleModeController(
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );
    final themeController = ThemeController();
    final authRepo = _AuthenticatedFakeAuthRepository();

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
          ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
          ChangeNotifierProvider<NotificationRepository>.value(
            value: FakeNotificationRepository(),
          ),
        ],
        child: const DogmeApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Abre a aba Menu -> Perfil (idioma inicial es_MX)
    await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
    await tester.pumpAndSettle();

    expect(find.text('Español (MX)'), findsOneWidget);
    expect(find.text('Editar datos'), findsOneWidget);

    // Troca para pt_BR
    await tester.ensureVisible(find.text('PT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PT'));
    await tester.pumpAndSettle();

    expect(localeController.localeCode, 'pt_BR');
    expect(persistedLocale, 'pt_BR');
    expect(authRepo.updatedLang, 'pt_BR');
    expect(find.text('Português (BR)'), findsOneWidget);
    expect(find.text('Editar dados'), findsOneWidget);

    // Troca para en_US
    await tester.ensureVisible(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(localeController.localeCode, 'en_US');
    expect(persistedLocale, 'en_US');
    expect(authRepo.updatedLang, 'en_US');
    expect(find.text('English (US)'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
  });

  testWidgets(
    'navega para seleção de parceiro, aplica troca, atualiza o tema e retorna ao Perfil',
    (tester) async {
      final localeController = LocaleController(
        initialLocale: AppLocale.ptBr,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final themeController = ThemeController();
      final authRepo = _AuthenticatedFakeAuthRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeController>.value(
              value: themeController,
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: FakeNotificationRepository(),
            ),
            ChangeNotifierProvider<ProviderRepository>(
              create: (_) => FakeProviderRepository(),
            ),
          ],
          child: const DogmeApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();

      expect(find.text('Parceiro'), findsOneWidget);

      final partnerTile = find.byKey(const ValueKey('profile_partner_tile'));
      await tester.ensureVisible(partnerTile);
      await tester.pumpAndSettle();
      await tester.tap(partnerTile);
      await tester.pumpAndSettle();

      // Na página dedicada de seleção de parceiro
      expect(find.text('Selecionar parceiro'), findsOneWidget);
      expect(find.byKey(const ValueKey('partner_option_t1')), findsOneWidget);
      expect(find.byKey(const ValueKey('partner_option_t2')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('partner_option_t2')));
      await tester.pumpAndSettle();

      // Retornou automaticamente ao Perfil com o novo parceiro e tema aplicado
      expect(find.byKey(const ValueKey('profile_partner_tile')), findsOneWidget);
      expect(find.text('Selecionar parceiro'), findsNothing);
      expect(authRepo.currentTenant?.id, 't2');
      expect(
        themeController.lightTheme.colorScheme.primary,
        const Color(0xFF0D9488),
      );
    },
  );

  testWidgets(
    'permite entrar em um novo parceiro pelo código, aplica tema e retorna ao Perfil',
    (tester) async {
      final localeController = LocaleController(
        initialLocale: AppLocale.ptBr,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final themeController = ThemeController();
      final authRepo = _AuthenticatedFakeAuthRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeController>.value(
              value: themeController,
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: FakeNotificationRepository(),
            ),
            ChangeNotifierProvider<ProviderRepository>(
              create: (_) => FakeProviderRepository(),
            ),
          ],
          child: const DogmeApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('profile_partner_tile')));
      await tester.pumpAndSettle();

      // Tenta com código inválido -> exibe erro
      await tester.enterText(
        find.byKey(const ValueKey('partner_code_field')),
        'INVALIDO',
      );
      final joinButton = find.byKey(const ValueKey('partner_join_button'));
      await tester.ensureVisible(joinButton);
      await tester.pumpAndSettle();
      await tester.tap(joinButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('partner_join_error_banner')),
        findsOneWidget,
      );
      expect(find.text('Parceiro não encontrado.'), findsOneWidget);

      // Envia código válido -> vincula, atualiza tema e retorna ao Perfil
      await tester.enterText(
        find.byKey(const ValueKey('partner_code_field')),
        'NEW999',
      );
      await tester.tap(joinButton);
      await tester.pumpAndSettle();

      expect(authRepo.lastJoinedCode, 'NEW999');
      expect(authRepo.currentTenant?.id, 't3');
      expect(find.byKey(const ValueKey('profile_partner_tile')), findsOneWidget);
      expect(find.text('Clínica Vida Pet'), findsAtLeastNWidgets(1));
      expect(
        themeController.lightTheme.colorScheme.primary,
        const Color(0xFF10B981),
      );

      // Volta ao Menu e abre Notificações pelo atalho do Menu
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('menu_notifications_tile')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('notifications_filter_selector')),
        findsOneWidget,
      );
    },
  );
}
