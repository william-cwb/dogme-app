import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/service_requests/service_request_repository.dart';
import '../../../data/services/api/model/service_request_models.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/service_requests_viewmodel.dart';

/// Tela de listagem de solicitações de serviço do dono de pet (aba `/bookings`).
class ServiceRequestsScreen extends StatefulWidget {
  const ServiceRequestsScreen({super.key, this.viewModel});

  final ServiceRequestsViewModel? viewModel;

  @override
  State<ServiceRequestsScreen> createState() => _ServiceRequestsScreenState();
}

class _ServiceRequestsScreenState extends State<ServiceRequestsScreen> {
  ServiceRequestsViewModel? _viewModel;
  bool _ownsViewModel = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel;
      _ownsViewModel = false;
    } else {
      final repo = context.read<ServiceRequestRepository?>();
      if (repo != null) {
        _viewModel = ServiceRequestsViewModel(repository: repo);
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

  Future<void> _confirmCancel(ServiceRequestModel request) async {
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.serviceRequestCancelConfirmTitle),
        content: Text(strings.serviceRequestCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancelButton),
          ),
          FilledButton(
            key: const ValueKey('service_request_confirm_cancel_button'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.serviceRequestCancelButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _viewModel == null) return;
    await _viewModel!.cancelRequest.execute(request.id);
    if (!mounted) return;
    final res = _viewModel!.cancelRequest.result;
    _viewModel!.cancelRequest.clearResult();
    if (res case Error(:final error)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    } else if (res is Ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.serviceRequestCancelledMessage)),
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
    final vm = _viewModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.serviceRequestsTitle),
        actions: const [RoleModeSwitcherChip(), NotificationsBellButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('service_requests_new_fab'),
        onPressed: () => GoRouter.maybeOf(context)?.push(Routes.bookingCreate),
        icon: const Icon(Icons.add_rounded),
        label: Text(strings.serviceRequestsNewButton),
      ),
      body: SafeArea(
        child: vm == null
            ? _EmptyRequestsState(strings: strings, dogmeColors: dogmeColors)
            : ListenableBuilder(
                listenable: Listenable.merge([vm, vm.load, vm.cancelRequest]),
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
                                key: const ValueKey('requests_filter_all'),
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
                                  'requests_filter_scheduled',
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
                                key: const ValueKey('requests_filter_urgent'),
                                label: Text(strings.serviceRequestModeUrgent),
                                selected: vm.selectedUrgent == true,
                                onSelected: (_) =>
                                    vm.selectFilter(isUrgent: true),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                key: const ValueKey('requests_filter_direct'),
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
                                'requests_filter_publication',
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
                            theme: theme,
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
    required ThemeData theme,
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
          _EmptyRequestsState(strings: strings, dogmeColors: dogmeColors),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        dimens.paddingScreenHorizontal,
        8,
        dimens.paddingScreenHorizontal,
        88,
      ),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return _ServiceRequestCard(
          request: item,
          onCancel: item.canBeCancelled ? () => _confirmCancel(item) : null,
        );
      },
    );
  }
}

class _EmptyRequestsState extends StatelessWidget {
  const _EmptyRequestsState({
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
            Icons.assignment_outlined,
            size: 52,
            color: dogmeColors.inkMuted,
          ),
          const SizedBox(height: 12),
          Text(
            strings.serviceRequestsEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            strings.serviceRequestsEmptySubtitle,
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

class _ServiceRequestCard extends StatelessWidget {
  const _ServiceRequestCard({
    required this.request,
    this.onCancel,
  });

  final ServiceRequestModel request;
  final VoidCallback? onCancel;

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year;
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y · $h:$min';
  }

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

    final isUrgent = request.isUrgent;

    return Card(
      key: ValueKey('service_request_card_${request.id}'),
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
                  backgroundColor: isUrgent
                      ? colorScheme.errorContainer
                      : colorScheme.secondaryContainer,
                  label: Text(
                    isUrgent
                        ? strings.serviceRequestModeUrgent
                        : strings.serviceRequestScheduledBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isUrgent
                          ? colorScheme.onErrorContainer
                          : colorScheme.onSecondaryContainer,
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
                  label: Text(modalityLabel, style: theme.textTheme.labelSmall),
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
            if (request.providerDisplayName != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.storefront_outlined,
                    size: 16,
                    color: dogmeColors.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      request.providerDisplayName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (request.scheduledAt != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 16,
                    color: dogmeColors.inkMuted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDateTime(request.scheduledAt!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ],
            if (request.userAddress != null) ...[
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
                      '${request.userAddress!.name} · ${request.userAddress!.formattedLine}',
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
            if (onCancel != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: ValueKey('service_request_cancel_btn_${request.id}'),
                  onPressed: onCancel,
                  child: Text(strings.serviceRequestCancelButton),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
