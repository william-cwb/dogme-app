import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/banner_models.dart';
import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/routing/router.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/explore/widgets/provider_detail_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_pet_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _ExploreAuthRepository extends AuthRepository {
  _ExploreAuthRepository()
    : _user = const UserModel(
        id: 'u-tutor',
        name: 'Ana Tutora',
        email: 'ana@dogme.pet',
        role: 'user',
      ),
      _tenant = const TenantModel(
        id: 'tenant-1',
        code: '000001',
        name: 'Dogme Brasil',
        isMain: true,
      );

  final UserModel _user;
  final TenantModel _tenant;

  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

  @override
  TenantModel? get currentTenant => _tenant;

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

Widget _buildExploreApp({
  required AuthRepository authRepo,
  required ProviderRepository providerRepo,
  PetRepository? petRepo,
}) {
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
      ChangeNotifierProvider<PetRepository>.value(
        value: petRepo ?? FakePetRepository(),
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

const _providerClinic = ProviderModel(
  id: 'prov-1',
  userId: 'u-p1',
  tenantId: 'tenant-1',
  type: ProviderType.organization,
  businessName: 'Clínica Vet Paulista',
  businessDocument: '12345678000190',
  status: 'active',
  description: 'Atendimento veterinário completo 24h.',
  averageRating: 4.9,
  reviewsCount: 24,
  responseRate: 96,
  isSponsored: true,
  distanceKm: 1.8,
  services: [
    ProviderServiceModel(
      id: 'ps-1',
      providerId: 'prov-1',
      catalogServiceId: 'srv-bath',
      modality: ServiceModality.onSite,
      status: 'active',
      catalogServiceName: 'Banho e tosa',
      basePrice: 85.0,
      durationMinutes: 60,
    ),
  ],
  locations: [
    ProviderLocationModel(
      id: 'loc-1',
      providerId: 'prov-1',
      name: 'Unidade Paulista',
      status: 'active',
      isDefault: true,
      street: 'Av. Paulista',
      number: '1000',
      city: 'São Paulo',
      state: 'SP',
      postalCode: '01310-100',
      country: 'BR',
      phone: '+5511999998888',
    ),
  ],
);

const _providerWalker = ProviderModel(
  id: 'prov-2',
  userId: 'u-p2',
  tenantId: 'tenant-1',
  type: ProviderType.individual,
  businessName: 'João Passeador',
  businessDocument: '12345678901',
  status: 'active',
  averageRating: 4.7,
  reviewsCount: 8,
  responseRate: 90,
  isNew: true,
  services: [
    ProviderServiceModel(
      id: 'ps-2',
      providerId: 'prov-2',
      catalogServiceId: 'srv-walk',
      modality: ServiceModality.atHome,
      status: 'active',
      catalogServiceName: 'Passeio de cães',
      basePrice: 45.0,
      durationMinutes: 45,
    ),
  ],
);

void main() {
  testWidgets(
    'Explorar lista fornecedores com tenant_id, filtra por serviço/texto/filtros e abre detalhe mantendo bottom bar',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      final providerRepo = FakeProviderRepository(
        searchableProviders: const [_providerClinic, _providerWalker],
      );

      await tester.pumpWidget(
        _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
      );
      await tester.pumpAndSettle();

      // Verifica envio automático do tenant_id ativo
      expect(providerRepo.searchQueries.first.tenantId, 'tenant-1');
      expect(find.text('Clínica Vet Paulista'), findsOneWidget);
      expect(find.text('João Passeador'), findsOneWidget);
      expect(find.text('Destaque'), findsOneWidget);
      expect(find.text('Novo'), findsOneWidget);

      // Filtra por chip de serviço "Passeio de cães"
      await tester.tap(find.byKey(const ValueKey('explore_service_chip_srv-walk')));
      await tester.pumpAndSettle();
      expect(find.text('João Passeador'), findsOneWidget);
      expect(find.text('Clínica Vet Paulista'), findsNothing);

      // Volta para "Todos"
      await tester.tap(find.byKey(const ValueKey('explore_service_chip_all')));
      await tester.pumpAndSettle();
      expect(find.text('Clínica Vet Paulista'), findsOneWidget);

      // Abre filtros avançados -> modalidade "No local"
      await tester.tap(find.byKey(const ValueKey('explore_filters_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('explore_filter_modality_on_site')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('explore_filters_apply_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clínica Vet Paulista'), findsOneWidget);
      expect(find.text('João Passeador'), findsNothing);

      // Abre detalhes do fornecedor mantendo o bottom navigation visível
      await tester.tap(
        find.byKey(const ValueKey('explore_provider_card_prov-1')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderDetailScreen), findsOneWidget);
      expect(find.text('Atendimento veterinário completo 24h.'), findsOneWidget);
      expect(find.text('Unidade Paulista'), findsOneWidget);
      expect(find.byKey(const ValueKey('nav_tab_explore')), findsOneWidget);

      // Volta para a listagem e garante que os resultados permanecem preservados
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(ProviderDetailScreen), findsNothing);
      expect(find.text('Clínica Vet Paulista'), findsOneWidget);
    },
  );

  testWidgets('Explorar exibe estado de erro com retry e estado vazio com limpar filtros', (
    tester,
  ) async {
    final authRepo = _ExploreAuthRepository();
    final providerRepo = FakeProviderRepository(
      searchError: 'Sem conexão com o servidor.',
    );

    await tester.pumpWidget(
      _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sem conexão com o servidor.'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore_retry_button')), findsOneWidget);

    // Recupera da falha -> retorna lista vazia
    providerRepo.searchError = null;
    await tester.tap(find.byKey(const ValueKey('explore_retry_button')));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum fornecedor encontrado'), findsOneWidget);
  });

  testWidgets(
    'usuário favorita fornecedor no Explorar, filtra por Favoritos e sincroniza com ProviderDetailScreen',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      final providerRepo = FakeProviderRepository(
        searchableProviders: const [_providerClinic, _providerWalker],
      );

      await tester.pumpWidget(
        _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
      );
      await tester.pumpAndSettle();

      // Favorita "Clínica Vet Paulista" direto no card
      await tester.tap(
        find.byKey(const ValueKey('explore_favorite_btn_prov-1')),
      );
      await tester.pumpAndSettle();

      expect(providerRepo.favoriteOverrideFor('prov-1'), isTrue);

      // Ativa chip "Favoritos" -> exibe apenas o favoritado
      await tester.tap(find.byKey(const ValueKey('explore_favorites_chip')));
      await tester.pumpAndSettle();

      expect(find.text('Clínica Vet Paulista'), findsOneWidget);
      expect(find.text('João Passeador'), findsNothing);

      // Abre o detalhe e desfavorita pelo botão da AppBar
      await tester.tap(
        find.byKey(const ValueKey('explore_provider_card_prov-1')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('provider_detail_favorite_button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('provider_detail_favorite_button')),
      );
      await tester.pumpAndSettle();
      expect(providerRepo.favoriteOverrideFor('prov-1'), isFalse);

      // Volta ao Explorar (com filtro Favoritos ativo) -> lista sincronizada e vazia
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Nenhum fornecedor encontrado'), findsOneWidget);
    },
  );

  testWidgets(
    'Explorar exibe carrossel de banners e executa ação de filtro por serviço ao tocar',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      final providerRepo = FakeProviderRepository(
        initialBanners: const [
          BannerModel(
            id: 'banner-1',
            title: '20% OFF em Passeios',
            subtitle: 'Aproveite esta semana',
            placement: 'explore_top',
            actionType: 'catalog_service',
            actionValue: 'srv-walk',
          ),
          BannerModel(
            id: 'banner-feed-1',
            title: 'Plano de Saúde Pet',
            subtitle: 'Consultas ilimitadas',
            placement: 'explore_feed',
          ),
        ],
        searchableProviders: const [_providerClinic, _providerWalker],
      );

      await tester.pumpWidget(
        _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('explore_banners_carousel')),
        findsOneWidget,
      );
      expect(find.text('20% OFF em Passeios'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('explore_feed_banners_carousel')),
        findsOneWidget,
      );
      expect(find.text('Plano de Saúde Pet'), findsOneWidget);

      await tester.drag(find.byType(ListView).last, const Offset(0, 300));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('explore_banner_card_banner-1')));
      await tester.pumpAndSettle();

      expect(find.text('João Passeador'), findsOneWidget);
      expect(find.text('Clínica Vet Paulista'), findsNothing);
    },
  );

  testWidgets(
    'Modo urgente exibe filtro "Somente disponíveis" apenas quando ativo e reseta ao desligar',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      final availableProvider = ProviderModel(
        id: 'prov-avail',
        userId: 'u-a',
        tenantId: 'tenant-1',
        type: ProviderType.organization,
        businessName: 'Plantão Vet Agora',
        status: 'active',
        isAvailableNow: true,
        averageRating: 4.8,
      );
      final providerRepo = FakeProviderRepository(
        searchableProviders: [availableProvider, _providerWalker],
      );

      await tester.pumpWidget(
        _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
      );
      await tester.pumpAndSettle();

      // Inicialmente, "Somente disponíveis" não aparece
      expect(find.byKey(const ValueKey('explore_urgent_chip')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('explore_available_only_chip')),
        findsNothing,
      );

      // Liga modo urgente -> chip "Somente disponíveis" aparece
      await tester.tap(find.byKey(const ValueKey('explore_urgent_chip')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('explore_available_only_chip')),
        findsOneWidget,
      );
      expect(providerRepo.searchQueries.last.urgent, isTrue);
      expect(providerRepo.searchQueries.last.availableOnly, isFalse);

      // Ativa "Somente disponíveis" -> filtra apenas quem está disponível agora
      await tester.tap(
        find.byKey(const ValueKey('explore_available_only_chip')),
      );
      await tester.pumpAndSettle();

      expect(providerRepo.searchQueries.last.availableOnly, isTrue);
      expect(find.text('Plantão Vet Agora'), findsOneWidget);
      expect(find.text('João Passeador'), findsNothing);

      // Desliga modo urgente -> chip some e availableOnly volta para false
      await tester.tap(find.byKey(const ValueKey('explore_urgent_chip')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('explore_available_only_chip')),
        findsNothing,
      );
      expect(providerRepo.searchQueries.last.urgent, isFalse);
      expect(providerRepo.searchQueries.last.availableOnly, isFalse);
    },
  );

  testWidgets(
    'Filtros avançados aplicam modalidade Remoto, pet opcional e classificação mínima',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      final petRepo = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-thor',
            name: 'Thor',
            breedId: 'breed-1',
            petSize: PetSize.large,
            sex: PetSex.male,
          ),
        ],
      );
      final remoteProvider = ProviderModel(
        id: 'prov-remote',
        userId: 'u-r',
        tenantId: 'tenant-1',
        type: ProviderType.individual,
        businessName: 'Dra. Carla M.',
        displayName: 'Dra. Carla M.',
        status: 'active',
        averageRating: 4.9,
        services: const [
          ProviderServiceModel(
            id: 'ps-rem',
            providerId: 'prov-remote',
            catalogServiceId: 'srv-walk',
            modality: ServiceModality.remote,
            status: 'active',
            catalogServiceName: 'Orientação Online',
          ),
        ],
      );
      final providerRepo = FakeProviderRepository(
        searchableProviders: [remoteProvider, _providerClinic],
      );

      await tester.pumpWidget(
        _buildExploreApp(
          authRepo: authRepo,
          providerRepo: providerRepo,
          petRepo: petRepo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('explore_filters_button')));
      await tester.pumpAndSettle();

      // Seleciona Remoto, pet Thor e classificação 4.5+
      await tester.tap(
        find.byKey(const ValueKey('explore_filter_modality_remote')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('explore_filter_pet_pet-thor')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('explore_filter_rating_4.5')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('explore_filters_apply_button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('explore_filters_apply_button')),
      );
      await tester.pumpAndSettle();

      final lastQuery = providerRepo.searchQueries.last;
      expect(lastQuery.modality, ServiceModality.remote);
      expect(lastQuery.petId, 'pet-thor');
      expect(lastQuery.minRating, 4.5);
      final params = lastQuery.toQueryParameters();
      expect(params['modality'], 'remote');
      expect(params['pet_id'], 'pet-thor');
      expect(params['min_rating'], '4.5');
      expect(params.containsKey('lat'), isFalse);
      expect(params.containsKey('lng'), isFalse);
      expect(find.text('Dra. Carla M.'), findsOneWidget);
    },
  );

  testWidgets(
    'Detalhe pré-desbloqueio exibe profissionais da equipe em estabelecimento e oculta telefone e rua',
    (tester) async {
      final authRepo = _ExploreAuthRepository();
      const orgWithTeam = ProviderModel(
        id: 'prov-org-team',
        userId: 'u-org',
        tenantId: 'tenant-1',
        type: ProviderType.organization,
        businessName: 'Hospital Vet Central',
        displayName: 'Hospital Vet Central',
        status: 'active',
        isUnlocked: false,
        averageRating: 4.9,
        reviewsCount: 30,
        locations: [
          ProviderLocationModel(
            id: 'loc-pub',
            providerId: 'prov-org-team',
            name: 'Unidade Jardins',
            phone: '+5511999990000',
            street: 'Rua Privada Secreta',
            number: '999',
            neighborhood: 'Jardins',
            city: 'São Paulo',
            state: 'SP',
            postalCode: '01401-000',
            country: 'BR',
          ),
        ],
        teamMembers: [
          PublicProviderMemberModel(
            id: 'mem-1',
            displayName: 'Marina O.',
            role: 'staff',
            professionalLicense: 'CRMV-SP 12345',
          ),
        ],
      );
      final providerRepo = FakeProviderRepository(
        searchableProviders: const [orgWithTeam],
      );

      await tester.pumpWidget(
        _buildExploreApp(authRepo: authRepo, providerRepo: providerRepo),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('explore_provider_card_prov-org-team')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProviderDetailScreen), findsOneWidget);
      expect(find.text('Hospital Vet Central'), findsWidgets);
      expect(find.text('Jardins, São Paulo'), findsOneWidget);
      // Nunca exibe rua ou telefone antes do desbloqueio
      expect(find.textContaining('Rua Privada Secreta'), findsNothing);
      expect(find.textContaining('+5511999990000'), findsNothing);

      // Profissionais da equipe e nota de privacidade visíveis
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('provider_detail_team_section')),
        findsOneWidget,
      );
      expect(find.text('Marina O.'), findsOneWidget);
      expect(find.textContaining('CRMV-SP 12345'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('provider_detail_privacy_note')),
        findsOneWidget,
      );
    },
  );
}
