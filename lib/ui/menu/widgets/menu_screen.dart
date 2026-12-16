import 'package:dogme_app/ui/menu/view_models/menu_viewmodel.dart';
import 'package:dogme_app/ui/widgets.dart/app_avatar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/notifications/notification_repository.dart';
import '../../../routing/routes.dart';
import '../../core/localization/app_strings.dart';
import '../../core/role/user_role_mode_controller.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/role_mode_switcher_chip.dart';

/// Tela principal da aba Menu com atalhos para Perfil e Notificações.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    final authRepository = context.watch<AuthRepository>();
    final roleController = context.watch<UserRoleModeController>();
    final unreadCount = context.select<NotificationRepository, int>(
      (repo) => repo.unreadCount,
    );

    final user = authRepository.currentUser;
    final tenant = authRepository.currentTenant;
    final showProviderServices =
        roleController.isProvider && (user?.canManageProvider ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navMenu),
        actions: const [RoleModeSwitcherChip()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: dimens.edgeInsetsScreenSymmetric,
          child: Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Dimens.maxFormWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              AppAvatar(user: user),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.name ?? '',
                                      style: theme.textTheme.titleMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (user != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        user.email,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    if (tenant != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        '${strings.activeBrandLabel}: ${tenant.name}',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _MenuItemTile(
                              key: const ValueKey('menu_profile_tile'),
                              icon: Icons.person_outline_rounded,
                              title: strings.navProfile,
                              subtitle: strings.menuProfileSubtitle,
                              onTap: () => context.go(Routes.profile),
                            ),
                            const Divider(),
                            _MenuItemTile(
                              key: const ValueKey('menu_notifications_tile'),
                              icon: Icons.notifications_outlined,
                              title: strings.notificationsTitle,
                              subtitle: strings.menuNotificationsSubtitle,
                              badgeCount: unreadCount,
                              onTap: () => context.push(Routes.notifications),
                            ),
                            if (showProviderServices) ...[
                              const Divider(),
                              _MenuItemTile(
                                key: const ValueKey(
                                  'menu_provider_services_tile',
                                ),
                                icon: Icons.storefront_outlined,
                                title: strings.providerManageTitle,
                                subtitle: strings.menuProviderManageSubtitle,
                                onTap: () =>
                                    context.push(Routes.providerServices),
                              ),
                            ],
                            if (user?.canBecomeProvider == true) ...[
                              const Divider(),
                              _MenuItemTile(
                                key: const ValueKey(
                                  'menu_become_provider_tile',
                                ),
                                icon: Icons.storefront_outlined,
                                title: strings.becomeProviderTitle,
                                subtitle: strings.becomeProviderSubtitle,
                                onTap: () =>
                                    context.push(Routes.providerRegister),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (user?.canUseProviderMode == true) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.roleModeSectionTitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.roleModeSectionSubtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: dogmeColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<AppRoleMode>(
                                    key: const ValueKey(
                                      'menu_role_mode_selector',
                                    ),
                                    showSelectedIcon: false,
                                    segments: [
                                      ButtonSegment<AppRoleMode>(
                                        value: AppRoleMode.petOwner,
                                        icon: const Icon(
                                          Icons.pets_rounded,
                                          size: 18,
                                        ),
                                        label: Text(strings.rolePetOwnerLabel),
                                      ),
                                      ButtonSegment<AppRoleMode>(
                                        value: AppRoleMode.provider,
                                        icon: const Icon(
                                          Icons.storefront_rounded,
                                          size: 18,
                                        ),
                                        label: Text(strings.roleProviderLabel),
                                      ),
                                    ],
                                    selected: {roleController.mode},
                                    onSelectionChanged: (selection) {
                                      if (selection.isNotEmpty) {
                                        roleController.setMode(selection.first);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      ListenableBuilder(
                        listenable: viewModel.logout,
                        builder: (context, _) {
                          final isRunning = viewModel.logout.running;
                          return OutlinedButton.icon(
                            key: const ValueKey('profile_logout_button'),
                            onPressed: isRunning
                                ? null
                                : viewModel.logout.execute,
                            icon: isRunning
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colorScheme.error,
                                    ),
                                  )
                                : Icon(
                                    Icons.logout_rounded,
                                    color: colorScheme.error,
                                  ),
                            label: Text(
                              strings.logoutButton,
                              style: TextStyle(color: colorScheme.error),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
        child: Icon(icon, size: 20, color: colorScheme.primary),
      ),
      title: Text(title, style: theme.textTheme.titleSmall),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(color: dogmeColors.inkMuted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0) ...[
            Badge(
              key: const ValueKey('menu_notifications_badge'),
              label: Text(badgeCount > 99 ? '99+' : '$badgeCount'),
            ),
            const SizedBox(width: 8),
          ],
          Icon(Icons.chevron_right_rounded, color: dogmeColors.inkMuted),
        ],
      ),
    );
  }
}
