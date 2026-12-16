import 'dart:typed_data';

import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/ui/provider/register/view_models/provider_register_viewmodel.dart';
import 'package:dogme_app/ui/provider/register/widgets/provider_register_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_pet_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _ConfigurableAuthRepository extends AuthRepository {
  _ConfigurableAuthRepository({
    required this._user,
  });

  UserModel _user;

  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

  @override
  TenantModel? get currentTenant => const TenantModel(
    id: 't1',
    code: 'dogme',
    name: 'Dogme',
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

  @override
  void markProviderRegistered(ProviderModel provider) {
    _user = _user.copyWith(provider: provider);
    notifyListeners();
  }
}

Widget _buildTestApp({
  required AuthRepository authRepository,
  required FakeProviderRepository providerRepository,
  UserRoleModeController? roleController,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeController>(create: (_) => ThemeController()),
      ChangeNotifierProvider<LocaleController>(
        create: (_) => LocaleController(
          initialLocale: AppLocale.ptBr,
          readPreference: (_) async => '',
          writePreference: (_, _) {},
        ),
      ),
      ChangeNotifierProvider<UserRoleModeController>(
        create: (_) =>
            roleController ??
            UserRoleModeController(
              readPreference: (_) async => '',
              writePreference: (_, _) {},
            ),
      ),
      ChangeNotifierProvider<AuthRepository>.value(value: authRepository),
      ChangeNotifierProvider<NotificationRepository>(
        create: (_) => FakeNotificationRepository(),
      ),
      ChangeNotifierProvider<PetRepository>(
        create: (_) => FakePetRepository(),
      ),
      ChangeNotifierProvider<ProviderRepository>.value(
        value: providerRepository,
      ),
    ],
    child: const DogmeApp(),
  );
}

