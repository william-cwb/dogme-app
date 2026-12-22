import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/notifications/notification_repository.dart';
import '../data/repositories/pets/pet_repository.dart';
import '../data/repositories/providers/provider_repository.dart';
import '../data/repositories/service_requests/service_request_repository.dart';
import '../data/services/api/model/provider_models.dart';
import '../ui/auth/forgot_password/view_models/forgot_password_viewmodel.dart';
import '../ui/auth/forgot_password/widgets/forgot_password_screen.dart';
import '../ui/auth/login/view_models/login_viewmodel.dart';
import '../ui/auth/login/widgets/login_screen.dart';
import '../ui/auth/register/view_models/register_viewmodel.dart';
import '../ui/auth/register/widgets/register_screen.dart';
import '../ui/auth/verify_email/view_models/verify_email_viewmodel.dart';
import '../ui/auth/verify_email/widgets/verify_email_screen.dart';
import '../ui/core/localization/app_strings.dart';
import '../ui/core/localization/locale_controller.dart';
import '../ui/core/role/user_role_mode_controller.dart';
import '../ui/core/ui/app_navigation_shell.dart';
import '../ui/core/ui/placeholder_section_screen.dart';
import '../ui/explore/view_models/provider_detail_viewmodel.dart';
import '../ui/explore/widgets/provider_detail_screen.dart';
import '../ui/home/widgets/home_screen.dart';
import '../ui/menu/view_models/menu_viewmodel.dart';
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
import '../ui/profile/widgets/partner_selection_screen.dart';
import '../ui/profile/widgets/profile_screen.dart';
import '../ui/provider/manage/view_models/provider_manage_viewmodel.dart';
import '../ui/provider/manage/widgets/provider_manage_screen.dart';
import '../ui/provider/register/view_models/provider_register_viewmodel.dart';
import '../ui/provider/register/widgets/provider_register_screen.dart';
import '../ui/provider/requests/widgets/provider_service_requests_screen.dart';
import '../ui/requests/view_models/service_request_create_viewmodel.dart';
import '../ui/requests/widgets/service_request_create_screen.dart';
import '../ui/requests/widgets/service_requests_screen.dart';
import 'routes.dart';

/// Índices das branches do [StatefulShellRoute.indexedStack].
abstract final class AppShellBranch {
  static const home = 0;
  static const pets = 1;
  static const bookings = 2;
  static const providerDashboard = 3;
  static const providerRequests = 4;
  static const providerSchedule = 5;
  static const menu = 6;
}

