import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/provider/manage/view_models/provider_manage_viewmodel.dart';
import 'package:dogme_app/ui/provider/manage/widgets/provider_manage_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _TestAuthRepository extends AuthRepository {
  _TestAuthRepository(this._user);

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
  Widget buildApp({
    required ProviderModel provider,
    List<ProviderMemberModel> members = const [],
    List<ProviderLocationModel> locations = const [],
    List<ProviderMemberInvitationModel> memberInvitations = const [],
  }) {
    final authRepo = _TestAuthRepository(
      UserModel(
        id: 'u-1',
        name: 'Owner',
        email: 'owner@example.com',
        provider: provider,
      ),
    );
    final providerRepo = FakeProviderRepository(
      initialProvider: provider,
      initialMembers: members,
      initialLocations: locations,
      initialMemberInvitations: memberInvitations,
    );
    final roleController = UserRoleModeController(
      initialMode: AppRoleMode.provider,
      readPreference: (_) async => '',
      writePreference: (_, _) {},
    );
    final notifRepo = FakeNotificationRepository();
    final vm = ProviderManageViewModel(
      providerRepository: providerRepo,
      authRepository: authRepo,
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
        home: ProviderManageScreen(viewModel: vm),
      ),
    );
  }

  testWidgets(
    'estabelecimento adiciona local e gerencia equipe (convite, papel manager/staff, licença e status)',
    (tester) async {
      const provider = ProviderModel(
        id: 'prov-org',
        userId: 'u-1',
        tenantId: 't-1',
        type: ProviderType.organization,
        businessName: 'Clínica Vet Vida',
        businessDocument: '12345678000199',
        status: 'active',
      );
      const existingMember = ProviderMemberModel(
        id: 'mem-1',
        providerId: 'prov-org',
        userId: 'u-2',
        role: ProviderMemberRole.staff,
        professionalLicense: 'CRMV-100',
        status: 'active',
        userName: 'Dra. Beatriz',
        userEmail: 'bia@example.com',
      );

      await tester.pumpWidget(
        buildApp(provider: provider, members: const [existingMember]),
      );
      await tester.pumpAndSettle();

      // Abre aba Locations
      await tester.tap(find.text('Locations'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('provider_locations_empty_state')),
        findsOneWidget,
      );

      // Adiciona um local
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_add_location_fab')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('location_name_field')),
        'Unidade Centro',
      );
      await tester.enterText(
        find.byKey(const ValueKey('location_street_field')),
        'Av. Reforma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('location_city_field')),
        'CDMX',
      );
      await tester.enterText(
        find.byKey(const ValueKey('location_state_field')),
        'CDMX',
      );
      await tester.enterText(
        find.byKey(const ValueKey('location_postal_code_field')),
        '06600',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('location_save_button')),
      );
      await tester.tap(find.byKey(const ValueKey('location_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Unidade Centro'), findsOneWidget);

      // Volta ao hub e abre tela Team (visível para organization)
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();

      expect(find.text('Dra. Beatriz'), findsOneWidget);
      expect(find.text('CRMV-100'), findsOneWidget);

      // Inativa membro pelo botão rápido
      await tester.tap(
        find.byKey(const ValueKey('provider_member_toggle_mem-1')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inactive'), findsOneWidget);

      // Edita membro: muda role para Manager, altera licença e reativa
      await tester.tap(
        find.byKey(const ValueKey('provider_member_edit_mem-1')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manager'));
      await tester.enterText(
        find.byKey(const ValueKey('edit_member_license_field')),
        'CRMV-999',
      );
      await tester.tap(
        find.byKey(const ValueKey('edit_member_active_switch')),
      );
      await tester.tap(find.byKey(const ValueKey('edit_member_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Manager'), findsOneWidget);
      expect(find.text('CRMV-999'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      // Convida novo membro
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_invite_member_fab')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('invite_member_email_field')),
        'novo@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('invite_member_license_field')),
        'CRMV-202',
      );
      await tester.tap(find.byKey(const ValueKey('invite_member_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('novo@example.com'), findsOneWidget);
    },
  );

  testWidgets('prestador individual não exibe a aba Team', (tester) async {
    const provider = ProviderModel(
      id: 'prov-ind',
      userId: 'u-1',
      tenantId: 't-1',
      type: ProviderType.individual,
      businessName: 'João Passeador',
      businessDocument: '12345678900',
      status: 'active',
    );

    await tester.pumpWidget(buildApp(provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('Locations'), findsOneWidget);
    expect(find.text('Team'), findsNothing);
  });

  test('UserModel.fromJson valida objeto provider inteiro e restringe canManageProvider ao owner', () {
    final providerJson = {
      'id': 'prov-1',
      'user_id': 'u-owner',
      'tenant_id': 't-1',
      'type': 'organization',
      'business_name': 'Clínica',
      'business_document': '12345678000199',
      'status': 'active',
    };

    final owner = UserModel.fromJson({
      'id': 'u-owner',
      'name': 'Dono',
      'email': 'owner@example.com',
      'provider': providerJson,
    });

    final manager = UserModel.fromJson({
      'id': 'u-mgr',
      'name': 'Gerente',
      'email': 'mgr@example.com',
      'provider': providerJson,
    });

    expect(owner.provider?.id, 'prov-1');
    expect(owner.provider?.userId, owner.id);
    expect(owner.canUseProviderMode, isTrue);
    expect(owner.canManageProvider, isTrue);

    expect(manager.provider?.id, 'prov-1');
    expect(manager.provider?.userId, isNot(manager.id));
    expect(manager.canUseProviderMode, isTrue);
    expect(manager.canManageProvider, isFalse);
  });

  testWidgets(
    'edita e exclui local com badges serviceAllDays/inativo e revoga convite de membro',
    (tester) async {
      const provider = ProviderModel(
        id: 'prov-org-2',
        userId: 'u-1',
        tenantId: 't-1',
        type: ProviderType.organization,
        businessName: 'Clínica Central',
        businessDocument: '12345678000199',
        status: 'active',
      );
      const locations = [
        ProviderLocationModel(
          id: 'loc-1',
          providerId: 'prov-org-2',
          name: 'Unidade 24h',
          street: 'Av. Paulista',
          city: 'São Paulo',
          state: 'SP',
          postalCode: '01310-100',
          country: 'BR',
          status: 'inactive',
          isDefault: true,
          serviceAllDays: true,
        ),
      ];
      const invitations = [
        ProviderMemberInvitationModel(
          id: 'inv-1',
          email: 'pendente@example.com',
          role: ProviderMemberRole.staff,
          status: 'pending',
          token: 'tok-revoke-1',
          canRevoke: true,
        ),
      ];

      await tester.pumpWidget(
        buildApp(
          provider: provider,
          locations: locations,
          memberInvitations: invitations,
        ),
      );
      await tester.pumpAndSettle();

      // Aba Locais: exibe badges 24h/todos os dias e inativo
      await tester.tap(find.text('Locations'));
      await tester.pumpAndSettle();
      expect(find.text('Unidade 24h'), findsOneWidget);

      // Abre edição do local e salva
      await tester.tap(find.byKey(const ValueKey('provider_location_edit_loc-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('location_name_field')),
        'Unidade Editada',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('location_save_button')),
      );
      await tester.tap(find.byKey(const ValueKey('location_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Unidade Editada'), findsOneWidget);

      // Exclui local com confirmação
      await tester.tap(
        find.byKey(const ValueKey('provider_location_delete_loc-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('provider_location_confirm_delete')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unidade Editada'), findsNothing);

      // Volta ao hub e abre tela Equipe: revoga convite pendente
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();
      expect(find.text('pendente@example.com'), findsOneWidget);

      final revokeBtn = find.byKey(
        const ValueKey('provider_member_revoke_inv-1'),
      );
      await tester.ensureVisible(revokeBtn);
      await tester.tap(revokeBtn);
      await tester.pumpAndSettle();
      expect(find.text('pendente@example.com'), findsNothing);
    },
  );
}
