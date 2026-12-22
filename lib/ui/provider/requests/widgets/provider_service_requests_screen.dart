import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/service_requests/service_request_repository.dart';
import '../../../../data/services/api/model/service_request_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/ui/notifications_bell_button.dart';
import '../../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/provider_service_requests_viewmodel.dart';

/// Tela de visualização de pedidos de serviço recebidos pelo fornecedor (`/provider/requests`).
class ProviderServiceRequestsScreen extends StatefulWidget {
  const ProviderServiceRequestsScreen({super.key, this.viewModel});

  final ProviderServiceRequestsViewModel? viewModel;

  @override
  State<ProviderServiceRequestsScreen> createState() =>
      _ProviderServiceRequestsScreenState();
}

class _ProviderServiceRequestsScreenState
    extends State<ProviderServiceRequestsScreen> {
  ProviderServiceRequestsViewModel? _viewModel;
  bool _ownsViewModel = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel;
      _ownsViewModel = false;
    } else {
      final authRepo = context.read<AuthRepository?>();
      final reqRepo = context.read<ServiceRequestRepository?>();
      if (authRepo != null && reqRepo != null) {
        _viewModel = ProviderServiceRequestsViewModel(
          authRepository: authRepo,
          repository: reqRepo,
        );
        _ownsViewModel = true;
      }
    }
    if (_viewModel != null) {
      Future<void>.microtask(_viewModel!.load.execute);
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel?.dispose();
    }
    super.dispose();
  }

  void _openDetailSheet(ServiceRequestModel request) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ProviderRequestDetailSheet(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final vm = _viewModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.providerRequestsTitle),
        actions: const [RoleModeSwitcherChip(), NotificationsBellButton()],
      ),
      body: SafeArea(
        child: vm == null
            ? _EmptyProviderRequestsState(
                strings: strings,
                dogmeColors: dogmeColors,
              )
            : ListenableBuilder(
                listenable: Listenable.merge([vm, vm.load]),
                builder: (context, _) {
                  final isLoading = vm.load.running;
                  final items = vm.requests;
                  final errorMessage = switch (vm.load.result) {
                    Error(:final error) => error,
                    _ => null,
                  };

                  return Column(
                    children: [
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                            horizontal: dimens.paddingScreenHorizontal,
                            vertical: 6,
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: const ValueKey(
                                  'provider_requests_filter_all',
                                ),
                                label: Text(strings.exploreAllFilter),
                                selected:
                                    vm.selectedMode == null &&
                                    vm.selectedUrgent == null,
                                onSelected: (_) => vm.selectFilter(),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: const ValueKey(
                                  'provider_requests_filter_urgent',
                                ),
                                label: Text(strings.serviceRequestModeUrgent),
                                selected: vm.selectedUrgent == true,
                                onSelected: (_) =>
                                    vm.selectFilter(isUrgent: true),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: const ValueKey(
                                  'provider_requests_filter_scheduled',
                                ),
                                label: Text(
                                  strings.serviceRequestScheduledBadge,
                                ),
                                selected: vm.selectedUrgent == false,
                                onSelected: (_) =>
                                    vm.selectFilter(isUrgent: false),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: const ValueKey(
                                  'provider_requests_filter_direct',
                                ),
                                label: Text(strings.serviceRequestModeDirect),
                                selected:
                                    vm.selectedMode ==
                                    ServiceRequestHiringMode.direct,
                                onSelected: (_) => vm.selectFilter(
                                  mode: ServiceRequestHiringMode.direct,
                                ),
                              ),
                            ),
                            ChoiceChip(
                              key: const ValueKey(
                                'provider_requests_filter_publication',
                              ),
                              label: Text(
                                strings.serviceRequestModePublication,
                              ),
                              selected:
                                  vm.selectedMode ==
                                  ServiceRequestHiringMode.publication,
                              onSelected: (_) => vm.selectFilter(
                                mode: ServiceRequestHiringMode.publication,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: vm.load.execute,
                          child: _buildListBody(
                            context: context,
                            colorScheme: colorScheme,
                            dogmeColors: dogmeColors,
                            dimens: dimens,
                            strings: strings,
                            items: items,
                            isLoading: isLoading,
                            errorMessage: errorMessage,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildListBody({
    required BuildContext context,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required Dimens dimens,
    required AppStrings strings,
    required List<ServiceRequestModel> items,
    required bool isLoading,
    required String? errorMessage,
  }) {
    if (isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: dimens.edgeInsetsScreenSymmetric,
        children: [
          const SizedBox(height: 48),
          Icon(Icons.error_outline_rounded, size: 44, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(errorMessage, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              onPressed: _viewModel?.load.execute,
              child: Text(strings.retryButton),
            ),
          ),
        ],
      );
    }

    if (items.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 48),
          _EmptyProviderRequestsState(
            strings: strings,
            dogmeColors: dogmeColors,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        dimens.paddingScreenHorizontal,
        8,
        dimens.paddingScreenHorizontal,
        24,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ProviderServiceRequestCard(
          request: item,
          onTap: () => _openDetailSheet(item),
        );
      },
    );
  }
}

class _EmptyProviderRequestsState extends StatelessWidget {
  const _EmptyProviderRequestsState({
    required this.strings,
    required this.dogmeColors,
  });

  final AppStrings strings;
  final DogmeColors dogmeColors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 52,
            color: dogmeColors.inkMuted,
          ),
          const SizedBox(height: 12),
          Text(
            strings.providerRequestsEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            strings.providerRequestsEmptySubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderServiceRequestCard extends StatelessWidget {
  const _ProviderServiceRequestCard({
    required this.request,
    required this.onTap,
  });

  final ServiceRequestModel request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final modeLabel = switch (request.hiringMode) {
      ServiceRequestHiringMode.direct => strings.serviceRequestModeDirect,
      ServiceRequestHiringMode.publication =>
        strings.serviceRequestModePublication,
    };

    final modalityLabel = switch (request.modality) {
      ServiceRequestModality.atHome => strings.providerModalityAtHome,
      ServiceRequestModality.onSite => strings.providerModalityOnSite,
      ServiceRequestModality.remote => strings.providerModalityRemote,
      ServiceRequestModality.either => strings.serviceRequestModalityEither,
    };

    final locationLabel = request.userAddress?.publicLocationLabel ?? '';

    return Card(
      key: ValueKey('provider_service_request_card_${request.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      request.catalogServiceName ?? request.catalogServiceId,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: request.status == 'cancelled'
                          ? colorScheme.errorContainer
                          : colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(Dimens.radiusSm),
                    ),
                    child: Text(
                      strings.serviceRequestStatusLabel(request.status),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: request.status == 'cancelled'
                            ? colorScheme.onErrorContainer
                            : colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: request.isUrgent
                        ? colorScheme.errorContainer
                        : colorScheme.secondaryContainer,
                    label: Text(
                      request.isUrgent
                          ? strings.serviceRequestModeUrgent
                          : strings.serviceRequestScheduledBadge,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: request.isUrgent
                            ? colorScheme.onErrorContainer
                            : colorScheme.onSecondaryContainer,
                        fontWeight: request.isUrgent
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    label: Text(modeLabel, style: theme.textTheme.labelSmall),
                  ),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(
                      modalityLabel,
                      style: theme.textTheme.labelSmall,
                    ),
                  ),
                  if (request.petName != null)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      avatar: const Icon(Icons.pets_rounded, size: 14),
                      label: Text(
                        request.petName!,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                ],
              ),
              if (request.ownerDisplayName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: dogmeColors.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${strings.providerRequestsOwnerLabel}: ${request.ownerDisplayName!}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    request.isUrgent
                        ? Icons.bolt_rounded
                        : Icons.schedule_rounded,
                    size: 16,
                    color: request.isUrgent
                        ? colorScheme.error
                        : dogmeColors.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    request.isUrgent
                        ? strings.providerRequestsUrgentNowLabel
                        : request.scheduledAt != null
                        ? _formatDateTime(request.scheduledAt!)
                        : '-',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: request.isUrgent
                          ? colorScheme.error
                          : dogmeColors.inkMuted,
                      fontWeight: request.isUrgent
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
              if (locationLabel.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: dogmeColors.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        locationLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                request.description,
                style: theme.textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProviderRequestDetailSheet extends StatelessWidget {
  const _ProviderRequestDetailSheet({required this.request});

  final ServiceRequestModel request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final modalityLabel = switch (request.modality) {
      ServiceRequestModality.atHome => strings.providerModalityAtHome,
      ServiceRequestModality.onSite => strings.providerModalityOnSite,
      ServiceRequestModality.remote => strings.providerModalityRemote,
      ServiceRequestModality.either => strings.serviceRequestModalityEither,
    };

    final locationLabel = request.userAddress?.publicLocationLabel ?? '';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              strings.providerRequestsDetailTitle,
              style: theme.textTheme.labelMedium?.copyWith(
                color: dogmeColors.inkMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              request.catalogServiceName ?? request.catalogServiceId,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (request.ownerDisplayName != null)
              _DetailInfoRow(
                icon: Icons.person_outline_rounded,
                label: strings.providerRequestsOwnerLabel,
                value: request.ownerDisplayName!,
              ),
            if (request.petName != null)
              _DetailInfoRow(
                icon: Icons.pets_rounded,
                label: strings.navPets,
                value: request.petName!,
              ),
            _DetailInfoRow(
              icon: Icons.work_outline_rounded,
              label: modalityLabel,
              value: request.hiringMode == ServiceRequestHiringMode.direct
                  ? strings.serviceRequestModeDirect
                  : strings.serviceRequestModePublication,
            ),
            _DetailInfoRow(
              icon: request.isUrgent
                  ? Icons.bolt_rounded
                  : Icons.schedule_rounded,
              label: request.isUrgent
                  ? strings.serviceRequestModeUrgent
                  : strings.serviceRequestScheduledBadge,
              value: request.isUrgent
                  ? strings.providerRequestsUrgentNowLabel
                  : request.scheduledAt != null
                  ? _formatDateTime(request.scheduledAt!)
                  : '-',
            ),
            if (locationLabel.isNotEmpty)
              _DetailInfoRow(
                icon: Icons.location_on_outlined,
                label: strings.providerRequestsRegionLabel,
                value: locationLabel,
              ),
            const SizedBox(height: 12),
            Text(
              request.description,
              style: theme.textTheme.bodyMedium,
            ),
            if (!request.isUnlocked) ...[
              const SizedBox(height: 16),
              Container(
                key: const ValueKey('provider_request_privacy_notice'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.6,
                  ),
                  borderRadius: BorderRadius.circular(Dimens.radiusMd),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: dogmeColors.inkMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        strings.providerRequestsPrivacyNotice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.closeButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: dogmeColors.inkMuted),
          const SizedBox(width: 8),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: TextStyle(color: dogmeColors.inkMuted),
                  ),
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDateTime(DateTime dt) {
  final local = dt.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final y = local.year;
  final h = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return '$d/$m/$y · $h:$min';
}
