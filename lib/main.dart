import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'data/repositories/auth/auth_repository.dart';
import 'routing/router.dart';
import 'ui/core/themes/theme_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: providersRemote,
      child: const DogmeApp(),
    ),
  );
}

class DogmeApp extends StatefulWidget {
  const DogmeApp({super.key});

  @override
  State<DogmeApp> createState() => _DogmeAppState();
}

class _DogmeAppState extends State<DogmeApp> {
  late final AuthRepository _authRepository;
  late final ThemeController _themeController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = context.read<AuthRepository>();
    _themeController = context.read<ThemeController>();
    _router = router(_authRepository);

    _authRepository.addListener(_syncTenantTheme);
    Future<void>.microtask(_authRepository.loadSession);
  }

  @override
  void dispose() {
    _authRepository.removeListener(_syncTenantTheme);
    _router.dispose();
    super.dispose();
  }

  void _syncTenantTheme() {
    if (_authRepository.isAuthenticated) {
      _themeController.applyTenantColors(_authRepository.currentTenant?.colors);
    } else {
      _themeController.resetTenantColors();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Dogme',
          debugShowCheckedModeBanner: false,
          supportedLocales: const [
            Locale('es', 'MX'),
            Locale('pt', 'BR'),
            Locale('en', 'US'),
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
