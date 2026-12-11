import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/services/api/model/auth_models.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../view_models/profile_viewmodel.dart';

/// Página dedicada para selecionar o parceiro (tenant) ativo e retornar à tela anterior.
class PartnerSelectionScreen extends StatefulWidget {
  const PartnerSelectionScreen({
    super.key,
    required this.viewModel,
  });

  final ProfileViewModel viewModel;

  @override
  State<PartnerSelectionScreen> createState() => _PartnerSelectionScreenState();
}

class _PartnerSelectionScreenState extends State<PartnerSelectionScreen> {
  String? _selectingTenantId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadTenants.execute);
  }

  Future<void> _handleSelect(
    TenantModel partner,
    String? activeTenantId,
  ) async {
    final command = widget.viewModel.switchTenant;
    if (command.running) return;
    if (partner.id == activeTenantId) {
      _returnToPrevious();
      return;
    }

    setState(() {
      _selectingTenantId = partner.id;
    });

    await command.execute(partner.id);
    if (!mounted) return;

    if (command.completed) {
      command.clearResult();
      _selectingTenantId = null;
      _returnToPrevious();
      return;
    }

    setState(() {
      _selectingTenantId = null;
    });
  }

  void _returnToPrevious() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final authRepository = context.watch<AuthRepository>();

    final activeTenant = authRepository.currentTenant ?? widget.viewModel.tenant;
    final tenants = authRepository.accessibleTenants;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.partnerSelectTitle),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel.loadTenants,
            widget.viewModel.switchTenant,
          ]),
          builder: (context, _) {
            final isLoading = widget.viewModel.loadTenants.running;
            final isSwitching = widget.viewModel.switchTenant.running;
            final errorMessage = switch (widget.viewModel.switchTenant.result) {
              Error(:final error) => error,
              _ => switch (widget.viewModel.loadTenants.result) {
                Error(:final error) => error,
                _ => null,
              },
            };

            final options = tenants.isNotEmpty
                ? tenants
                : <TenantModel>[?activeTenant];

            if (isLoading && options.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: dimens.edgeInsetsScreenSymmetric,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Dimens.maxFormWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        strings.partnerSectionSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (errorMessage != null && errorMessage.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(Dimens.radiusMd),
                          ),
                          child: Text(
                            errorMessage,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (options.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              strings.partnerEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: dogmeColors.inkMuted,
                              ),
                            ),
                          ),
                        )
                      else
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < options.length; i++) ...[
                                if (i > 0) const Divider(),
                                _PartnerListTile(
                                  partner: options[i],
                                  isSelected: options[i].id == activeTenant?.id,
                                  isSelecting:
                                      isSwitching &&
                                      _selectingTenantId == options[i].id,
                                  enabled: !isSwitching,
                                  onTap: () => _handleSelect(
                                    options[i],
                                    activeTenant?.id,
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
            );
          },
        ),
      ),
    );
  }
}

class _PartnerListTile extends StatelessWidget {
  const _PartnerListTile({
    required this.partner,
    required this.isSelected,
    required this.isSelecting,
    required this.enabled,
    required this.onTap,
  });

  final TenantModel partner;
  final bool isSelected;
  final bool isSelecting;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brandColor = partner.colors?.primary ?? colorScheme.primary;

    return ListTile(
      key: ValueKey('partner_option_${partner.id}'),
      enabled: enabled,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: brandColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
        child: Icon(
          Icons.handshake_outlined,
          size: 20,
          color: brandColor,
        ),
      ),
      title: Text(
        partner.name,
        style: theme.textTheme.titleSmall?.copyWith(
          color: isSelected ? colorScheme.primary : colorScheme.onSurface,
        ),
      ),
      trailing: isSelecting
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.primary,
              ),
            )
          : isSelected
          ? Icon(
              Icons.check_circle_rounded,
              color: colorScheme.primary,
            )
          : null,
    );
  }
}
