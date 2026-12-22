import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/services/api/model/notification_models.dart';
import '../ui/core/localization/app_strings.dart';
import '../ui/core/role/user_role_mode_controller.dart';
import '../ui/core/themes/colors.dart';
import 'routes.dart';

/// Destino resolvido a partir do contexto de uma [AppNotification].
@immutable
class NotificationTarget {
  const NotificationTarget({
    required this.route,
    this.requiredRoleMode,
    this.extra,
  });

  final String route;
  final AppRoleMode? requiredRoleMode;
  final Object? extra;
}

/// Resolve e navega para a tela de contexto de uma notificação.
///
/// Centraliza o mapeamento por `route` explícita, `data` e `type` para facilitar
/// plugar novas telas de detalhe (ex.: `/bookings/:id`, `/pets/:id`) no futuro.
abstract final class NotificationRouter {
  static NotificationTarget? resolve(AppNotification notification) {
    final explicitRoute = notification.explicitRoute;
    if (explicitRoute != null) {
      return NotificationTarget(
        route: explicitRoute,
        requiredRoleMode: _inferRoleMode(explicitRoute, notification.data),
        extra: notification,
      );
    }

    final data = notification.data;
    final typeLower = notification.type.toLowerCase();
    final contextLower = (notification.contextType ?? '').toLowerCase();
    final audience = (data['audience'] ?? data['role_mode'] ?? '')
        .toString()
        .toLowerCase();
    final isProviderContext =
        audience == 'provider' ||
        typeLower.contains('provider') ||
        contextLower.contains('provider');

    // Solicitações de serviço
    if (data.containsKey('service_request_id') ||
        typeLower.contains('servicerequest') ||
        contextLower == 'service_request') {
      return NotificationTarget(
        route: isProviderContext ? Routes.providerRequests : Routes.bookings,
        requiredRoleMode: isProviderContext
            ? AppRoleMode.provider
            : AppRoleMode.petOwner,
        extra: notification,
      );
    }

    // Agendamentos / Reservas
    if (data.containsKey('booking_id') ||
        data.containsKey('appointment_id') ||
        typeLower.contains('booking') ||
        typeLower.contains('appointment') ||
        contextLower == 'booking') {
      return NotificationTarget(
        route: isProviderContext ? Routes.providerSchedule : Routes.bookings,
        requiredRoleMode: isProviderContext
            ? AppRoleMode.provider
            : AppRoleMode.petOwner,
        extra: notification,
      );
    }

    // Pets e Vacinas
    if (data.containsKey('pet_id') ||
        data.containsKey('vaccine_id') ||
        typeLower.contains('pet') ||
        typeLower.contains('vaccine') ||
        contextLower == 'pet') {
      return NotificationTarget(
        route: Routes.pets,
        requiredRoleMode: AppRoleMode.petOwner,
        extra: notification,
      );
    }

    // Convites / Serviços / Painel do Fornecedor
    if (data.containsKey('service_id') ||
        typeLower.contains('service') ||
        contextLower == 'service') {
      return NotificationTarget(
        route: Routes.providerServices,
        requiredRoleMode: AppRoleMode.provider,
        extra: notification,
      );
    }

    if (data.containsKey('provider_id') ||
        data.containsKey('invitation_id') ||
        typeLower.contains('provider') ||
        typeLower.contains('invitation')) {
      return NotificationTarget(
        route: Routes.providerDashboard,
        requiredRoleMode: AppRoleMode.provider,
        extra: notification,
      );
    }

    // Parceiro / Tenant
    if (data.containsKey('tenant_id') ||
        typeLower.contains('tenant') ||
        typeLower.contains('partner')) {
      return NotificationTarget(
        route: Routes.profilePartners,
        extra: notification,
      );
    }

    // Perfil / Conta
    if (typeLower.contains('profile') ||
        typeLower.contains('account') ||
        typeLower.contains('user')) {
      return NotificationTarget(
        route: Routes.profile,
        extra: notification,
      );
    }

    return null;
  }

  static Future<void> open(
    BuildContext context,
    AppNotification notification, {
    required UserRoleModeController roleModeController,
  }) async {
    final target = resolve(notification);
    if (target != null) {
      if (target.requiredRoleMode != null &&
          roleModeController.mode != target.requiredRoleMode) {
        roleModeController.setMode(target.requiredRoleMode!);
      }
      context.go(target.route, extra: target.extra);
      return;
    }

    await _showNotificationDetailsSheet(context, notification);
  }

  static AppRoleMode? _inferRoleMode(
    String route,
    Map<String, dynamic> data,
  ) {
    if (Routes.isProviderOnlyRoute(route)) return AppRoleMode.provider;
    if (Routes.isPetOwnerOnlyRoute(route)) return AppRoleMode.petOwner;
    final audience = (data['audience'] ?? data['role_mode'] ?? '')
        .toString()
        .toLowerCase();
    if (audience == 'provider') return AppRoleMode.provider;
    if (audience == 'pet_owner') return AppRoleMode.petOwner;
    return null;
  }

  static Future<void> _showNotificationDetailsSheet(
    BuildContext context,
    AppNotification notification,
  ) {
    final theme = Theme.of(context);
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  notification.title,
                  style: theme.textTheme.titleLarge,
                ),
                if (notification.body.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    notification.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(strings.closeButton),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
