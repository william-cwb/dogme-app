import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/provider/manage/view_models/provider_manage_viewmodel.dart';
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

      // 1. Aba Serviços: lista serviço existente, adiciona outro e remove o existente
      expect(find.text('Passeios da Ana'), findsOneWidget);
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

      // 2. Aba Documentos: mostra documento rejeitado + motivo, permite visualizar e reenviar
      await tester.tap(find.text('Documentos (1)'));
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

      // 3. Aba Cadastro: edita nome comercial e salva
      await tester.tap(find.text('Cadastro'));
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
}