void main() {
  testWidgets(
    'usuário master não vê opção de cadastro de fornecedor nem seletor de modo fornecedor',
    (tester) async {
      final authRepo = _ConfigurableAuthRepository(
        user: const UserModel(
          id: 'u-master',
          name: 'Carlos Master',
          email: 'carlos@example.com',
          lang: 'pt_BR',
          role: 'master',
        ),
      );
      final providerRepo = FakeProviderRepository();

      await tester.pumpWidget(
        _buildTestApp(
          authRepository: authRepo,
          providerRepository: providerRepo,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('profile_become_provider_tile')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('profile_role_mode_selector')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'usuário comum percorre as 3 etapas, seleciona serviço e modalidade e libera modo Fornecedor',
    (tester) async {
      final authRepo = _ConfigurableAuthRepository(
        user: const UserModel(
          id: 'u-user',
          name: 'Ana Tutora',
          email: 'ana@dogme.pet',
          lang: 'pt_BR',
          role: 'user',
        ),
      );
      final providerRepo = FakeProviderRepository(
        catalogServices: const [
          CatalogServiceOption(
            id: 'srv-walk-simple',
            subcategoryId: 'sub-1',
            name: 'Passeio simples',
            description: 'Caminhada pelo bairro.',
            documentTypes: [],
          ),
        ],
      );
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );

      await tester.pumpWidget(
        _buildTestApp(
          authRepository: authRepo,
          providerRepository: providerRepo,
          roleController: roleController,
        ),
      );
      await tester.pumpAndSettle();

      // No Menu -> vê "Quero ser fornecedor"
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsOneWidget,
      );

      // No Perfil -> não vê seletor de modo fornecedor ainda, mas vê CTA de cadastro
      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile_role_mode_selector')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('profile_become_provider_tile')),
        findsOneWidget,
      );

      // Abre tela de cadastro de fornecedor
      await tester.tap(
        find.byKey(const ValueKey('profile_become_provider_tile')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cadastro de fornecedor'), findsOneWidget);
      expect(find.text('Etapa 1 de 3'), findsOneWidget);

      // Etapa 1: tenta avançar vazio -> exibe validações
      final step1Continue = find.byKey(
        const ValueKey('provider_step1_continue_button'),
      );
      await tester.ensureVisible(step1Continue);
      await tester.tap(step1Continue);
      await tester.pumpAndSettle();

      expect(
        find.text('Informe o nome profissional ou do negócio.'),
        findsOneWidget,
      );
      expect(
        find.text('Informe o documento de identificação ou fiscal.'),
        findsOneWidget,
      );

      // Seleciona Empresa / Clínica e preenche dados
      await tester.tap(find.text('Empresa / Clínica'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('provider_business_name_field')),
        'Clínica Patinhas Felizes',
      );
      await tester.enterText(
        find.byKey(const ValueKey('provider_business_document_field')),
        '12.345.678/0001-99',
      );
      await tester.enterText(
        find.byKey(const ValueKey('provider_description_field')),
        'Atendimento veterinário e banho terapêutico.',
      );

      await tester.ensureVisible(step1Continue);
      await tester.tap(step1Continue);
      await tester.pumpAndSettle();

      // Etapa 2: tenta avançar sem serviço -> exibe erro
      expect(find.text('Etapa 2 de 3'), findsOneWidget);
      final step2Continue = find.byKey(
        const ValueKey('provider_step2_continue_button'),
      );
      await tester.ensureVisible(step2Continue);
      await tester.tap(step2Continue);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('provider_services_error')), findsOneWidget);

      // Seleciona serviço e altera modalidade para No local
      await tester.tap(
        find.byKey(const ValueKey('provider_service_tile_srv-walk-simple')),
      );
      await tester.pumpAndSettle();

      final onSiteChip = find.byKey(
        const ValueKey('provider_service_modality_srv-walk-simple_on_site'),
      );
      await tester.ensureVisible(onSiteChip);
      await tester.tap(onSiteChip);
      await tester.pumpAndSettle();

      await tester.ensureVisible(step2Continue);
      await tester.tap(step2Continue);
      await tester.pumpAndSettle();

      // Etapa 3: nenhum documento exigido -> finaliza
      expect(find.text('Etapa 3 de 3'), findsOneWidget);
      expect(find.text('Nenhum documento exigido'), findsOneWidget);

      final submitButton = find.byKey(
        const ValueKey('provider_register_submit_button'),
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verifica payload enviado ao repositório
      final req = providerRepo.lastCreateRequest;
      expect(req, isNotNull);
      expect(req!.type, ProviderType.organization);
      expect(req.businessName, 'Clínica Patinhas Felizes');
      expect(req.businessDocument, '12.345.678/0001-99');
      expect(req.tenantId, 't1');

      expect(providerRepo.addedServices, hasLength(1));
      expect(
        providerRepo.addedServices.first.request.catalogServiceId,
        'srv-walk-simple',
      );
      expect(
        providerRepo.addedServices.first.request.modality,
        ServiceModality.onSite,
      );

      // Usuário agora tem fornecedor e app entrou automaticamente no modo Fornecedor
      expect(authRepo.currentUser?.provider, isNotNull);
      expect(roleController.isProvider, isTrue);
      expect(
        find.byKey(const ValueKey('nav_tab_provider_dashboard')),
        findsOneWidget,
      );

      // Abre aba Menu (preservada em Perfil -> toca novamente para ir à raiz do Menu)
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('menu_become_provider_tile')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('menu_profile_tile')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('profile_role_mode_selector')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('profile_become_provider_tile')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'deduplica documentos dos serviços selecionados, exige obrigatórios e envia uploads no cadastro',
    (tester) async {
      final authRepo = _ConfigurableAuthRepository(
        user: const UserModel(
          id: 'u-user',
          name: 'Ana Tutora',
          email: 'ana@dogme.pet',
          lang: 'pt_BR',
          role: 'user',
        ),
      );
      final providerRepo = FakeProviderRepository();
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final viewModel = ProviderRegisterViewModel(
        providerRepository: providerRepo,
        authRepository: authRepo,
      );

      var pickIndex = 0;
      await tester.pumpWidget(
        ChangeNotifierProvider<UserRoleModeController>.value(
          value: roleController,
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ProviderRegisterScreen(
              viewModel: viewModel,
              documentPicker: (_) async {
                pickIndex++;
                return ProviderDocumentFile(
                  bytes: Uint8List.fromList([1, 2, 3, 4, 5]),
                  filename: 'documento_$pickIndex.jpg',
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Etapa 1
      await tester.enterText(
        find.byKey(const ValueKey('provider_business_name_field')),
        'Ana Pet Care',
      );
      await tester.enterText(
        find.byKey(const ValueKey('provider_business_document_field')),
        '111.222.333-44',
      );
      final step1Continue = find.byKey(
        const ValueKey('provider_step1_continue_button'),
      );
      await tester.ensureVisible(step1Continue);
      await tester.tap(step1Continue);
      await tester.pumpAndSettle();

      // Etapa 2: seleciona os dois serviços padrão (srv-walk e srv-bath)
      await tester.tap(
        find.byKey(const ValueKey('provider_service_tile_srv-walk')),
      );
      await tester.pumpAndSettle();
      final bathTile = find.byKey(
        const ValueKey('provider_service_tile_srv-bath'),
      );
      await tester.ensureVisible(bathTile);
      await tester.tap(bathTile);
      await tester.pumpAndSettle();

      final bathOnSite = find.byKey(
        const ValueKey('provider_service_modality_srv-bath_on_site'),
      );
      await tester.ensureVisible(bathOnSite);
      await tester.tap(bathOnSite);
      await tester.pumpAndSettle();

      final step2Continue = find.byKey(
        const ValueKey('provider_step2_continue_button'),
      );
      await tester.ensureVisible(step2Continue);
      await tester.tap(step2Continue);
      await tester.pumpAndSettle();

      // Etapa 3: 3 documentos deduplicados (ID01 obrigatório, AL03 obrigatório, CR02 opcional)
      expect(find.text('Etapa 3 de 3'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('provider_document_card_doc-id')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('provider_document_card_doc-sanitary')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('provider_document_card_doc-cert')),
        findsOneWidget,
      );

      // Tenta finalizar sem anexar os obrigatórios -> bloqueia
      final submitButton = find.byKey(
        const ValueKey('provider_register_submit_button'),
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('provider_documents_error')),
        findsOneWidget,
      );
      expect(providerRepo.lastCreateRequest, isNull);

      // Anexa os dois documentos obrigatórios (doc-id e doc-sanitary)
      for (final docId in ['doc-id', 'doc-sanitary']) {
        final uploadBtn = find.byKey(
          ValueKey('provider_document_upload_$docId'),
        );
        await tester.ensureVisible(uploadBtn);
        await tester.tap(uploadBtn);
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('provider_doc_gallery_option')),
        );
        await tester.pumpAndSettle();
      }

      // Envia com sucesso (sem precisar anexar o opcional doc-cert)
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(providerRepo.lastCreateRequest, isNotNull);
      expect(providerRepo.addedServices, hasLength(2));
      expect(providerRepo.uploadedDocuments, hasLength(2));
      expect(
        providerRepo.uploadedDocuments.map((d) => d.documentTypeId).toSet(),
        {'doc-id', 'doc-sanitary'},
      );
      expect(authRepo.currentUser?.provider, isNotNull);
      expect(roleController.isProvider, isTrue);
    },
  );

  testWidgets('exibe banner de erro quando a API falha ao cadastrar fornecedor', (
    tester,
  ) async {
    final authRepo = _ConfigurableAuthRepository(
      user: const UserModel(
        id: 'u-user',
        name: 'Ana Tutora',
        email: 'ana@dogme.pet',
        lang: 'pt_BR',
        role: 'user',
      ),
    );
    final providerRepo = FakeProviderRepository(
      createError: 'Documento já cadastrado.',
      catalogServices: const [
        CatalogServiceOption(
          id: 'srv-walk-simple',
          subcategoryId: 'sub-1',
          name: 'Passeio simples',
          documentTypes: [],
        ),
      ],
    );

    await tester.pumpWidget(
      _buildTestApp(
        authRepository: authRepo,
        providerRepository: providerRepo,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_tab_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu_become_provider_tile')));
    await tester.pumpAndSettle();

    // Etapa 1
    await tester.enterText(
      find.byKey(const ValueKey('provider_business_name_field')),
      'Banho da Ana',
    );
    await tester.enterText(
      find.byKey(const ValueKey('provider_business_document_field')),
      '11122233344',
    );
    final step1Continue = find.byKey(
      const ValueKey('provider_step1_continue_button'),
    );
    await tester.ensureVisible(step1Continue);
    await tester.tap(step1Continue);
    await tester.pumpAndSettle();

    // Etapa 2
    await tester.tap(
      find.byKey(const ValueKey('provider_service_tile_srv-walk-simple')),
    );
    await tester.pumpAndSettle();
    final step2Continue = find.byKey(
      const ValueKey('provider_step2_continue_button'),
    );
    await tester.ensureVisible(step2Continue);
    await tester.tap(step2Continue);
    await tester.pumpAndSettle();

    // Etapa 3 -> erro da API
    final submitButton = find.byKey(
      const ValueKey('provider_register_submit_button'),
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('provider_register_error_banner')),
      findsOneWidget,
    );
    expect(find.text('Documento já cadastrado.'), findsOneWidget);
    expect(authRepo.currentUser?.provider, isNull);
  });

  testWidgets(
    'ProviderRegisterScreen trata busca vazia na etapa 2, doc grande, erro de picker e remover doc',
    (tester) async {
      final authRepo = _ConfigurableAuthRepository(
        user: const UserModel(
          id: 'u1',
          name: 'Ana Pet',
          email: 'ana@dogme.pet',
          role: 'user',
        ),
      );
      final providerRepo = FakeProviderRepository(
        catalogServices: const [
          CatalogServiceOption(
            id: 'srv-1',
            subcategoryId: 'sub-1',
            name: 'Veterinário',
            description: 'Consulta clínica',
            documentTypes: [
              CatalogDocumentTypeModel(
                id: 'doc-crmv',
                code: 'CRMV',
                name: 'Registro CRMV',
                isRequired: true,
              ),
            ],
          ),
        ],
      );
      var pickerMode = 'too_large';
      final viewModel = ProviderRegisterViewModel(
        providerRepository: providerRepo,
        authRepository: authRepo,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: ProviderRegisterScreen(
            viewModel: viewModel,
            documentPicker: (_) async {
              if (pickerMode == 'too_large') {
                return ProviderDocumentFile(
                  bytes: Uint8List(11 * 1024 * 1024),
                  filename: 'grande.pdf',
                  mimeType: 'application/pdf',
                );
              }
              if (pickerMode == 'throw') {
                throw Exception('erro camera');
              }
              return ProviderDocumentFile(
                bytes: Uint8List.fromList(const [1, 2, 3]),
                filename: 'crmv.jpg',
                mimeType: 'image/jpeg',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Etapa 1
      await tester.enterText(
        find.byKey(const ValueKey('provider_business_name_field')),
        'Vet Clinic',
      );
      await tester.enterText(
        find.byKey(const ValueKey('provider_business_document_field')),
        '12345678900',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('provider_step1_continue_button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('provider_step1_continue_button')),
      );
      await tester.pumpAndSettle();

      // Etapa 2: busca sem resultado e limpa busca
      await tester.enterText(
        find.byKey(const ValueKey('provider_services_search_field')),
        'inexistente',
      );
      await tester.pumpAndSettle();
      expect(find.text('Veterinário'), findsNothing);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Veterinário'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('provider_service_tile_srv-1')),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('provider_step2_continue_button')),
      );
      await tester.tap(
        find.byKey(const ValueKey('provider_step2_continue_button')),
      );
      await tester.pumpAndSettle();

      // Etapa 3: documento > 10MB
      final docBtn = find.byKey(
        const ValueKey('provider_document_upload_doc-crmv'),
      );
      await tester.ensureVisible(docBtn);
      await tester.tap(docBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('provider_doc_camera_option')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('provider_document_pick_error')),
        findsOneWidget,
      );

      // Exceção no picker
      pickerMode = 'throw';
      await tester.tap(docBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('provider_doc_gallery_option')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('provider_document_pick_error')),
        findsOneWidget,
      );

      // Anexa arquivo válido e depois remove
      pickerMode = 'ok';
      await tester.tap(docBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('provider_doc_gallery_option')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('crmv.jpg'), findsOneWidget);

      await tester.tap(docBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('provider_doc_remove_option')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('crmv.jpg'), findsNothing);
    },
  );
}
