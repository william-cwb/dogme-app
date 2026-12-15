import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/menu/view_models/menu_viewmodel.dart';
import 'package:dogme_app/ui/menu/widgets/menu_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';

class _MenuAuthRepository extends AuthRepository {
  _MenuAuthRepository(this._user);

  final UserModel _user;

  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

  @override
  TenantModel? get currentTenant => const TenantModel(
    id: 't-1',
    code: 'DOGME',
    name: 'Dogme MX',
    isMain: true,
  );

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
  Widget buildMenu({
    required UserModel user,
    AppRoleMode mode = AppRoleMode.petOwner,
    int unreadCount = 0,
  }) {
    final authRepo = _MenuAuthRepository(user);
    final roleController = UserRoleModeController(
      initialMode: mode,
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );
    final notifRepo = FakeNotificationRepository(
      initialUnreadCount: unreadCount,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
        ChangeNotifierProvider<UserRoleModeController>.value(
          value: roleController,
        ),
        ChangeNotifierProvider<NotificationRepository>.value(value: notifRepo),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        home: MenuScreen(
          viewModel: MenuViewModel(authRepository: authRepo),
        ),
      ),
    );
  }

  const sampleProvider = ProviderModel(
    id: 'prov-1',
    userId: 'u-owner',
    tenantId: 't-1',
    type: ProviderType.organization,
    businessName: 'Clínica Pet',
    businessDocument: '12345678000199',
    status: 'active',
  );

  testWidgets(
    'exibe configurações do fornecedor apenas para owner no modo fornecedor',
    (tester) async {
      await tester.pumpWidget(
        buildMenu(
          user: const UserModel(
            id: 'u-owner',
            name: 'Owner',
            email: 'owner@example.com',
            provider: sampleProvider,
          ),
          mode: AppRoleMode.provider,
          unreadCount: 3,
        ),
      );

      expect(
        find.byKey(const ValueKey('menu_provider_services_tile')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsNothing,
      );
      expect(find.text('3'), findsOneWidget);
    },
  );

  testWidgets(
    'oculta configurações do fornecedor para membro não-owner (manager/staff)',
    (tester) async {
      await tester.pumpWidget(
        buildMenu(
          user: const UserModel(
            id: 'u-manager',
            name: 'Manager',
            email: 'manager@example.com',
            provider: sampleProvider,
          ),
          mode: AppRoleMode.provider,
        ),
      );

      expect(
        find.byKey(const ValueKey('menu_provider_services_tile')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'exibe tornar-se fornecedor para usuário comum e oculta para master',
    (tester) async {
      await tester.pumpWidget(
        buildMenu(
          user: const UserModel(
            id: 'u-user',
            name: 'Tutor',
            email: 'tutor@example.com',
            role: 'user',
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        buildMenu(
          user: const UserModel(
            id: 'u-master',
            name: 'Master',
            email: 'master@example.com',
            role: 'master',
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsNothing,
      );
    },
  );
}
