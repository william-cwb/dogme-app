import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/provider_models.dart';
import 'package:dogme_app/data/services/api/model/notification_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _AuthRepoStub extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u1',
    name: 'Ana Pet',
    email: 'ana@dogme.pet',
    lang: 'pt_BR',
    provider: ProviderModel(
      id: 'prov-1',
      userId: 'u1',
      tenantId: 't1',
      type: ProviderType.individual,
      businessName: 'Ana Pet Services',
      businessDocument: '12345678900',
      status: 'active',
    ),
  );

  @override
  TenantModel? get currentTenant => const TenantModel(
    id: 't1',
    code: '000001',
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
    'lista notificações, marca como lida e navega para o contexto ao clicar',
    (tester) async {
      final notificationsRepo = FakeNotificationRepository(
        initialItems: [
          AppNotification(
            id: 'n1',
            type: 'PetVaccineReminder',
            data: const {
              'title': 'Vacina próxima',
              'message': 'A vacina antirrábica do Rex vence amanhã.',
              'pet_id': 'pet-1',
            },
            isRead: false,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
          AppNotification(
            id: 'n2',
            type: 'ProviderServiceApproved',
            data: const {
              'title': 'Serviço aprovado',
              'message': 'Seu serviço de banho e tosa já está ativo.',
              'service_id': 'srv-1',
            },
            isRead: false,
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
        ],
      );

      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final localeController = LocaleController(
        initialLocale: AppLocale.ptBr,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ThemeController>(
              create: (_) => ThemeController(),
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<AuthRepository>(
              create: (_) => _AuthRepoStub(),
            ),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: notificationsRepo,
            ),
            ChangeNotifierProvider<ProviderRepository>(
              create: (_) => FakeProviderRepository(),
            ),
          ],
          child: const DogmeApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Badge exibe 2 não lidas na AppBar
      expect(find.text('2'), findsOneWidget);

      // Abre a tela de Notificações
      await tester.tap(
        find.byKey(const ValueKey('appbar_notifications_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notificações'), findsOneWidget);
      expect(find.text('Vacina próxima'), findsOneWidget);
      expect(find.text('Serviço aprovado'), findsOneWidget);

      // Marca a primeira notificação como lida pelo botão rápido
      await tester.tap(find.byKey(const ValueKey('notification_mark_read_n1')));
      await tester.pumpAndSettle();

      expect(notificationsRepo.unreadCount, 1);
      expect(
        find.byKey(const ValueKey('notification_unread_dot_n1')),
        findsNothing,
      );

      // Clica na segunda notificação (contexto de serviço do fornecedor):
      // marca como lida, alterna o modo para Fornecedor e navega para Serviços
      await tester.tap(find.byKey(const ValueKey('notification_item_n2')));
      await tester.pumpAndSettle();

      expect(notificationsRepo.unreadCount, 0);
      expect(roleController.isProvider, isTrue);
      expect(find.text('Serviços'), findsAtLeastNWidgets(1));
    },
  );

  testWidgets('marca todas as notificações como lidas via Command', (
    tester,
  ) async {
    final notificationsRepo = FakeNotificationRepository(
      initialItems: const [
        AppNotification(
          id: 'n1',
          type: 'GeneralAnnouncement',
          data: {'title': 'Aviso 1', 'message': 'Mensagem 1'},
          isRead: false,
        ),
        AppNotification(
          id: 'n2',
          type: 'GeneralAnnouncement',
          data: {'title': 'Aviso 2', 'message': 'Mensagem 2'},
          isRead: false,
        ),
      ],
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController(),
          ),
          ChangeNotifierProvider<LocaleController>(
            create: (_) => LocaleController(
              initialLocale: AppLocale.ptBr,
              readPreference: (_) async => '',
              writePreference: (_, _) {},
            ),
          ),
          ChangeNotifierProvider<UserRoleModeController>(
            create: (_) => UserRoleModeController(
              readPreference: (_) async => '',
              writePreference: (_, _) {},
            ),
          ),
          ChangeNotifierProvider<AuthRepository>(
            create: (_) => _AuthRepoStub(),
          ),
          ChangeNotifierProvider<NotificationRepository>.value(
            value: notificationsRepo,
          ),
        ],
        child: const DogmeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('appbar_notifications_button')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('notifications_mark_all_button')),
    );
    await tester.pumpAndSettle();

    expect(notificationsRepo.unreadCount, 0);
    expect(
      find.byKey(const ValueKey('notifications_mark_all_button')),
      findsNothing,
    );
  });
}
