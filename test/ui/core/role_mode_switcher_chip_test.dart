import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/ui/role_mode_switcher_chip.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _FakeAuthRepo extends AuthRepository {
  _FakeAuthRepo(this._user);

  final UserModel _user;

  @override
  bool get isAuthenticated => true;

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
  Future<Result<void>> logout() async => const Result.ok(null);
}

void main() {
  Widget buildSubject({
    required UserModel user,
    required UserRoleModeController roleController,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthRepository>.value(
          value: _FakeAuthRepo(user),
        ),
        ChangeNotifierProvider<UserRoleModeController>.value(
          value: roleController,
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          appBar: AppBar(
            actions: const [
              RoleModeSwitcherChip(
                labelDisplayDuration: Duration(milliseconds: 800),
                animationDuration: Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('não exibe o switcher se o usuário não for provider', (
    tester,
  ) async {
    final roleController = UserRoleModeController(
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );

    await tester.pumpWidget(
      buildSubject(
        user: const UserModel(
          id: 'u1',
          name: 'Tutor',
          email: 'tutor@example.com',
        ),
        roleController: roleController,
      ),
    );

    expect(find.byKey(const ValueKey('appbar_role_switcher')), findsNothing);
  });

  testWidgets(
    'exibe apenas o ícone quando isPetOwner (sendo provider), expande texto ao trocar e recolhe de volta para somente ícone',
    (tester) async {
      final roleController = UserRoleModeController(
        initialMode: AppRoleMode.petOwner,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );

      await tester.pumpWidget(
        buildSubject(
          user: const UserModel(
            id: 'u1',
            name: 'Prestador',
            email: 'prov@example.com',
            provider: ProviderModel(
              id: 'prov-1',
              userId: 'u1',
              tenantId: 't-1',
              type: ProviderType.individual,
              businessName: 'Prestador Pet',
              businessDocument: '12345678900',
              status: 'active',
            ),
          ),
          roleController: roleController,
        ),
      );

      // Visível mesmo em isPetOwner, mas em repouso mostra somente o ícone em formato perfeitamente circular (36x36)
      final switcherFinder = find.byKey(const ValueKey('appbar_role_switcher'));
      expect(switcherFinder, findsOneWidget);
      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsNothing,
      );
      final idleSize = tester.getSize(switcherFinder);
      expect(idleSize.width, 36.0);
      expect(idleSize.height, 36.0);

      // Toca para alternar para Provedor -> expande temporariamente mostrando o texto
      await tester.tap(switcherFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(roleController.isProvider, isTrue);
      expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsOneWidget,
      );
      expect(tester.getSize(switcherFinder).width, greaterThan(36.0));

      // Aguarda o tempo de exibição + recolhimento -> volta a ser círculo 36x36 somente com ícone
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsNothing,
      );
      final collapsedSize = tester.getSize(switcherFinder);
      expect(collapsedSize.width, 36.0);
      expect(collapsedSize.height, 36.0);

      // Toca novamente para voltar a Dono de Pet -> expande e depois recolhe
      await tester.tap(switcherFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(roleController.isPetOwner, isTrue);
      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsOneWidget,
      );

      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('appbar_role_switcher_label')),
        findsNothing,
      );
      expect(tester.getSize(switcherFinder), const Size(36.0, 36.0));
    },
  );
}
