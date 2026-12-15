import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/provider_manage_viewmodel.dart';
import 'provider_add_service_screen.dart';

/// Tela dedicada para gerenciar os serviços oferecidos pelo fornecedor.
class ProviderServicesScreen extends StatefulWidget {
  const ProviderServicesScreen({
    super.key,
    required this.viewModel,
  });

  final ProviderManageViewModel viewModel;

  @override
  State<ProviderServicesScreen> createState() => _ProviderServicesScreenState();
}

class _ProviderServicesScreenState extends State<ProviderServicesScreen> {
  String _modalityLabel(AppStrings strings, ServiceModality modality) {
    return switch (modality) {
      ServiceModality.atHome => strings.providerModalityAtHome,
      ServiceModality.onSite => strings.providerModalityOnSite,
      ServiceModality.remote => strings.providerModalityRemote,
    };
  }

  Future<void> _openAddServicesPage() async {
    final strings = AppStrings.of(context);
    final available = widget.viewModel.availableCatalogServicesToAdd;

    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerManageAllServicesAdded)),
      );
      return;
    }

    final selections = await Navigator.of(context, rootNavigator: true)
        .push<List<CreateProviderServiceRequest>>(
          MaterialPageRoute<List<CreateProviderServiceRequest>>(
            builder: (_) => ProviderAddServiceScreen(
              availableServices: available,
            ),
          ),
        );

    if (!mounted || selections == null || selections.isEmpty) return;

    String? lastError;
    var addedCount = 0;
    for (final request in selections) {
      await widget.viewModel.addService.execute(request);
      if (!mounted) return;
      final result = widget.viewModel.addService.result;
      if (result is Ok<ProviderServiceModel>) {
        addedCount++;
        widget.viewModel.addService.clearResult();
      } else if (result is Error<ProviderServiceModel>) {
        lastError = result.error;
      }
    }

    if (!mounted) return;
    if (addedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerManageServiceAddedSuccess)),
      );
    } else if (lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(lastError)),
      );
    }
  }

  Future<void> _confirmRemoveService(ProviderServiceModel service) async {
    final strings = AppStrings.of(context);
    final serviceName = service.catalogServiceName ?? service.catalogServiceId;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.providerManageRemoveServiceTitle),
          content: Text(
            strings.providerManageRemoveServiceMessage(serviceName),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.petGuestRemoveConfirmButton),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    await widget.viewModel.removeService.execute(service.id);
    if (!mounted) return;

    final result = widget.viewModel.removeService.result;
    if (result is Ok<void>) {
      widget.viewModel.removeService.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerManageServiceRemovedSuccess)),
      );
    } else if (result is Error<void>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error)),
      );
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
        widget.viewModel.addService,
        widget.viewModel.removeService,
      ]),
      builder: (context, _) {
        final services = widget.viewModel.provider?.services ?? const [];
        final isBusy =
            widget.viewModel.removeService.running ||
            widget.viewModel.addService.running;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTabServices),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('provider_manage_add_service_fab'),
            onPressed: widget.viewModel.addService.running
                ? null
                : _openAddServicesPage,
            icon: const Icon(Icons.add_rounded),
            label: Text(strings.providerManageAddServiceButton),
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
                    child: services.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 96),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.work_outline_rounded,
                                      size: 36,
                                      color: dogmeColors.inkMuted,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      strings.providerManageNoServices,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: dogmeColors.inkMuted,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...services.map((service) {
                                final serviceName =
                                    service.catalogServiceName ??
                                    service.catalogServiceId;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Card(
                                    key: ValueKey(
                                      'provider_manage_service_${service.id}',
                                    ),
                                    child: ListTile(
                                      leading: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: colorScheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            Dimens.radiusSm,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.pets_rounded,
                                          size: 20,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                      title: Text(
                                        serviceName,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      subtitle: Text(
                                        _modalityLabel(
                                          strings,
                                          service.modality,
                                        ),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                      ),
                                      trailing: IconButton(
                                        key: ValueKey(
                                          'provider_manage_remove_service_${service.id}',
                                        ),
                                        tooltip: strings
                                            .providerManageRemoveServiceTitle,
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          color: colorScheme.error,
                                        ),
                                        onPressed: isBusy
                                            ? null
                                            : () => _confirmRemoveService(
                                                service,
                                              ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 88),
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
