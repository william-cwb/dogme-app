import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../ui/auth/login/view_models/login_viewmodel.dart';
import '../ui/auth/login/widgets/login_screen.dart';
import '../ui/home/view_models/home_viewmodel.dart';
import '../ui/home/widgets/home_screen.dart';
import 'routes.dart';

/// Configuração principal do [GoRouter] reagindo ao estado do [AuthRepository].
GoRouter router(AuthRepository authRepository) => GoRouter(
  initialLocation: Routes.home,
  refreshListenable: authRepository,
  redirect: (context, state) => _redirect(authRepository, state),
  routes: [
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const _SplashScreen(),
    ),
    GoRoute(
      path: Routes.login,
      builder: (context, state) {
        return LoginScreen(
          viewModel: LoginViewModel(
            authRepository: context.read<AuthRepository>(),
          ),
        );
      },
    ),
    GoRoute(
      path: Routes.home,
      builder: (context, state) {
        return HomeScreen(
          viewModel: HomeViewModel(
            authRepository: context.read<AuthRepository>(),
          ),
        );
      },
    ),
  ],
);

String? _redirect(AuthRepository authRepository, GoRouterState state) {
  final location = state.matchedLocation;

  if (!authRepository.isInitialized) {
    return location == Routes.splash ? null : Routes.splash;
  }

  final isLoggedIn = authRepository.isAuthenticated;
  final isGoingToLogin = location == Routes.login;
  final isAtSplash = location == Routes.splash;

  if (!isLoggedIn) {
    return isGoingToLogin ? null : Routes.login;
  }

  if (isGoingToLogin || isAtSplash) {
    return Routes.home;
  }

  return null;
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
