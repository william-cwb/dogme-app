import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/repositories/service_requests/service_request_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/data/services/api/model/service_request_models.dart';
import 'package:dogme_app/routing/router.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_pet_repository.dart';
import '../../fakes/fake_provider_repository.dart';
import '../../fakes/fake_service_request_repository.dart';

class _RequestsAuthRepo extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u-owner',
    name: 'Carla Tutora',
    email: 'carla@dogme.pet',
    role: 'user',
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

Widget _buildRequestsApp({
  required ProviderRepository providerRepo,
  required PetRepository petRepo,
  required ServiceRequestRepository requestRepo,
}) {
  final authRepo = _RequestsAuthRepo();
  final roleController = UserRoleModeController(
    readPreference: (_) async => '',
    writePreference: (_, _) {},
  );
  final localeController = LocaleController(
    initialLocale: AppLocale.ptBr,
    readPreference: (_) async => '',
    writePreference: (_, _) {},
  );
  final appRouter = router(authRepo, roleController);

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
      ChangeNotifierProvider<UserRoleModeController>.value(
        value: roleController,
      ),
      ChangeNotifierProvider<LocaleController>.value(value: localeController),
      ChangeNotifierProvider<ProviderRepository>.value(value: providerRepo),
      ChangeNotifierProvider<PetRepository>.value(value: petRepo),
      ChangeNotifierProvider<ServiceRequestRepository>.value(
        value: requestRepo,
      ),
      ChangeNotifierProvider<NotificationRepository>.value(
        value: FakeNotificationRepository(),
      ),
    ],
    child: MaterialApp.router(
      locale: localeController.locale,
      supportedLocales: const [
        Locale('es', 'MX'),
        Locale('pt', 'BR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.lightTheme(),
      routerConfig: appRouter,
    ),
  );
}

const _samplePet = PetModel(
  id: 'pet-1',
  name: 'Thor',
  breedId: 'breed-1',
  petSize: PetSize.large,
  sex: PetSex.male,
);

const _sampleAddress = UserAddressModel(
  id: 'addr-1',
  name: 'Casa',
  street: 'Rua Augusta',
  number: '500',
  neighborhood: 'Consolação',
  city: 'São Paulo',
  state: 'SP',
  postalCode: '01305-000',
  country: 'BR',
  isDefault: true,
);

