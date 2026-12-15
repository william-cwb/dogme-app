import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/ui/notifications_bell_button.dart';
import '../../../core/ui/role_mode_switcher_chip.dart';
import '../../register/widgets/provider_register_screen.dart'
    show ProviderDocumentPickerCallback;
import '../view_models/provider_manage_viewmodel.dart';
import 'provider_documents_screen.dart';
import 'provider_locations_screen.dart';
import 'provider_members_screen.dart';
import 'provider_profile_screen.dart';
import 'provider_services_screen.dart';

/// Hub de configurações do fornecedor que abre telas dedicadas para cada seção.
class ProviderManageScreen extends StatefulWidget {
  const ProviderManageScreen({
    super.key,
    required this.viewModel,
    this.documentPicker,
  });

  final ProviderManageViewModel viewModel;

  /// Injetável em testes para simular seleção de arquivo sem plugins nativos.
  final ProviderDocumentPickerCallback? documentPicker;

  @override
  State<ProviderManageScreen> createState() => _ProviderManageScreenState();
}

class _ProviderManageScreenState extends State<ProviderManageScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadAll.execute);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  String _providerStatusLabel(AppStrings strings, String status) {
    return switch (status) {
      'active' => strings.providerStatusActive,
      'refused' => strings.providerStatusRefused,
      'suspended' => strings.providerStatusSuspended,
      'blocked' => strings.providerStatusBlocked,
      'incomplete' => strings.providerStatusIncomplete,
      _ => strings.providerStatusUnderReview,
    };
  }

  Future<void> _openSection(Widget screen) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.viewModel.loadAll,
      ]),
      builder: (context, _) {
        final provider = widget.viewModel.provider;
        final isLoading = widget.viewModel.loadAll.running;
        final loadError = switch (widget.viewModel.loadAll.result) {
          Error(:final error) => error,
          _ => null,
        };
        final rejectedCount = widget.viewModel.rejectedDocumentsCount;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTitle),
            actions: const [
              RoleModeSwitcherChip(),
              NotificationsBellButton(),
            ],
          ),
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (isLoading && provider == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider == null) {
                  return Center(
                    child: Padding(
                      padding: dimens.edgeInsetsScreenSymmetric,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 40,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            loadError ?? strings.providerManageLoadError,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: widget.viewModel.loadAll.execute,
                            child: Text(strings.retryButton),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final isOrganization =
                    provider.type == ProviderType.organization;

                return RefreshIndicator(
                  onRefresh: widget.viewModel.loadAll.execute,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: dimens.edgeInsetsScreenSymmetric,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Dimens.maxFormWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ProviderStatusCard(
                              provider: provider,
                              statusLabel: _providerStatusLabel(
                                strings,
                                provider.status,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Card(
                              key: const ValueKey('provider_manage_menu'),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _ProviderSectionTile(
                                    key: const ValueKey(
                                      'provider_manage_menu_services',
                                    ),
                                    icon: Icons.pets_rounded,
                                    title: strings.providerManageTabServices,
                                    count: provider.services.length,
                                    onTap: () => _openSection(
                                      ProviderServicesScreen(
                                        viewModel: widget.viewModel,
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  _ProviderSectionTile(
                                    key: const ValueKey(
                                      'provider_manage_menu_documents',
                                    ),
                                    icon: Icons.description_outlined,
                                    title: strings.providerManageTabDocuments,
                                    alertCount: rejectedCount,
                                    onTap: () => _openSection(
                                      ProviderDocumentsScreen(
                                        viewModel: widget.viewModel,
                                        documentPicker: widget.documentPicker,
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  _ProviderSectionTile(
                                    key: const ValueKey(
                                      'provider_manage_menu_locations',
                                    ),
                                    icon: Icons.location_on_outlined,
                                    title: strings.providerManageTabLocations,
                                    count: widget.viewModel.locations.length,
                                    onTap: () => _openSection(
                                      ProviderLocationsScreen(
                                        viewModel: widget.viewModel,
                                      ),
                                    ),
                                  ),
                                  if (isOrganization) ...[
                                    const Divider(),
                                    _ProviderSectionTile(
                                      key: const ValueKey(
                                        'provider_manage_menu_members',
                                      ),
                                      icon: Icons.groups_outlined,
                                      title: strings.providerManageTabMembers,
                                      count: widget.viewModel.members.length,
                                      onTap: () => _openSection(
                                        ProviderMembersScreen(
                                          viewModel: widget.viewModel,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const Divider(),
                                  _ProviderSectionTile(
                                    key: const ValueKey(
                                      'provider_manage_menu_profile',
                                    ),
                                    icon: Icons.storefront_outlined,
                                    title: strings.providerManageTabProfile,
                                    onTap: () => _openSection(
                                      ProviderProfileScreen(
                                        viewModel: widget.viewModel,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ProviderSectionTile extends StatelessWidget {
  const _ProviderSectionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.count,
    this.alertCount = 0,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final int? count;
  final int alertCount;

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
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alertCount > 0) ...[
            Badge(
              backgroundColor: colorScheme.error,
              textColor: colorScheme.onError,
              label: Text('$alertCount'),
            ),
            const SizedBox(width: 8),
          ] else if (count != null && count! > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dogmeColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: dogmeColors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Icon(Icons.chevron_right_rounded, color: dogmeColors.inkMuted),
        ],
      ),
    );
  }
}

class _ProviderStatusCard extends StatelessWidget {
  const _ProviderStatusCard({
    required this.provider,
    required this.statusLabel,
  });

  final ProviderModel provider;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    final isDanger =
        provider.status == 'refused' ||
        provider.status == 'suspended' ||
        provider.status == 'blocked';
    final isActive = provider.status == 'active';

    final badgeBg = isDanger
        ? colorScheme.errorContainer
        : isActive
        ? colorScheme.primaryContainer
        : colorScheme.secondaryContainer;
    final badgeFg = isDanger
        ? colorScheme.onErrorContainer
        : isActive
        ? colorScheme.primary
        : colorScheme.onSecondaryContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
              ),
              child: Icon(
                Icons.storefront_rounded,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.businessName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    provider.businessDocument,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                statusLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: badgeFg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
