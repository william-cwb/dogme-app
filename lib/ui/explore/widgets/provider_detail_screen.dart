import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api/model/provider_models.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../view_models/provider_detail_viewmodel.dart';

/// Tela de detalhes públicos do fornecedor (serviços ativos, locais e avaliação).
class ProviderDetailScreen extends StatefulWidget {
  const ProviderDetailScreen({
    super.key,
    required this.viewModel,
  });

  final ProviderDetailViewModel viewModel;

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.load.execute);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) => Text(
            widget.viewModel.provider?.publicDisplayName ??
                strings.providerDetailTitle,
          ),
        ),
        actions: [
          ListenableBuilder(
            listenable: Listenable.merge([
              widget.viewModel,
              widget.viewModel.toggleFavorite,
            ]),
            builder: (context, _) {
              final provider = widget.viewModel.provider;
              if (provider == null) return const SizedBox.shrink();
              final isBusy = widget.viewModel.toggleFavorite.running;
              return IconButton(
                key: const ValueKey('provider_detail_favorite_button'),
                tooltip: provider.isFavorited
                    ? strings.favoriteRemoveTooltip
                    : strings.favoriteAddTooltip,
                onPressed: isBusy
                    ? null
                    : () async {
                        await widget.viewModel.toggleFavorite.execute();
                        if (!context.mounted) return;
                        if (widget.viewModel.toggleFavorite.result
                            case Error(:final error)) {
                          widget.viewModel.toggleFavorite.clearResult();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error)),
                          );
                        }
                      },
                icon: Icon(
                  provider.isFavorited
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: provider.isFavorited ? colorScheme.error : null,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel,
            widget.viewModel.load,
          ]),
          builder: (context, _) {
            final provider = widget.viewModel.provider;
            final isLoading = widget.viewModel.load.running;
            final errorMessage = switch (widget.viewModel.load.result) {
              Error(:final error) => error,
              _ => null,
            };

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
                        errorMessage ?? strings.registerGenericError,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: widget.viewModel.load.execute,
                        child: Text(strings.retryButton),
                      ),
                    ],
                  ),
                ),
              );
            }

            final displayName = provider.publicDisplayName;
            final initials = displayName.trim().isNotEmpty
                ? displayName
                      .trim()
                      .split(RegExp(r'\s+'))
                      .take(2)
                      .map((p) => p[0].toUpperCase())
                      .join()
                : 'P';

            return RefreshIndicator(
              onRefresh: widget.viewModel.load.execute,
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
                        // Header Card
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 28,
                                      backgroundColor:
                                          colorScheme.primaryContainer,
                                      child: Text(
                                        initials,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              color: colorScheme.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: theme.textTheme.titleLarge,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            provider.type ==
                                                    ProviderType.organization
                                                ? strings
                                                      .providerTypeOrganization
                                                : strings
                                                      .providerTypeIndividual,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: dogmeColors.inkMuted,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    if (provider.isSponsored)
                                      _InfoPill(
                                        icon: Icons.workspace_premium_rounded,
                                        label: strings.exploreSponsoredBadge,
                                        backgroundColor:
                                            colorScheme.tertiaryContainer,
                                        foregroundColor:
                                            colorScheme.onTertiaryContainer,
                                      ),
                                    if (provider.isNew)
                                      _InfoPill(
                                        icon: Icons.new_releases_outlined,
                                        label: strings.exploreNewBadge,
                                        backgroundColor:
                                            colorScheme.secondaryContainer,
                                        foregroundColor:
                                            colorScheme.onSecondaryContainer,
                                      ),
                                    if (provider.averageRating > 0)
                                      _InfoPill(
                                        icon: Icons.star_rounded,
                                        label:
                                            '${provider.averageRating.toStringAsFixed(1)} ${strings.exploreReviewsCount(provider.reviewsCount)}',
                                        backgroundColor:
                                            colorScheme.surfaceContainerHighest,
                                        foregroundColor: colorScheme.onSurface,
                                      ),
                                    if (provider.responseRate > 0)
                                      _InfoPill(
                                        icon: Icons.bolt_rounded,
                                        label: strings.exploreResponseRate(
                                          provider.responseRate.round(),
                                        ),
                                        backgroundColor:
                                            colorScheme.surfaceContainerHighest,
                                        foregroundColor: colorScheme.onSurface,
                                      ),
                                    if (provider.distanceKm != null)
                                      _InfoPill(
                                        icon: Icons.near_me_outlined,
                                        label:
                                            '${provider.distanceKm!.toStringAsFixed(1)} km',
                                        backgroundColor:
                                            colorScheme.primaryContainer,
                                        foregroundColor:
                                            colorScheme.onPrimaryContainer,
                                      ),
                                  ],
                                ),
                                if (provider.description != null &&
                                    provider.description!.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  const Divider(),
                                  const SizedBox(height: 12),
                                  Text(
                                    strings.providerDetailAbout,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    provider.description!,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: dogmeColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Serviços
                        Text(
                          strings.providerDetailServices,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (provider.services.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                strings.providerDetailNoServices,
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
                                for (
                                  var i = 0;
                                  i < provider.services.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  _ServiceRow(service: provider.services[i]),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),

                        // Locais
                        Text(
                          strings.providerDetailLocations,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (provider.locations.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                strings.providerDetailNoLocations,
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
                                for (
                                  var i = 0;
                                  i < provider.locations.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  _LocationRow(
                                    location: provider.locations[i],
                                    isUnlocked: provider.isUnlocked,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (provider.type == ProviderType.organization &&
                            provider.teamMembers.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            strings.providerDetailTeamTitle,
                            key: const ValueKey('provider_detail_team_section'),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (
                                  var i = 0;
                                  i < provider.teamMembers.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  _TeamMemberRow(
                                    member: provider.teamMembers[i],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        if (!provider.isUnlocked) ...[
                          const SizedBox(height: 16),
                          Container(
                            key: const ValueKey('provider_detail_privacy_note'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                Dimens.radiusMd,
                              ),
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
                                    strings.providerDetailPrivacyNote,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: dogmeColors.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (provider.services.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            key: const ValueKey(
                              'provider_detail_request_button',
                            ),
                            onPressed: () => GoRouter.maybeOf(context)?.push(
                              Routes.exploreProviderRequest(provider.id),
                              extra: provider,
                            ),
                            icon: const Icon(Icons.send_rounded),
                            label: Text(
                              strings.providerDetailRequestServiceButton,
                            ),
                          ),
                        ],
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
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service});

  final ProviderServiceModel service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final modalityLabel = switch (service.modality) {
      ServiceModality.atHome => strings.providerModalityAtHome,
      ServiceModality.onSite => strings.providerModalityOnSite,
      ServiceModality.remote => strings.providerModalityRemote,
    };

    final subtitleParts = <String>[
      modalityLabel,
      if (service.durationMinutes != null) '${service.durationMinutes} min',
    ];

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
        child: Icon(
          Icons.pets_rounded,
          size: 18,
          color: colorScheme.primary,
        ),
      ),
      title: Text(
        service.displayName,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        subtitleParts.join(' • '),
        style: theme.textTheme.bodySmall?.copyWith(color: dogmeColors.inkMuted),
      ),
      trailing: service.basePrice != null
          ? Text(
              '\$ ${service.basePrice!.toStringAsFixed(2)}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.location, required this.isUnlocked});

  final ProviderLocationModel location;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    // Pré-desbloqueio: nunca exibir rua, número, CEP ou telefone — apenas bairro e cidade.
    final details = isUnlocked
        ? [
            if (location.formattedAddress.isNotEmpty) location.formattedAddress,
            if (location.phone != null && location.phone!.isNotEmpty)
              location.phone!,
          ].join('\n')
        : location.publicLocationLabel;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(Dimens.radiusMd),
        ),
        child: Icon(
          Icons.location_on_outlined,
          size: 18,
          color: colorScheme.secondary,
        ),
      ),
      title: Text(
        location.name,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: details.isNotEmpty
          ? Text(
              details,
              style: theme.textTheme.bodySmall?.copyWith(
                color: dogmeColors.inkMuted,
              ),
            )
          : null,
    );
  }
}

class _TeamMemberRow extends StatelessWidget {
  const _TeamMemberRow({required this.member});

  final PublicProviderMemberModel member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final roleLabel = switch (member.role) {
      'owner' => strings.providerMemberRoleOwner,
      'manager' => strings.providerMemberRoleManager,
      _ => strings.providerMemberRoleStaff,
    };

    final subtitleParts = <String>[
      roleLabel,
      if (member.professionalLicense != null &&
          member.professionalLicense!.isNotEmpty)
        member.professionalLicense!,
    ];

    final initials = member.displayName.trim().isNotEmpty
        ? member.displayName
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((p) => p[0].toUpperCase())
              .join()
        : 'P';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: colorScheme.tertiaryContainer,
        child: Text(
          initials,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onTertiaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      title: Text(
        member.displayName,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        subtitleParts.join(' • '),
        style: theme.textTheme.bodySmall?.copyWith(color: dogmeColors.inkMuted),
      ),
    );
  }
}
