import 'dart:async';

import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/routing/router.dart';
import 'package:dogme_app/ui/auth/forgot_password/view_models/forgot_password_viewmodel.dart';
import 'package:dogme_app/ui/auth/forgot_password/widgets/forgot_password_screen.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class _ForgotTestAuthRepository extends AuthRepository {
  _ForgotTestAuthRepository({this.forgotHandler});

  final Future<Result<String>> Function(String email)? forgotHandler;
  final List<String> requestedEmails = [];

  @override
  bool get isAuthenticated => false;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => null;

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

  @override
  Future<Result<String>> forgotPassword(String email) async {
    requestedEmails.add(email);
    if (forgotHandler != null) return forgotHandler!(email);
    return const Result.ok('Link de recuperação enviado.');
  }
}

void main() {
  testWidgets(
    'ForgotPasswordScreen valida e-mail, exibe erro, loading, sucesso e permite reenviar',
    (tester) async {
      final completer = Completer<Result<String>>();
      var callCount = 0;
      final authRepo = _ForgotTestAuthRepository(
        forgotHandler: (email) {
          callCount++;
          if (callCount == 1) {
            return Future.value(const Result.error('Conta não encontrada.'));
          }
          if (callCount == 2) {
            return completer.future;
          }
          return Future.value(const Result.ok('Link reenviado com sucesso.'));
        },
      );
      final viewModel = ForgotPasswordViewModel(authRepository: authRepo);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: ForgotPasswordScreen(viewModel: viewModel),
        ),
      );

      // E-mail vazio
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pump();
      expect(find.text('Informe seu e-mail.'), findsOneWidget);

      // E-mail inválido
      await tester.enterText(
        find.byKey(const ValueKey('forgot_password_email_field')),
        'invalido',
      );
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pump();
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);

      // Erro da API -> exibe banner e limpa ao editar
      await tester.enterText(
        find.byKey(const ValueKey('forgot_password_email_field')),
        'naoexiste@example.com',
      );
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('forgot_password_error_banner')),
        findsOneWidget,
      );
      expect(find.text('Conta não encontrada.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('forgot_password_email_field')),
        'ana@example.com',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('forgot_password_error_banner')),
        findsNothing,
      );

      // Loading -> sucesso
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(const Result.ok('Link enviado para seu e-mail.'));
      await tester.pumpAndSettle();

      expect(find.text('Link enviado'), findsOneWidget);
      expect(find.textContaining('ana@example.com'), findsOneWidget);
      expect(find.text('Link enviado para seu e-mail.'), findsOneWidget);

      // Reenviar
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_resend_button')),
      );
      await tester.pumpAndSettle();
      expect(authRepo.requestedEmails, [
        'naoexiste@example.com',
        'ana@example.com',
        'ana@example.com',
      ]);
      expect(find.text('Link reenviado com sucesso.'), findsOneWidget);
    },
  );

  testWidgets(
    'LoginScreen navega para ForgotPasswordScreen pré-preenchendo o e-mail e retorna ao login',
    (tester) async {
      final authRepo = _ForgotTestAuthRepository();
      final roleController = UserRoleModeController();
      final localeController = LocaleController(
        initialLocale: AppLocale.ptBr,
        readPreference: (_) async => '',
        writePreference: (_, _) {},
      );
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
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('login_email_field')),
        'ana@example.com',
      );
      await tester.tap(
        find.byKey(const ValueKey('login_forgot_password_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('forgot_password_submit_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Link enviado'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('forgot_password_back_login_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('login_submit_button')), findsOneWidget);
    },
  );
}
