import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/repositories/providers/provider_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/routing/router.dart';
import 'package:dogme_app/ui/auth/verify_email/view_models/verify_email_viewmodel.dart';
import 'package:dogme_app/ui/auth/verify_email/widgets/verify_email_screen.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/ui/phone_input_formatter.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_pet_repository.dart';
import '../../fakes/fake_provider_repository.dart';

class _VerifyTestAuthRepository extends AuthRepository {
  _VerifyTestAuthRepository({
    UserModel? initialUser,
    this.resendHandler,
    this.refreshHandler,
  }) : _user = initialUser;

  UserModel? _user;
  final Future<Result<void>> Function()? resendHandler;
  final Future<Result<bool>> Function(_VerifyTestAuthRepository repo)?
  refreshHandler;

  int resendCalls = 0;
  int refreshCalls = 0;

  @override
  bool get isAuthenticated => _user != null;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

  @override
  TenantModel? get currentTenant => null;

  void setVerified() {
    if (_user == null) return;
    _user = _user!.copyWith(
      emailVerifiedAt: DateTime.utc(2026, 12, 16),
      isEmailVerified: true,
    );
    notifyListeners();
  }

  @override
  Future<void> loadSession() async {}

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async => const Result.ok(null);

  @override
  Future<Result<void>> logout() async {
    _user = null;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> resendVerificationEmail() async {
    resendCalls++;
    if (resendHandler != null) return resendHandler!();
    return const Result.ok(null);
  }

  @override
  Future<Result<bool>> refreshVerificationStatus() async {
    refreshCalls++;
    if (refreshHandler != null) return refreshHandler!(this);
    return Result.ok(_user?.isEmailVerified ?? false);
  }
}

void main() {
  group('PhoneInputFormatter e helpers', () {
    test('formata telefones BR, MX, US e genéricos e normaliza para E.164', () {
      expect(formatPhoneForDisplay('+5511999998888'), '+55 (11) 99999-8888');
      expect(formatPhoneForDisplay('551133334444'), '+55 (11) 3333-4444');
      expect(formatPhoneForDisplay('+525512345678'), '+52 (55) 1234-5678');
      expect(formatPhoneForDisplay('+15551234567'), '+1 (555) 123-4567');
      expect(formatPhoneForDisplay('+34612345678'), '+34 612 345 678');
      expect(formatPhoneForDisplay(''), '');

      expect(normalizePhoneToE164('+55 (11) 99999-8888'), '+5511999998888');
      expect(normalizePhoneToE164('5511999998888'), '+5511999998888');
      expect(normalizePhoneToE164(''), '');
    });

    test('UserModel.fromJson interpreta email_verified_at corretamente', () {
      final unverified = UserModel.fromJson({
        'id': 'u-1',
        'name': 'Ana',
        'email': 'ana@example.com',
        'email_verified_at': null,
      });
      expect(unverified.isEmailVerified, isFalse);
      expect(unverified.emailVerifiedAt, isNull);

      final verified = UserModel.fromJson({
        'id': 'u-2',
        'name': 'Ana',
        'email': 'ana@example.com',
        'email_verified_at': '2026-12-16T12:00:00Z',
      });
      expect(verified.isEmailVerified, isTrue);
      expect(verified.emailVerifiedAt, isNotNull);
    });
  });

  testWidgets(
    'VerifyEmailScreen reenvia e-mail, informa quando ainda pendente e trata erros',
    (tester) async {
      var shouldFailResend = false;
      final authRepo = _VerifyTestAuthRepository(
        initialUser: const UserModel(
          id: 'u-1',
          name: 'Ana',
          email: 'ana@example.com',
          isEmailVerified: false,
        ),
        resendHandler: () async => shouldFailResend
            ? const Result.error('Limite de envios atingido.')
            : const Result.ok(null),
      );
      final viewModel = VerifyEmailViewModel(authRepository: authRepo);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: VerifyEmailScreen(viewModel: viewModel),
        ),
      );

      expect(find.textContaining('ana@example.com'), findsOneWidget);

      // Ainda não verificado
      await tester.tap(find.byKey(const ValueKey('verify_email_check_button')));
      await tester.pumpAndSettle();
      expect(authRepo.refreshCalls, 1);
      expect(
        find.textContaining('Seu e-mail ainda não foi verificado'),
        findsOneWidget,
      );

      // Reenviar com sucesso
      await tester.tap(
        find.byKey(const ValueKey('verify_email_resend_button')),
      );
      await tester.pumpAndSettle();
      expect(authRepo.resendCalls, 1);
      expect(find.text('E-mail de verificação reenviado.'), findsOneWidget);

      // Reenviar com erro
      shouldFailResend = true;
      await tester.tap(
        find.byKey(const ValueKey('verify_email_resend_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Limite de envios atingido.'), findsOneWidget);
    },
  );

  testWidgets(
    'GoRouter redireciona conta não verificada para /verify-email e libera Home após validação',
    (tester) async {
      final authRepo = _VerifyTestAuthRepository(
        initialUser: const UserModel(
          id: 'u-1',
          name: 'Ana',
          email: 'ana@example.com',
          isEmailVerified: false,
        ),
        refreshHandler: (repo) async {
          repo.setVerified();
          return const Result.ok(true);
        },
      );
      final roleController = UserRoleModeController();
      final localeController = LocaleController();
      final appRouter = router(authRepo, roleController);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
            ChangeNotifierProvider<UserRoleModeController>.value(
              value: roleController,
            ),
            ChangeNotifierProvider<LocaleController>.value(
              value: localeController,
            ),
            ChangeNotifierProvider<PetRepository>.value(
              value: FakePetRepository(),
            ),
            ChangeNotifierProvider<ProviderRepository>.value(
              value: FakeProviderRepository(),
            ),
            ChangeNotifierProvider<NotificationRepository>.value(
              value: FakeNotificationRepository(),
            ),
          ],
          child: MaterialApp.router(
            locale: const Locale('pt', 'BR'),
            supportedLocales: const [Locale('pt', 'BR')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.lightTheme(),
            routerConfig: appRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Bloqueado na tela de verificação
      expect(find.byType(VerifyEmailScreen), findsOneWidget);

      // Ao confirmar verificação, libera a Home automaticamente
      await tester.tap(find.byKey(const ValueKey('verify_email_check_button')));
      await tester.pumpAndSettle();

      expect(find.byType(VerifyEmailScreen), findsNothing);
      expect(find.byKey(const ValueKey('nav_tab_explore')), findsOneWidget);
    },
  );
}
