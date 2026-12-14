import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../routing/routes.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/role/user_role_mode_controller.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../view_models/profile_viewmodel.dart';

/// Tela de perfil com alternância de modo, seleção de parceiro e idioma.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.viewModel,
  });

  final ProfileViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final roleController = context.watch<UserRoleModeController>();
    final localeController = context.watch<LocaleController>();
    final authRepository = context.watch<AuthRepository>();

    final user = authRepository.currentUser ?? viewModel.user;
    final tenant = authRepository.currentTenant ?? viewModel.tenant;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navProfile),
        actions: const [
          NotificationsBellButton(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: dimens.edgeInsetsScreenSymmetric,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colorScheme.primaryContainer,
                            child: Text(
                              _initialsFor(user?.name),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? '',
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (user != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: dogmeColors.inkMuted,
                                    ),
                                  ),
                                ],
                                if (tenant != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    '${strings.activeBrandLabel}: ${tenant.name}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.primary,
                                    ),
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
                    child: ListTile(
                      key: const ValueKey('profile_partner_tile'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(Dimens.radiusMd),
                        ),
                        child: Icon(
                          Icons.handshake_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        strings.partnerSectionTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        tenant?.name ?? strings.partnerEmpty,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: dogmeColors.inkMuted,
                      ),
                      onTap: () => context.go(Routes.profilePartners),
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
                                  'profile_role_mode_selector',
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
                  ] else if (user?.canBecomeProvider == true) ...[
                    const SizedBox(height: 16),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        key: const ValueKey('profile_become_provider_tile'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(
                              Dimens.radiusMd,
                            ),
                          ),
                          child: Icon(
                            Icons.storefront_outlined,
                            size: 20,
                            color: colorScheme.secondary,
                          ),
                        ),
                        title: Text(
                          strings.becomeProviderTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          strings.becomeProviderSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: dogmeColors.inkMuted,
                        ),
                        onTap: () => context.push(Routes.providerRegister),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: ListenableBuilder(
                        listenable: viewModel.updateLocale,
                        builder: (context, _) {
                          final isUpdating = viewModel.updateLocale.running;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      strings.languageSectionTitle,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  if (isUpdating)
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                strings.languageSectionSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<AppLocale>(
                                  key: const ValueKey(
                                    'profile_locale_selector',
                                  ),
                                  showSelectedIcon: false,
                                  segments: [
                                    for (final appLocale in AppLocale.values)
                                      ButtonSegment<AppLocale>(
                                        value: appLocale,
                                        label: Text(appLocale.shortLabel),
                                        tooltip: appLocale.nativeName,
                                      ),
                                  ],
                                  selected: {localeController.appLocale},
                                  onSelectionChanged: isUpdating
                                      ? null
                                      : (selection) {
                                          if (selection.isNotEmpty) {
                                            viewModel.updateLocale.execute(
                                              selection.first,
                                            );
                                          }
                                        },
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                localeController.appLocale.nativeName,
                                key: const ValueKey('profile_locale_name'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListenableBuilder(
                    listenable: viewModel.logout,
                    builder: (context, _) {
                      final isRunning = viewModel.logout.running;
                      return OutlinedButton.icon(
                        key: const ValueKey('profile_logout_button'),
                        onPressed: isRunning ? null : viewModel.logout.execute,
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
        ),
      ),
    );
  }

  String _initialsFor(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return 'D';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
