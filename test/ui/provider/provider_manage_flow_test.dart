import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/provider/manage/view_models/provider_manage_viewmodel.dart';
import 'package:dogme_app/ui/provider/manage/widgets/provider_add_service_screen.dart';
import 'package:dogme_app/ui/provider/manage/widgets/provider_manage_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _ProviderAuthRepository extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u-1',
    name: 'Ana Pet',
    email: 'ana@dogme.pet',
    lang: 'pt_BR',
    role: 'user',
    provider: ProviderModel(
      id: 'prov-1',
      userId: 'u-1',
      tenantId: 't1',
      type: ProviderType.individual,
      businessName: 'Passeios da Ana',
      businessDocument: '111.222.333-44',
      status: 'under_review',
    ),
  );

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
}

void main() {
  testWidgets(
    'fornecedor gerencia serviços, reenvia documento rejeitado e atualiza cadastro',
    (tester) async {
      final authRepo = _ProviderAuthRepository();
      final providerRepo = FakeProviderRepository(
        initialProvider: const ProviderModel(
          id: 'prov-1',
          userId: 'u-1',
          tenantId: 't1',
          type: ProviderType.individual,
          businessName: 'Passeios da Ana',
          businessDocument: '111.222.333-44',
          description: 'Cuidado com carinho.',
          status: 'under_review',
          services: [
            ProviderServiceModel(
              id: 'ps-existing',
              providerId: 'prov-1',
              catalogServiceId: 'srv-walk',
              modality: ServiceModality.atHome,
              status: 'active',
              catalogServiceName: 'Passeio de cães',
            ),
          ],
          documents: [
            ProviderDocumentModel(
              id: 'doc-existing',
              providerId: 'prov-1',
              documentTypeId: 'doc-id',
              type: 'ID01',
              status: 'rejected',
              notes: 'Foto borrada, envie novamente.',
              documentTypeCode: 'ID01',
              documentTypeName: 'Documento de identidade',
            ),
          ],
        ),
      );
      final roleController = UserRoleModeController(
        initialMode: AppRoleMode.provider,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );

      final viewModel = ProviderManageViewModel(
        providerRepository: providerRepo,
        authRepository: authRepo,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>(
              create: (_) => FakeNotificationRepository(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: [
              ...GlobalMaterialLocalizations.delegates,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ProviderManageScreen(
              viewModel: viewModel,
              documentPicker: (_) async => ProviderDocumentFile(
                bytes: Uint8List.fromList([1, 2, 3, 4]),
                filename: 'novo_rg.jpg',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tela Serviços: lista serviço existente, adiciona outro e remove o existente
      expect(find.text('Passeios da Ana'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_services')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Passeio de cães'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('provider_manage_add_service_fab')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('add_service_option_srv-bath')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm_add_service_button')));
      await tester.pumpAndSettle();

      expect(providerRepo.addedServices, hasLength(1));
      expect(find.text('Banho e tosa'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('provider_manage_remove_service_ps-existing')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(providerRepo.removedServiceIds, contains('ps-existing'));

      // Volta ao hub e abre tela Documentos
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 2. Tela Documentos: mostra documento rejeitado + motivo, permite visualizar e reenviar
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_documents')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Foto borrada, envie novamente.'), findsOneWidget);

      final viewBtn = find.byKey(
        const ValueKey('provider_manage_view_doc_doc-id'),
      );
      await tester.ensureVisible(viewBtn);
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();

      expect(providerRepo.fetchedDocumentIds, contains('doc-existing'));
      expect(
        find.byKey(const ValueKey('provider_doc_preview_image')),
        findsOneWidget,
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      final uploadBtn = find.byKey(
        const ValueKey('provider_manage_upload_doc_doc-id'),
      );
      await tester.ensureVisible(uploadBtn);
      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('manage_doc_gallery_option')));
      await tester.pumpAndSettle();

      expect(providerRepo.uploadedDocuments, hasLength(1));
      expect(providerRepo.uploadedDocuments.first.documentTypeId, 'doc-id');

      // Volta ao hub e abre tela Cadastro
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 3. Tela Cadastro: edita nome comercial e salva
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_profile')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('provider_manage_business_name_field')),
        'Ana Pet Studio',
      );
      final saveBtn = find.byKey(
        const ValueKey('provider_manage_save_profile_button'),
      );
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(providerRepo.lastUpdateRequest?.businessName, 'Ana Pet Studio');
    },
  );

  testWidgets(
    'ProviderAddServiceScreen filtra, exibe vazio, limpa busca e desmarca serviço',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: const ProviderAddServiceScreen(
            availableServices: [
              CatalogServiceOption(
                id: 'srv-1',
                subcategoryId: 'sub-1',
                name: 'Banho Completo',
                description: 'Banho com shampoo neutro',
              ),
              CatalogServiceOption(
                id: 'srv-2',
                subcategoryId: 'sub-2',
                name: 'Passeio',
                description: 'Caminhada de 30 minutos',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Busca sem resultado
      await tester.enterText(
        find.byKey(const ValueKey('add_service_search_field')),
        'xyz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Banho Completo'), findsNothing);

      // Limpa busca clicando no X
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Banho Completo'), findsOneWidget);

      // Marca e desmarca serviço
      await tester.tap(find.byKey(const ValueKey('add_service_option_srv-1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('confirm_add_service_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('add_service_option_srv-1')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('confirm_add_service_button')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'ProviderManageScreen exibe preview PDF, erro ao visualizar/enviar doc',
    (tester) async {
      final authRepo = _ProviderAuthRepository();
      final providerRepo = _ExtendedManageProviderRepo(
        initialProvider: const ProviderModel(
          id: 'prov-1',
          userId: 'u-1',
          tenantId: 't-1',
          type: ProviderType.individual,
          businessName: 'Ana Pet',
          businessDocument: '12345678900',
          status: 'refused',
          services: [
            ProviderServiceModel(
              id: 'ps-1',
              providerId: 'prov-1',
              catalogServiceId: 'srv-groom',
              modality: ServiceModality.onSite,
              status: 'active',
              catalogServiceName: 'Banho',
            ),
          ],
          documents: [
            ProviderDocumentModel(
              id: 'doc-pdf',
              providerId: 'prov-1',
              documentTypeId: 'doc-id',
              type: 'ID01',
              status: 'pending',
              documentTypeCode: 'ID01',
              documentTypeName: 'Documento',
            ),
          ],
        ),
        catalogServices: const [
          CatalogServiceOption(
            id: 'srv-groom',
            subcategoryId: 'sub-1',
            name: 'Banho',
            documentTypes: [
              CatalogDocumentTypeModel(
                id: 'doc-id',
                code: 'ID01',
                name: 'Documento',
                isRequired: true,
              ),
            ],
          ),
        ],
      );

      final viewModel = ProviderManageViewModel(
        providerRepository: providerRepo,
        authRepository: authRepo,
      );

      final roleController = UserRoleModeController(
        initialMode: AppRoleMode.provider,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>(
              create: (_) => FakeNotificationRepository(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            home: ProviderManageScreen(
              viewModel: viewModel,
              documentPicker: (_) async => throw Exception('erro picker'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_documents')),
      );
      await tester.pumpAndSettle();

      // Visualiza documento PDF -> fallback de preview PDF
      final viewBtn = find.byKey(
        const ValueKey('provider_manage_view_doc_doc-id'),
      );
      await tester.ensureVisible(viewBtn);
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
      expect(find.text('certificado.pdf'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Erro ao baixar documento -> SnackBar
      providerRepo.failDownload = true;
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();
      expect(find.text('Erro ao baixar arquivo.'), findsOneWidget);

      // Erro no picker ao reenviar -> SnackBar
      final uploadBtn = find.byKey(
        const ValueKey('provider_manage_upload_doc_doc-id'),
      );
      await tester.ensureVisible(uploadBtn);
      await tester.tap(uploadBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('manage_doc_camera_option')));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsAtLeastNWidgets(1));

      // Volta ao hub e abre tela Cadastro -> tenta salvar com erro da API
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(
        tester.element(find.byType(ProviderManageScreen)),
      ).clearSnackBars();
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_profile')),
      );
      await tester.pumpAndSettle();
      providerRepo.updateError = 'Erro ao atualizar cadastro.';
      final saveBtn = find.byKey(
        const ValueKey('provider_manage_save_profile_button'),
      );
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(find.text('Erro ao atualizar cadastro.'), findsOneWidget);

      // Volta ao hub e abre tela Serviços -> remove serviço com erro da API
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      ScaffoldMessenger.of(
        tester.element(find.byType(ProviderManageScreen)),
      ).clearSnackBars();
      await tester.tap(
        find.byKey(const ValueKey('provider_manage_menu_services')),
      );
      await tester.pumpAndSettle();
      providerRepo.removeServiceError = 'Erro ao remover serviço.';
      final removeSrvBtn = find.byKey(
        const ValueKey('provider_manage_remove_service_ps-1'),
      );
      await tester.ensureVisible(removeSrvBtn);
      await tester.tap(removeSrvBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      expect(find.text('Erro ao remover serviço.'), findsOneWidget);

      // Estado de erro ao carregar fornecedor sem dados em cache -> tela de erro + retry
      final errorRepo = FakeProviderRepository(
        loadProviderError: 'Erro ao carregar dados do fornecedor.',
      );
      final errorVm = ProviderManageViewModel(
        providerRepository: errorRepo,
        authRepository: authRepo,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>(
              create: (_) => FakeNotificationRepository(),
            ),
          ],
          child: MaterialApp(
            key: const ValueKey('provider_manage_error_app'),
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            home: ProviderManageScreen(
              key: const ValueKey('provider_manage_error_screen'),
              viewModel: errorVm,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Erro ao carregar dados do fornecedor.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();
    },
  );
}

class _ExtendedManageProviderRepo extends FakeProviderRepository {
  _ExtendedManageProviderRepo({
    super.initialProvider,
    super.catalogServices,
  });

  bool failDownload = false;

  @override
  Future<Result<ProviderDocumentFile>> fetchProviderDocumentFile({
    required String providerId,
    required String documentId,
  }) async {
    if (failDownload) return const Result.error('Erro ao baixar arquivo.');
    return Result.ok(
      ProviderDocumentFile(
        bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
        filename: 'certificado.pdf',
        mimeType: 'application/pdf',
      ),
    );
  }
}
