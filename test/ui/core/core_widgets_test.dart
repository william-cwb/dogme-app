import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/ui/notifications_bell_button.dart';
import 'package:dogme_app/ui/core/ui/placeholder_section_screen.dart';
import 'package:dogme_app/ui/widgets.dart/app_avatar.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';

class _StubAuthRepository extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u-1',
    name: 'Ana Silva',
    email: 'ana@example.com',
  );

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

class _MutableUnreadNotificationRepository extends FakeNotificationRepository {
  int _overrideUnreadCount = 0;

  @override
  int get unreadCount => _overrideUnreadCount;

  void setUnreadCount(int count) {
    _overrideUnreadCount = count;
    notifyListeners();
  }
}

void main() {
  group('AppAvatar', () {
    testWidgets('renderiza iniciais para nome composto, simples e vazio', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: Column(
              children: [
                AppAvatar(
                  user: UserModel(
                    id: '1',
                    name: 'Ana Maria Silva',
                    email: 'ana@example.com',
                  ),
                ),
                AppAvatar(
                  user: UserModel(
                    id: '2',
                    name: 'Carlos',
                    email: 'carlos@example.com',
                  ),
                ),
                AppAvatar(user: null),
              ],
            ),
          ),
        ),
      );

      expect(find.text('AS'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
    });
  });

  group('NotificationsBellButton', () {
    testWidgets('oculta badge em 0, exibe contagem e limita em 99+', (
      tester,
    ) async {
      final repo = _MutableUnreadNotificationRepository();

      await tester.pumpWidget(
        ChangeNotifierProvider<NotificationRepository>.value(
          value: repo,
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: Scaffold(
              appBar: AppBar(actions: const [NotificationsBellButton()]),
            ),
          ),
        ),
      );

      Badge badge() => tester.widget<Badge>(
        find.byKey(const ValueKey('appbar_notifications_badge')),
      );

      expect(badge().isLabelVisible, isFalse);

      repo.setUnreadCount(5);
      await tester.pump();
      expect(badge().isLabelVisible, isTrue);
      expect(find.text('5'), findsOneWidget);

      repo.setUnreadCount(120);
      await tester.pump();
      expect(badge().isLabelVisible, isTrue);
      expect(find.text('99+'), findsOneWidget);
    });
  });

  group('PlaceholderSectionScreen', () {
    testWidgets('exibe título, descrição, ícone e ações da AppBar', (
      tester,
    ) async {
      final roleController = UserRoleModeController(
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
      final notifRepo = _MutableUnreadNotificationRepository();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(
              value: _StubAuthRepository(),
            ),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: notifRepo,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const PlaceholderSectionScreen(
              title: 'Agenda',
              description: 'Gerencie seus horários em breve.',
              icon: Icons.event_note_rounded,
            ),
          ),
        ),
      );

      expect(find.text('Agenda'), findsNWidgets(2));
      expect(find.text('Gerencie seus horários em breve.'), findsOneWidget);
      expect(find.byIcon(Icons.event_note_rounded), findsOneWidget);
      expect(
        find.byKey(const ValueKey('appbar_notifications_button')),
        findsOneWidget,
      );
    });
  });
}