void main() {
  testWidgets(
    'Cria solicitação em publicação (modalidade either com endereço) e alterna para urgência sem dia/hora',
    (tester) async {
      final providerRepo = FakeProviderRepository(
        catalogServices: const [
          CatalogServiceOption(
            id: 'srv-bath',
            subcategoryId: 'sub-1',
            name: 'Banho e Tosa',
            acceptsUrgency: false,
          ),
          CatalogServiceOption(
            id: 'srv-vet',
            subcategoryId: 'sub-2',
            name: 'Emergência Vet',
            acceptsUrgency: true,
          ),
        ],
      );
      final petRepo = FakePetRepository(initialPets: const [_samplePet]);
      final requestRepo = FakeServiceRequestRepository(
        initialAddresses: const [_sampleAddress],
      );

      await tester.pumpWidget(
        _buildRequestsApp(
          providerRepo: providerRepo,
          petRepo: petRepo,
          requestRepo: requestRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Navega para aba Reservas/Solicitações
      await tester.tap(find.byKey(const ValueKey('nav_tab_bookings')));
      await tester.pumpAndSettle();

      // Abre tela de nova solicitação
      await tester.tap(find.byKey(const ValueKey('service_requests_new_fab')));
      await tester.pumpAndSettle();

      // Publicação mostra dia/hora, modalidade "either" e endereço
      expect(
        find.byKey(const ValueKey('request_schedule_section')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('request_modality_chip_either')),
      );
      await tester.tap(
        find.byKey(const ValueKey('request_modality_chip_either')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('request_address_section')),
        findsOneWidget,
      );

      // Liga interruptor de urgência ("Preciso para hoje") -> oculta dia/hora, filtra serviço urgente
      await tester.ensureVisible(
        find.byKey(const ValueKey('request_urgent_switch')),
      );
      await tester.tap(find.byKey(const ValueKey('request_urgent_switch')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('request_schedule_section')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('request_urgent_no_schedule_hint')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('request_service_chip_srv-vet')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('request_service_chip_srv-bath')),
        findsNothing,
      );

      // Redige descrição e envia urgência
      await tester.enterText(
        find.byKey(const ValueKey('request_description_field')),
        'Thor está mancando e precisa de atendimento imediato.',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('request_submit_button')),
      );
      await tester.tap(find.byKey(const ValueKey('request_submit_button')));
      await tester.pumpAndSettle();

      expect(requestRepo.createdInputs, hasLength(1));
      final sent = requestRepo.createdInputs.first;
      expect(sent.hiringMode, ServiceRequestHiringMode.publication);
      expect(sent.isUrgent, isTrue);
      expect(sent.petId, 'pet-1');
      expect(sent.catalogServiceId, 'srv-vet');
      expect(sent.modality, ServiceRequestModality.either);
      expect(sent.userAddressId, 'addr-1');
      expect(sent.scheduledAt, isNull);
    },
  );

  testWidgets(
    'Busca direta a partir do fornecedor mostra escolha de modalidade apenas quando serviço tem >1 modalidade',
    (tester) async {
      const multiModalityProvider = ProviderModel(
        id: 'prov-direct',
        userId: 'u-p',
        tenantId: 'tenant-1',
        type: ProviderType.organization,
        businessName: 'Clínica Vet Direta',
        displayName: 'Clínica Vet Direta',
        status: 'active',
        services: [
          ProviderServiceModel(
            id: 'ps-1',
            providerId: 'prov-direct',
            catalogServiceId: 'srv-bath',
            modality: ServiceModality.onSite,
            status: 'active',
            catalogServiceName: 'Banho',
          ),
          ProviderServiceModel(
            id: 'ps-2',
            providerId: 'prov-direct',
            catalogServiceId: 'srv-bath',
            modality: ServiceModality.atHome,
            status: 'active',
            catalogServiceName: 'Banho',
          ),
          ProviderServiceModel(
            id: 'ps-3',
            providerId: 'prov-direct',
            catalogServiceId: 'srv-vet',
            modality: ServiceModality.onSite,
            status: 'active',
            catalogServiceName: 'Consulta',
          ),
        ],
      );

      final providerRepo = FakeProviderRepository(
        searchableProviders: const [multiModalityProvider],
      );
      final petRepo = FakePetRepository(initialPets: const [_samplePet]);
      final requestRepo = FakeServiceRequestRepository(
        initialAddresses: const [_sampleAddress],
      );

      await tester.pumpWidget(
        _buildRequestsApp(
          providerRepo: providerRepo,
          petRepo: petRepo,
          requestRepo: requestRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Abre fornecedor no Explorar
      await tester.tap(
        find.byKey(const ValueKey('explore_provider_card_prov-direct')),
      );
      await tester.pumpAndSettle();

      // Toca em "Solicitar serviço"
      await tester.ensureVisible(
        find.byKey(const ValueKey('provider_detail_request_button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('provider_detail_request_button')),
      );
      await tester.pumpAndSettle();

      // Serviço "Banho" tem 2 modalidades -> seletor visível
      expect(
        find.byKey(const ValueKey('request_modality_chip_at_home')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('request_modality_chip_on_site')),
        findsOneWidget,
      );

      // Troca para "Consulta" (apenas 1 modalidade: on_site) -> seletor e endereço somem
      await tester.ensureVisible(
        find.byKey(const ValueKey('request_service_chip_srv-vet')),
      );
      await tester.tap(
        find.byKey(const ValueKey('request_service_chip_srv-vet')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('request_modality_chip_on_site')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('request_address_section')),
        findsNothing,
      );

      // Redige descrição e envia
      await tester.ensureVisible(
        find.byKey(const ValueKey('request_description_field')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('request_description_field')),
        'Consulta de rotina para avaliação anual.',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('request_submit_button')),
      );
      await tester.tap(find.byKey(const ValueKey('request_submit_button')));
      await tester.pumpAndSettle();

      expect(requestRepo.createdInputs, hasLength(1));
      final sent = requestRepo.createdInputs.first;
      expect(sent.hiringMode, ServiceRequestHiringMode.direct);
      expect(sent.isUrgent, isFalse);
      expect(sent.providerId, 'prov-direct');
      expect(sent.catalogServiceId, 'srv-vet');
      expect(sent.modality, ServiceRequestModality.onSite);
      expect(sent.userAddressId, isNull);
      expect(sent.scheduledAt, isNotNull);
    },
  );
}
