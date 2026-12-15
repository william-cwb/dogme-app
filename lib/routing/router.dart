import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/notifications/notification_repository.dart';
import '../data/repositories/pets/pet_repository.dart';
import '../data/repositories/providers/provider_repository.dart';
import '../ui/auth/login/view_models/login_viewmodel.dart';
import '../ui/auth/login/widgets/login_screen.dart';
import '../ui/auth/register/view_models/register_viewmodel.dart';
import '../ui/auth/register/widgets/register_screen.dart';
import '../ui/core/localization/app_strings.dart';
import '../ui/core/localization/locale_controller.dart';
import '../ui/core/role/user_role_mode_controller.dart';
import '../ui/core/ui/app_navigation_shell.dart';
import '../ui/core/ui/placeholder_section_screen.dart';
import '../ui/home/view_models/home_viewmodel.dart';
import '../ui/home/widgets/home_screen.dart';
import '../ui/menu/widgets/menu_screen.dart';
import '../ui/notifications/view_models/notifications_viewmodel.dart';
import '../ui/notifications/widgets/notifications_screen.dart';
import '../ui/pets/create/view_models/pet_create_viewmodel.dart';
import '../ui/pets/create/widgets/pet_create_screen.dart';
import '../ui/pets/invite/view_models/pet_invite_viewmodel.dart';
import '../ui/pets/invite/widgets/pet_invite_screen.dart';
import '../ui/pets/list/view_models/pets_viewmodel.dart';
import '../ui/pets/list/widgets/pets_screen.dart';
import '../ui/pets/vaccines/view_models/pet_vaccines_viewmodel.dart';
import '../ui/pets/vaccines/widgets/pet_vaccines_screen.dart';
import '../ui/profile/view_models/profile_viewmodel.dart';
import '../ui/menu/view_models/menu_viewmodel.dart';
import '../ui/profile/widgets/partner_selection_screen.dart';
import '../ui/profile/widgets/profile_screen.dart';
import '../ui/provider/manage/view_models/provider_manage_viewmodel.dart';
import '../ui/provider/manage/widgets/provider_manage_screen.dart';
import '../ui/provider/register/view_models/provider_register_viewmodel.dart';
import '../ui/provider/register/widgets/provider_register_screen.dart';
import 'routes.dart';

