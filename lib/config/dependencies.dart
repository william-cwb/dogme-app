import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_remote.dart';
import '../data/repositories/notifications/notification_repository.dart';
import '../data/repositories/notifications/notification_repository_remote.dart';
import '../data/repositories/pets/pet_repository.dart';
import '../data/repositories/pets/pet_repository_remote.dart';
import '../data/repositories/providers/provider_repository.dart';
import '../data/repositories/providers/provider_repository_remote.dart';
import '../data/repositories/service_requests/service_request_repository.dart';
import '../data/repositories/service_requests/service_request_repository_remote.dart';
import '../data/services/api/auth_api_client.dart';
import '../data/services/api/notification_api_client.dart';
import '../data/services/api/pet_api_client.dart';
import '../data/services/api/provider_api_client.dart';
import '../data/services/api/service_request_api_client.dart';
import '../data/services/secure_storage_service.dart';
import '../ui/core/localization/locale_controller.dart';
import '../ui/core/role/user_role_mode_controller.dart';
import '../ui/core/themes/theme_controller.dart';

/// Providers remotos no padrão de injeção de dependências do Flutter Compass App.
List<SingleChildWidget> get providersRemote {
  return [
    ChangeNotifierProvider<ThemeController>(
      create: (_) => ThemeController(),
    ),
    ChangeNotifierProvider<LocaleController>(
      create: (_) => LocaleController(),
    ),
    ChangeNotifierProvider<UserRoleModeController>(
      create: (_) => UserRoleModeController(),
    ),
    Provider<AuthApiClient>(
      create: (context) {
        final localeController = context.read<LocaleController>();
        return AuthApiClient(
          localeProvider: () => localeController.localeCode,
        );
      },
    ),
    Provider<NotificationApiClient>(
      create: (context) {
        final localeController = context.read<LocaleController>();
        return NotificationApiClient(
          localeProvider: () => localeController.localeCode,
        );
      },
    ),
    Provider<PetApiClient>(
      create: (context) {
        final localeController = context.read<LocaleController>();
        return PetApiClient(
          localeProvider: () => localeController.localeCode,
        );
      },
    ),
    Provider<ProviderApiClient>(
      create: (context) {
        final localeController = context.read<LocaleController>();
        return ProviderApiClient(
          localeProvider: () => localeController.localeCode,
        );
      },
    ),
    Provider<ServiceRequestApiClient>(
      create: (context) {
        final localeController = context.read<LocaleController>();
        return ServiceRequestApiClient(
          localeProvider: () => localeController.localeCode,
        );
      },
    ),
    Provider<SecureStorageService>(
      create: (_) => SecureStorageService(),
    ),
    ChangeNotifierProvider<AuthRepository>(
      create: (context) => AuthRepositoryRemote(
        authApiClient: context.read<AuthApiClient>(),
        secureStorageService: context.read<SecureStorageService>(),
      ),
    ),
    ChangeNotifierProvider<NotificationRepository>(
      create: (context) => NotificationRepositoryRemote(
        apiClient: context.read<NotificationApiClient>(),
        secureStorageService: context.read<SecureStorageService>(),
      ),
    ),
    ChangeNotifierProvider<PetRepository>(
      create: (context) => PetRepositoryRemote(
        apiClient: context.read<PetApiClient>(),
        secureStorageService: context.read<SecureStorageService>(),
      ),
    ),
    ChangeNotifierProvider<ProviderRepository>(
      create: (context) => ProviderRepositoryRemote(
        apiClient: context.read<ProviderApiClient>(),
        secureStorageService: context.read<SecureStorageService>(),
      ),
    ),
    ChangeNotifierProvider<ServiceRequestRepository>(
      create: (context) => ServiceRequestRepositoryRemote(
        apiClient: context.read<ServiceRequestApiClient>(),
        secureStorageService: context.read<SecureStorageService>(),
      ),
    ),
  ];
}
