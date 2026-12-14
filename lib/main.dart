import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'data/repositories/auth/auth_repository.dart';
import 'data/repositories/notifications/notification_repository.dart';
import 'data/repositories/pets/pet_repository.dart';
import 'data/repositories/providers/provider_repository.dart';
import 'routing/router.dart';
import 'ui/core/localization/locale_controller.dart';
import 'ui/core/role/user_role_mode_controller.dart';
import 'ui/core/themes/theme_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiProvider(providers: providersRemote, child: const DogmeApp()));
}

class DogmeApp extends StatefulWidget {
  const DogmeApp({super.key});

  @override
  State<DogmeApp> createState() => _DogmeAppState();
}

class _DogmeAppState extends State<DogmeApp> {
  late final AuthRepository _authRepository;
  late final NotificationRepository _notificationRepository;
  late final PetRepository? _petRepository;
  late final ProviderRepository? _providerRepository;
  late final ThemeController _themeController;
  late final LocaleController _localeController;
  late final UserRoleModeController _roleModeController;
  late final GoRouter _router;
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _authRepository = context.read<AuthRepository>();
    _notificationRepository = context.read<NotificationRepository>();
    _petRepository = context.read<PetRepository?>();
    _providerRepository = context.read<ProviderRepository?>();
    _themeController = context.read<ThemeController>();
    _localeController = context.read<LocaleController>();
    _roleModeController = context.read<UserRoleModeController>();
    _router = router(_authRepository, _roleModeController);

    _authRepository.addListener(_syncAuthEffects);
    Future<void>.microtask(() async {
      await _localeController.loadSavedLocale();
      await _roleModeController.loadSavedMode();
      await _authRepository.loadSession();
      if (mounted && _authRepository.isAuthenticated) {
        _wasAuthenticated = true;
        if (!(_authRepository.currentUser?.canUseProviderMode ?? false) &&
            _roleModeController.isProvider) {
          _roleModeController.setMode(AppRoleMode.petOwner);
        }
        await _notificationRepository.refreshUnreadCount();
      }
    });
  }

  @override
  void dispose() {
    _authRepository.removeListener(_syncAuthEffects);
    _router.dispose();
    super.dispose();
  }

  void _syncAuthEffects() {
    if (_authRepository.isAuthenticated) {
      _themeController.applyTenantColors(_authRepository.currentTenant?.colors);
      _localeController.syncFromUserLang(_authRepository.currentUser?.lang);
      if (!(_authRepository.currentUser?.canUseProviderMode ?? false) &&
          _roleModeController.isProvider) {
        _roleModeController.setMode(AppRoleMode.petOwner);
      }
      if (!_wasAuthenticated) {
        _wasAuthenticated = true;
        _notificationRepository.refreshUnreadCount();
      }
    } else {
      _wasAuthenticated = false;
      _themeController.resetTenantColors();
      _notificationRepository.clear();
      _petRepository?.clear();
      _providerRepository?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_themeController, _localeController]),
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Dogme',
          debugShowCheckedModeBanner: false,
          locale: _localeController.locale,
          supportedLocales: [
            for (final appLocale in AppLocale.values) appLocale.locale,
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: _themeController.lightTheme,
          darkTheme: _themeController.darkTheme,
          themeMode: _themeController.themeMode,
          routerConfig: _router,
        );
      },
    );
  }
}
