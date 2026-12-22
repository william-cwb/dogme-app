import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/service_requests/service_request_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/notification_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/data/services/api/model/service_request_models.dart';
import 'package:dogme_app/routing/notification_navigator.dart';
import 'package:dogme_app/routing/routes.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/provider/requests/widgets/provider_service_requests_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_service_request_repository.dart';

class _ProviderAuthRepo extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u-provider',
    name: 'Carlos Prestador',
    email: 'carlos@dogme.pet',
    role: 'user',
    provider: ProviderModel(
      id: 'prov-1',
      tenantId: 'tenant-1',
      userId: 'u-provider',
      type: ProviderType.organization,
      businessName: 'Clínica Pet Central',
      status: 'active',
    ),
  );

  @override
  TenantModel? get currentTenant => const TenantModel(
    id: 'tenant-1',
    code: '000001',
    name: 'Dogme Brasil',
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

Widget _buildScreen({
  required FakeServiceRequestRepository serviceRequestRepo,
}) {
  final authRepo = _ProviderAuthRepo();
  final roleController = UserRoleModeController()
    ..setMode(AppRoleMode.provider);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
      ChangeNotifierProvider<UserRoleModeController>.value(
        value: roleController,
      ),
      ChangeNotifierProvider<NotificationRepository>(
        create: (_) => FakeNotificationRepository(),
      ),
      ChangeNotifierProvider<ServiceRequestRepository>.value(
        value: serviceRequestRepo,
      ),
    ],
    child: MaterialApp(
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.lightTheme(),
      home: const ProviderServiceRequestsScreen(),
    ),
  );
}

void main() {
  testWidgets(
    'lista pedidos do fornecedor, filtra por urgente/direto e abre detalhe com aviso de privacidade',
    (tester) async {
      final repo = FakeServiceRequestRepository(
        initialProviderRequests: [
          ServiceRequestModel(
            id: 'req-urgent',
            petId: 'pet-1',
            catalogServiceId: 'srv-vet',
            hiringMode: ServiceRequestHiringMode.publication,
            isUrgent: true,
            modality: ServiceRequestModality.either,
            description: 'Cachorro mancando e precisa de avaliação hoje.',
            status: 'open',
            petName: 'Rex',
            catalogServiceName: 'Atendimento Veterinário',
            ownerDisplayName: 'Maria S.',
            isUnlocked: false,
            userAddress: const UserAddressModel(
              id: 'addr-1',
              name: '',
              street: '',
              neighborhood: 'Pinheiros',
              city: 'São Paulo',
              state: 'SP',
              postalCode: '',
              country: 'BR',
            ),
          ),
          ServiceRequestModel(
            id: 'req-direct',
            petId: 'pet-2',
            catalogServiceId: 'srv-bath',
            providerId: 'prov-1',
            hiringMode: ServiceRequestHiringMode.direct,
            isUrgent: false,
            modality: ServiceRequestModality.onSite,
            description: 'Banho completo com hidratação.',
            scheduledAt: DateTime.utc(2027, 1, 15, 14, 0),
            status: 'open',
            petName: 'Luna',
            catalogServiceName: 'Banho e Tosa',
            ownerDisplayName: 'João P.',
            isUnlocked: false,
          ),
        ],
      );

      await tester.pumpWidget(_buildScreen(serviceRequestRepo: repo));
      await tester.pumpAndSettle();

      expect(find.text('Pedidos de serviço'), findsOneWidget);
      expect(find.text('Atendimento Veterinário'), findsOneWidget);
      expect(find.text('Banho e Tosa'), findsOneWidget);
      expect(find.textContaining('Maria S.'), findsOneWidget);
      expect(find.text('Pinheiros · São Paulo - SP'), findsOneWidget);

      // Filtra por urgentes
      await tester.tap(
        find.byKey(const ValueKey('provider_requests_filter_urgent')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Atendimento Veterinário'), findsOneWidget);
      expect(find.text('Banho e Tosa'), findsNothing);

      // Abre o detalhe do pedido urgente e verifica aviso de privacidade pré-desbloqueio
      await tester.tap(
        find.byKey(const ValueKey('provider_service_request_card_req-urgent')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('provider_request_privacy_notice')),
        findsOneWidget,
      );
      expect(find.text('Detalhes do pedido'), findsOneWidget);
    },
  );

  test(
    'NotificationRouter direciona notificação de pedido de serviço para /provider/requests',
    () {
      final notification = AppNotification.fromJson({
        'id': 'notif-1',
        'type': r'App\Notifications\ServiceRequestReceivedNotification',
        'data': {
          'title': 'Nova solicitação urgente!',
          'body': 'Você recebeu um pedido urgente.',
          'service_request_id': 'req-123',
          'provider_id': 'prov-1',
          'audience': 'provider',
          'route': '/provider/requests',
        },
        'read_at': null,
        'created_at': '2026-12-21T14:00:00Z',
      });

      final target = NotificationRouter.resolve(notification);

      expect(target, isNotNull);
      expect(target!.route, Routes.providerRequests);
      expect(target.requiredRoleMode, AppRoleMode.provider);
    },
  );
}