/// Configuração principal do [GoRouter] reagindo ao [AuthRepository] e ao [UserRoleModeController].
GoRouter router(
  AuthRepository authRepository,
  UserRoleModeController roleModeController,
) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final tabTracker = _TabTransitionTracker();

  CustomTransitionPage<void> buildTabPage({
    required GoRouterState state,
    required Widget child,
  }) {
    final targetIndex = _tabIndexFor(
      state.matchedLocation,
      roleModeController.mode,
    );
    final direction = tabTracker.computeDirection(targetIndex);

    return CustomTransitionPage<void>(
      key: state.pageKey,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (direction == 0) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        }

        final curvedIn = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        final curvedOut = CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOutCubic,
        );

        final enterOffset = Tween<Offset>(
          begin: Offset(direction, 0),
          end: Offset.zero,
        ).animate(curvedIn);

        final exitOffset = Tween<Offset>(
          begin: Offset.zero,
          end: Offset(-tabTracker.lastDirection * 0.25, 0),
        ).animate(curvedOut);

        return SlideTransition(
          position: exitOffset,
          child: SlideTransition(position: enterOffset, child: child),
        );
      },
    );
  }

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    refreshListenable: Listenable.merge([authRepository, roleModeController]),
    redirect: (context, state) =>
        _redirect(authRepository, roleModeController, state),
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
        path: Routes.register,
        builder: (context, state) {
          return RegisterScreen(
            viewModel: RegisterViewModel(
              authRepository: context.read<AuthRepository>(),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.notifications,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          return NotificationsScreen(
            viewModel: NotificationsViewModel(
              repository: context.read<NotificationRepository>(),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.providerRegister,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          return ProviderRegisterScreen(
            viewModel: ProviderRegisterViewModel(
              providerRepository: context.read<ProviderRepository>(),
              authRepository: context.read<AuthRepository>(),
            ),
          );
        },
      ),
      GoRoute(
        path: Routes.providerServices,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          return ProviderManageScreen(
            viewModel: ProviderManageViewModel(
              providerRepository: context.read<ProviderRepository>(),
              authRepository: context.read<AuthRepository>(),
            ),
          );
        },
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppNavigationShell(
            location: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          // Abas — Proprietário de Pet
          GoRoute(
            path: Routes.home,
            pageBuilder: (context, state) {
              return buildTabPage(
                state: state,
                child: HomeScreen(
                  viewModel: HomeViewModel(
                    authRepository: context.read<AuthRepository>(),
                  ),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.pets,
            pageBuilder: (context, state) {
              return buildTabPage(
                state: state,
                child: PetsScreen(
                  viewModel: PetsViewModel(
                    petRepository: context.read<PetRepository>(),
                    authRepository: context.read<AuthRepository>(),
                  ),
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'new',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  return PetCreateScreen(
                    viewModel: PetCreateViewModel(
                      petRepository: context.read<PetRepository>(),
                    ),
                  );
                },
              ),
              GoRoute(
                path: ':petId/edit',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final petId = state.pathParameters['petId']!;
                  return PetCreateScreen(
                    viewModel: PetCreateViewModel(
                      petRepository: context.read<PetRepository>(),
                      petId: petId,
                    ),
                  );
                },
              ),
              GoRoute(
                path: ':petId/invite',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final petId = state.pathParameters['petId']!;
                  return PetInviteScreen(
                    viewModel: PetInviteViewModel(
                      petRepository: context.read<PetRepository>(),
                      petId: petId,
                    ),
                  );
                },
              ),
              GoRoute(
                path: ':petId/vaccines',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final petId = state.pathParameters['petId']!;
                  return PetVaccinesScreen(
                    viewModel: PetVaccinesViewModel(
                      petRepository: context.read<PetRepository>(),
                      petId: petId,
                    ),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: Routes.bookings,
            pageBuilder: (context, state) {
              final strings = AppStrings.of(context);
              return buildTabPage(
                state: state,
                child: PlaceholderSectionScreen(
                  title: strings.navBookings,
                  description: strings.bookingsScreenDescription,
                  icon: Icons.calendar_today_rounded,
                ),
              );
            },
          ),

          // Abas — Fornecedor / Prestador
          GoRoute(
            path: Routes.providerDashboard,
            pageBuilder: (context, state) {
              final strings = AppStrings.of(context);
              return buildTabPage(
                state: state,
                child: PlaceholderSectionScreen(
                  title: strings.navProviderDashboard,
                  description: strings.providerDashboardDescription,
                  icon: Icons.dashboard_rounded,
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.providerSchedule,
            pageBuilder: (context, state) {
              final strings = AppStrings.of(context);
              return buildTabPage(
                state: state,
                child: PlaceholderSectionScreen(
                  title: strings.navProviderSchedule,
                  description: strings.providerScheduleDescription,
                  icon: Icons.event_note_rounded,
                ),
              );
            },
          ),

          // Aba compartilhada — Menu (com atalhos para Perfil e Notificações)
          GoRoute(
            path: Routes.menu,
            pageBuilder: (context, state) {
              return buildTabPage(
                state: state,
                child: MenuScreen(
                  viewModel: MenuViewModel(
                    authRepository: context.read<AuthRepository>(),
                  ),
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'profile',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  return ProfileScreen(
                    viewModel: ProfileViewModel(
                      authRepository: context.read<AuthRepository>(),
                      localeController: context.read<LocaleController>(),
                    ),
                  );
                },
                routes: [
                  GoRoute(
                    path: 'partners',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      return PartnerSelectionScreen(
                        viewModel: ProfileViewModel(
                          authRepository: context.read<AuthRepository>(),
                          localeController: context.read<LocaleController>(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

int _tabIndexFor(String location, AppRoleMode mode) {
  if (location == Routes.menu || location.startsWith('${Routes.menu}/')) {
    return mode == AppRoleMode.provider ? 2 : 3;
  }

  return switch (mode) {
    AppRoleMode.petOwner => switch (location) {
      Routes.home => 0,
      Routes.pets => 1,
      Routes.bookings => 2,
      _ => 0,
    },
    AppRoleMode.provider => switch (location) {
      Routes.providerDashboard => 0,
      Routes.providerSchedule => 1,
      _ => 0,
    },
  };
}

class _TabTransitionTracker {
  int? _lastIndex;
  double lastDirection = 1.0;

  /// Retorna `1.0` ao avançar (direita → esquerda), `-1.0` ao voltar (esquerda → direita),
  /// ou `0.0` na primeira abertura / mesmo índice.
  double computeDirection(int nextIndex) {
    final previous = _lastIndex;
    _lastIndex = nextIndex;

    if (previous == null || previous == nextIndex) {
      return 0.0;
    }

    lastDirection = nextIndex > previous ? 1.0 : -1.0;
    return lastDirection;
  }
}

String? _redirect(
  AuthRepository authRepository,
  UserRoleModeController roleModeController,
  GoRouterState state,
) {
  final location = state.matchedLocation;

  if (!authRepository.isInitialized) {
    return location == Routes.splash ? null : Routes.splash;
  }

  final isLoggedIn = authRepository.isAuthenticated;
  final isGoingToAuth = location == Routes.login || location == Routes.register;
  final isAtSplash = location == Routes.splash;

  if (!isLoggedIn) {
    return isGoingToAuth ? null : Routes.login;
  }

  final user = authRepository.currentUser;
  final canUseProviderMode = user?.canUseProviderMode ?? false;
  final canBecomeProvider = user?.canBecomeProvider ?? false;
  final isEffectiveProviderMode =
      roleModeController.isProvider && canUseProviderMode;

  final defaultHome = isEffectiveProviderMode
      ? Routes.providerDashboard
      : Routes.home;

  if (isGoingToAuth || isAtSplash) {
    return defaultHome;
  }

  if (location == Routes.providerRegister && !canBecomeProvider) {
    return defaultHome;
  }

  if (location == Routes.providerServices &&
      !(user?.canManageProvider ?? false)) {
    return defaultHome;
  }

  if (isEffectiveProviderMode && Routes.isPetOwnerOnlyRoute(location)) {
    return Routes.providerDashboard;
  }

  if (!isEffectiveProviderMode && Routes.isProviderOnlyRoute(location)) {
    return Routes.home;
  }

  return null;
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
