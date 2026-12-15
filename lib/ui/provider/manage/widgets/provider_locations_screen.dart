import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/provider_manage_viewmodel.dart';
import 'provider_location_form_screen.dart';

/// Tela dedicada para gerenciar os locais de atendimento do fornecedor.
class ProviderLocationsScreen extends StatefulWidget {
  const ProviderLocationsScreen({
    super.key,
    required this.viewModel,
  });

  final ProviderManageViewModel viewModel;

  @override
  State<ProviderLocationsScreen> createState() =>
      _ProviderLocationsScreenState();
}

class _ProviderLocationsScreenState extends State<ProviderLocationsScreen> {
  Future<void> _openLocationForm({ProviderLocationModel? initial}) async {
    final strings = AppStrings.of(context);
    final payload = await Navigator.of(context, rootNavigator: true)
        .push<SaveProviderLocationRequest>(
          MaterialPageRoute<SaveProviderLocationRequest>(
            builder: (_) => ProviderLocationFormScreen(
              initialLocation: initial,
            ),
          ),
        );

    if (!mounted || payload == null) return;

    await widget.viewModel.saveLocation.execute((
      locationId: initial?.id,
      request: payload,
    ));
    if (!mounted) return;

    switch (widget.viewModel.saveLocation.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerLocationSavedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  Future<void> _confirmDeleteLocation(ProviderLocationModel location) async {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.providerLocationDeleteTitle),
        content: Text(strings.providerLocationDeleteMessage(location.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelButton),
          ),
          TextButton(
            key: const ValueKey('provider_location_confirm_delete'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              strings.confirmButton,
              style: TextStyle(
                color: colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await widget.viewModel.deleteLocation.execute(location.id);
    if (!mounted) return;

    switch (widget.viewModel.deleteLocation.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerLocationDeletedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.viewModel.saveLocation,
        widget.viewModel.deleteLocation,
      ]),
      builder: (context, _) {
        final locations = widget.viewModel.locations;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTabLocations),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('provider_manage_add_location_fab'),
            onPressed: widget.viewModel.saveLocation.running
                ? null
                : () => _openLocationForm(),
            icon: const Icon(Icons.add_location_alt_outlined),
            label: Text(strings.providerLocationAddButton),
          ),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: widget.viewModel.loadAll.execute,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: dimens.edgeInsetsScreenSymmetric,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: locations.isEmpty
                        ? Card(
                            key: const ValueKey('provider_locations_empty_state'),
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        Dimens.radiusLg,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.location_on_outlined,
                                      size: 28,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    strings.providerLocationEmptyTitle,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    strings.providerLocationEmptySubtitle,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: dogmeColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final loc in locations) ...[
                                Card(
                                  key: ValueKey(
                                    'provider_location_card_${loc.id}',
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: colorScheme.primaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              Dimens.radiusMd,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.location_on_outlined,
                                            size: 20,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                loc.name,
                                                style:
                                                    theme.textTheme.titleSmall,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                loc.formattedAddress,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          dogmeColors.inkMuted,
                                                    ),
                                              ),
                                              if (loc.phone != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  loc.phone!,
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: dogmeColors
                                                            .inkMuted,
                                                      ),
                                                ),
                                              ],
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 6,
                                                children: [
                                                  if (loc.isDefault)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: colorScheme
                                                            .primaryContainer,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              999,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        strings
                                                            .providerLocationDefaultBadge,
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: colorScheme
                                                                  .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                    ),
                                                  if (loc.serviceAllDays)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: dogmeColors
                                                            .surfaceSubtle,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              999,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        strings
                                                            .providerLocationAllDaysBadge,
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: colorScheme
                                                                  .onSurfaceVariant,
                                                            ),
                                                      ),
                                                    ),
                                                  if (!loc.isActive)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: dogmeColors
                                                            .surfaceSubtle,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              999,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        strings
                                                            .providerMemberStatusInactive,
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: dogmeColors
                                                                  .inkMuted,
                                                            ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          key: ValueKey(
                                            'provider_location_edit_${loc.id}',
                                          ),
                                          onPressed: () =>
                                              _openLocationForm(initial: loc),
                                          icon: Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                            color: dogmeColors.inkMuted,
                                          ),
                                        ),
                                        IconButton(
                                          key: ValueKey(
                                            'provider_location_delete_${loc.id}',
                                          ),
                                          onPressed: () =>
                                              _confirmDeleteLocation(loc),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            size: 20,
                                            color: colorScheme.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              const SizedBox(height: 64),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
