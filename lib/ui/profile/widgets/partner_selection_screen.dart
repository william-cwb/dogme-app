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

/// Página dedicada para selecionar um parceiro existente ou entrar em um novo por código.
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
  final _joinFormKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  String? _selectingTenantId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadTenants.execute);
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleSelect(
    TenantModel partner,
    String? activeTenantId,
  ) async {
    final command = widget.viewModel.switchTenant;
    if (command.running || widget.viewModel.joinTenant.running) return;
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

  Future<void> _handleJoinByCode() async {
    final form = _joinFormKey.currentState;
    if (form == null || !form.validate()) return;

    final command = widget.viewModel.joinTenant;
    if (command.running || widget.viewModel.switchTenant.running) return;

    FocusScope.of(context).unfocus();
    await command.execute(_codeController.text.trim());
    if (!mounted) return;

    if (command.completed) {
      command.clearResult();
      _codeController.clear();
      _returnToPrevious();
    }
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
            widget.viewModel.joinTenant,
          ]),
          builder: (context, _) {
            final isLoading = widget.viewModel.loadTenants.running;
            final isSwitching = widget.viewModel.switchTenant.running;
            final isJoining = widget.viewModel.joinTenant.running;
            final isBusy = isSwitching || isJoining;

            final listError = switch (widget.viewModel.switchTenant.result) {
              Error(:final error) => error,
              _ => switch (widget.viewModel.loadTenants.result) {
                Error(:final error) => error,
                _ => null,
              },
            };

            final joinError = switch (widget.viewModel.joinTenant.result) {
              Error(:final error) => error,
              _ => null,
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
                      if (listError != null && listError.isNotEmpty) ...[
                        _ErrorBox(message: listError),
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
                                  enabled: !isBusy,
                                  onTap: () => _handleSelect(
                                    options[i],
                                    activeTenant?.id,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                            key: _joinFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  strings.partnerJoinTitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  strings.partnerJoinSubtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: dogmeColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                if (joinError != null &&
                                    joinError.isNotEmpty) ...[
                                  _ErrorBox(
                                    key: const ValueKey(
                                      'partner_join_error_banner',
                                    ),
                                    message: joinError,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                TextFormField(
                                  key: const ValueKey('partner_code_field'),
                                  controller: _codeController,
                                  enabled: !isBusy,
                                  textInputAction: TextInputAction.done,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  onChanged: (_) {
                                    if (widget.viewModel.joinTenant.error) {
                                      widget.viewModel.joinTenant.clearResult();
                                    }
                                  },
                                  onFieldSubmitted: (_) => _handleJoinByCode(),
                                  decoration: InputDecoration(
                                    labelText: strings.partnerCodeLabel,
                                    hintText: strings.partnerCodeHint,
                                    prefixIcon: const Icon(
                                      Icons.key_outlined,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return strings.partnerCodeRequired;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 14),
                                FilledButton(
                                  key: const ValueKey('partner_join_button'),
                                  onPressed: isBusy ? null : _handleJoinByCode,
                                  child: isJoining
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: colorScheme.onPrimary,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(strings.partnerJoiningButton),
                                          ],
                                        )
                                      : Text(strings.partnerJoinButton),
                                ),
                              ],
                            ),
                          ),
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

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({
    super.key,
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onErrorContainer,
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
