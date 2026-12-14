import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/ui/auth/register/view_models/register_viewmodel.dart';
import 'package:dogme_app/ui/auth/register/widgets/register_screen.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/profile/view_models/profile_viewmodel.dart';
import 'package:dogme_app/ui/profile/widgets/profile_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';

class _TestAuthRepository extends AuthRepository {
  UserModel? _user = const UserModel(
    id: 'u-1',
    name: 'Carlos',
    email: 'carlos@example.com',
    phone: '+5511988887777',
  );

  String? lastRegisteredName;
  String? lastRegisteredEmail;
  UpdateProfileRequest? lastProfileUpdate;

  @override
  bool get isAuthenticated => _user != null;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => _user;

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
  Future<Result<void>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    lastRegisteredName = name;
    lastRegisteredEmail = email;
    _user = UserModel(id: 'u-new', name: name, email: email);
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  Future<Result<UserModel>> updateProfile(UpdateProfileRequest request) async {
    lastProfileUpdate = request;
    _user = _user!.copyWith(
      name: request.name,
      phone: request.phone,
    );
    notifyListeners();
    return Result.ok(_user!);
  }

  @override
  Future<Result<void>> logout() async {
    _user = null;
    notifyListeners();
    return const Result.ok(null);
  }
}

void main() {
  testWidgets('RegisterScreen valida senhas e registra nova conta', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    final viewModel = RegisterViewModel(authRepository: authRepo);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: RegisterScreen(viewModel: viewModel),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey('register_name_field')),
      'Ana Silva',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_email_field')),
      'ana@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_password_field')),
      'secret1234',
    );
    await tester.enterText(
      find.byKey(const ValueKey('register_confirm_password_field')),
      'diferente',
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('register_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('register_submit_button')));
    await tester.pumpAndSettle();
    expect(authRepo.lastRegisteredEmail, isNull);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('register_confirm_password_field')),
      'secret1234',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('register_submit_button')),
    );
    await tester.tap(find.byKey(const ValueKey('register_submit_button')));
    await tester.pumpAndSettle();

    expect(authRepo.lastRegisteredName, 'Ana Silva');
    expect(authRepo.lastRegisteredEmail, 'ana@example.com');
  });

  testWidgets('ProfileScreen abre edição de perfil e atualiza nome e telefone', (
    tester,
  ) async {
    final authRepo = _TestAuthRepository();
    final localeController = LocaleController();
    final roleController = UserRoleModeController();
    final notifRepo = FakeNotificationRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepo,
      localeController: localeController,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthRepository>.value(value: authRepo),
          ChangeNotifierProvider<LocaleController>.value(
            value: localeController,
          ),
          ChangeNotifierProvider<UserRoleModeController>.value(
            value: roleController,
          ),
          ChangeNotifierProvider<NotificationRepository>.value(
            value: notifRepo,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('pt', 'BR'),
          theme: AppTheme.lightTheme(),
          home: ProfileScreen(viewModel: viewModel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('profile_edit_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('profile_edit_name_field')),
      'Carlos Atualizado',
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile_edit_phone_field')),
      '+5511977776666',
    );
    await tester.tap(find.byKey(const ValueKey('profile_edit_save_button')));
    await tester.pumpAndSettle();

    expect(authRepo.lastProfileUpdate?.name, 'Carlos Atualizado');
    expect(authRepo.lastProfileUpdate?.phone, '+5511977776666');
    expect(find.text('Carlos Atualizado'), findsOneWidget);
    expect(find.text('+5511977776666'), findsOneWidget);
  });
}