/// Configuração principal do [GoRouter] com nested navigation via
/// [StatefulShellRoute.indexedStack], mantendo o bottom navigation visível
/// nas navegações internas de cada aba.
GoRouter router(
  AuthRepository authRepository,
  UserRoleModeController roleModeController,
) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shellHome');
  final petsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shellPets');
  final bookingsNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'shellBookings',
  );
  final providerDashboardNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'shellProviderDashboard',
  );
  final providerRequestsNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'shellProviderRequests',
  );
  final providerScheduleNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'shellProviderSchedule',
  );
  final menuNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shellMenu');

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
        path: Routes.forgotPassword,
        builder: (context, state) {
          final initialEmail = state.extra is String
              ? state.extra! as String
              : null;
          return ForgotPasswordScreen(
            viewModel: ForgotPasswordViewModel(
              authRepository: context.read<AuthRepository>(),
            ),
            initialEmail: initialEmail,
          );
        },
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (context, state) {
          return VerifyEmailScreen(
            viewModel: VerifyEmailViewModel(
              authRepository: context.read<AuthRepository>(),
            ),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0 — Proprietário de Pet: Explorar / Home (+ detalhe do fornecedor)
          StatefulShellBranch(
            navigatorKey: homeNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.home,
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const HomeScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'explore/providers/:providerId',
                    builder: (context, state) {
                      final providerId = state.pathParameters['providerId']!;
                      final initialProvider = state.extra is ProviderModel
                          ? state.extra! as ProviderModel
                          : null;
                      return ProviderDetailScreen(
                        viewModel: ProviderDetailViewModel(
                          providerRepository: context
                              .read<ProviderRepository>(),
                          providerId: providerId,
                          initialProvider: initialProvider,
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'request',
                        builder: (context, state) {
                          final providerId =
                              state.pathParameters['providerId']!;
                          final initialProvider = state.extra is ProviderModel
                              ? state.extra! as ProviderModel
                              : null;
                          return ServiceRequestCreateScreen(
                            viewModel: ServiceRequestCreateViewModel(
                              authRepository: context.read<AuthRepository>(),
                              petRepository: context.read<PetRepository>(),
                              providerRepository: context
                                  .read<ProviderRepository>(),
                              serviceRequestRepository: context
                                  .read<ServiceRequestRepository>(),
                              directProvider: initialProvider,
                              directProviderId: providerId,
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

          // Branch 1 — Proprietário de Pet: Meus Pets (+ subrotas mantendo bottom bar)
          StatefulShellBranch(
            navigatorKey: petsNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.pets,
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: PetsScreen(
                    viewModel: PetsViewModel(
                      petRepository: context.read<PetRepository>(),
                      authRepository: context.read<AuthRepository>(),
                      providerRepository: context.read<ProviderRepository?>(),
                    ),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'new',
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
            ],
          ),

          // Branch 2 — Proprietário de Pet: Solicitações / Reservas
          StatefulShellBranch(
            navigatorKey: bookingsNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.bookings,
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const ServiceRequestsScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (context, state) {
                      final initialUrgent =
                          state.uri.queryParameters['urgent'] == '1';
                      return ServiceRequestCreateScreen(
                        viewModel: ServiceRequestCreateViewModel(
                          authRepository: context.read<AuthRepository>(),
                          petRepository: context.read<PetRepository>(),
                          providerRepository: context
                              .read<ProviderRepository>(),
                          serviceRequestRepository: context
                              .read<ServiceRequestRepository>(),
                          initialUrgent: initialUrgent,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 3 — Fornecedor: Painel
          StatefulShellBranch(
            navigatorKey: providerDashboardNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.providerDashboard,
                pageBuilder: (context, state) {
                  final strings = AppStrings.of(context);
                  return NoTransitionPage<void>(
                    key: state.pageKey,
                    child: PlaceholderSectionScreen(
                      title: strings.navProviderDashboard,
                      description: strings.providerDashboardDescription,
                      icon: Icons.dashboard_rounded,
                    ),
                  );
                },
              ),
            ],
          ),

          // Branch 4 — Fornecedor: Pedidos de serviço
          StatefulShellBranch(
            navigatorKey: providerRequestsNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.providerRequests,
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const ProviderServiceRequestsScreen(),
                ),
              ),
            ],
          ),

          // Branch 5 — Fornecedor: Agenda
          StatefulShellBranch(
            navigatorKey: providerScheduleNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.providerSchedule,
                pageBuilder: (context, state) {
                  final strings = AppStrings.of(context);
                  return NoTransitionPage<void>(
                    key: state.pageKey,
                    child: PlaceholderSectionScreen(
                      title: strings.navProviderSchedule,
                      description: strings.providerScheduleDescription,
                      icon: Icons.event_note_rounded,
                    ),
                  );
                },
              ),
            ],
          ),

          // Branch 5 — Aba compartilhada: Menu (+ Perfil, Parceiros, Notificações, Fornecedor)
          StatefulShellBranch(
            navigatorKey: menuNavigatorKey,
            routes: [
              GoRoute(
                path: Routes.menu,
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: MenuScreen(
                    viewModel: MenuViewModel(
                      authRepository: context.read<AuthRepository>(),
                    ),
                  ),
                ),
                routes: [
                  GoRoute(
                    path: 'profile',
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
                        builder: (context, state) {
                          return PartnerSelectionScreen(
                            viewModel: ProfileViewModel(
                              authRepository: context.read<AuthRepository>(),
                              localeController: context
                                  .read<LocaleController>(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: Routes.notifications,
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
                builder: (context, state) {
                  return ProviderManageScreen(
                    viewModel: ProviderManageViewModel(
                      providerRepository: context.read<ProviderRepository>(),
                      authRepository: context.read<AuthRepository>(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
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
  final isGoingToAuth =
      location == Routes.login ||
      location == Routes.register ||
      location == Routes.forgotPassword;
  final isAtVerifyEmail = location == Routes.verifyEmail;
  final isAtSplash = location == Routes.splash;

  if (!isLoggedIn) {
    return isGoingToAuth ? null : Routes.login;
  }

  final user = authRepository.currentUser;
  if (user != null && !user.isEmailVerified) {
    return isAtVerifyEmail ? null : Routes.verifyEmail;
  }

  final canUseProviderMode = user?.canUseProviderMode ?? false;
  final canBecomeProvider = user?.canBecomeProvider ?? false;
  final isEffectiveProviderMode =
      roleModeController.isProvider && canUseProviderMode;

  final defaultHome = isEffectiveProviderMode
      ? Routes.providerDashboard
      : Routes.home;

  if (isGoingToAuth || isAtVerifyEmail || isAtSplash) {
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
