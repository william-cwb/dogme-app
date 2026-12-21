import 'dart:async';
import 'dart:io';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/pets/pet_repository.dart';
import '../../../data/repositories/providers/provider_repository.dart';
import '../../../data/services/api/model/banner_models.dart';
import '../../../data/services/api/model/pet_models.dart';
import '../../../data/services/api/model/provider_models.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/ui/banners_carousel.dart';
import '../../core/ui/notifications_bell_button.dart';
import '../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/home_viewmodel.dart';

/// Tela principal do tutor: Explorar e buscar fornecedores de serviços pet.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.viewModel});

  final HomeViewModel? viewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  late final HomeViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
      _ownsViewModel = false;
    } else {
      _viewModel = HomeViewModel(
        authRepository: context.read<AuthRepository>(),
        providerRepository: context.read<ProviderRepository?>(),
        petRepository: context.read<PetRepository?>(),
      );
      _ownsViewModel = true;
    }
    Future<void>.microtask(_viewModel.loadInitial.execute);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _viewModel.setSearchText(value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        _viewModel.search.execute();
      }
    });
  }

  void _onSearchSubmitted(String value) {
    _searchDebounce?.cancel();
    _viewModel.setSearchText(value);
    _viewModel.search.execute();
  }

  Future<void> _clearAllFilters() async {
    _searchDebounce?.cancel();
    _searchController.clear();
    await _viewModel.clearFilters();
  }

  void _handleBannerTap(BannerModel banner) async {
    final value = banner.actionValue?.trim() ?? '';
    switch (banner.actionType) {
      case 'provider':
        if (value.isNotEmpty) {
          GoRouter.maybeOf(context)?.push(Routes.exploreProvider(value));
        }
      case 'catalog_service':
        if (value.isNotEmpty) {
          _viewModel.selectService(value);
        }
      case 'external_url':
        if (value.isNotEmpty) {
          var uri = Uri.parse(value);
          await launchUrl(
            uri,
            mode: Platform.isIOS
                ? LaunchMode.platformDefault
                : LaunchMode.externalNonBrowserApplication,
          );
        }
    }
  }

  Future<void> _handleToggleFavorite(ProviderModel provider) async {
    final result = await _viewModel.toggleFavorite(provider);
    if (!mounted) return;
    if (result case Error(:final error)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _openFiltersSheet() async {
    final result = await showModalBottomSheet<_ExploreFiltersResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ExploreFiltersSheet(
        initialModality: _viewModel.selectedModality,
        initialType: _viewModel.selectedType,
        initialPetId: _viewModel.selectedPetId,
        initialMinRating: _viewModel.minRating,
        initialSort: _viewModel.sort,
        initialRadiusKm: _viewModel.radiusKm,
        hasCoordinates: _viewModel.hasCoordinates,
        pets: _viewModel.userPets,
      ),
    );

    if (result == null || !mounted) return;
    await _viewModel.applyFilters(
      modality: result.modality,
      providerType: result.providerType,
      petId: result.petId,
      minRating: result.minRating,
      sort: result.sort,
      radiusKm: result.radiusKm,
      latitude: _viewModel.latitude,
      longitude: _viewModel.longitude,
    );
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
        _viewModel,
        _viewModel.loadInitial,
        _viewModel.search,
        _viewModel.loadMore,
      ]),
      builder: (context, _) {
        final tenant = _viewModel.tenant;
        final providers = _viewModel.providers;
        final catalogServices = _viewModel.catalogServices;
        final isLoading =
            _viewModel.loadInitial.running || _viewModel.search.running;
        final isLoadingMore = _viewModel.loadMore.running;
        final filterCount = _viewModel.activeAdvancedFiltersCount;

        final errorMessage = switch (_viewModel.search.result) {
          Error(:final error) => error,
          Ok() => null,
          _ => switch (_viewModel.loadInitial.result) {
            Error(:final error) => error,
            _ => null,
          },
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(tenant?.name ?? strings.appName),
            actions: const [RoleModeSwitcherChip(), NotificationsBellButton()],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Barra de busca + botão de filtros
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    dimens.paddingScreenHorizontal,
                    12,
                    dimens.paddingScreenHorizontal,
                    8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('explore_search_field'),
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: _onSearchChanged,
                          onSubmitted: _onSearchSubmitted,
                          decoration: InputDecoration(
                            hintText: strings.exploreSearchHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    key: const ValueKey(
                                      'explore_search_clear_button',
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchSubmitted('');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge(
                        isLabelVisible: filterCount > 0,
                        label: Text('$filterCount'),
                        child: IconButton.filledTonal(
                          key: const ValueKey('explore_filters_button'),
                          tooltip: strings.exploreFiltersTitle,
                          onPressed: _openFiltersSheet,
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                    ],
                  ),
                ),

                // Chips horizontais de favoritos e serviços do catálogo
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: dimens.paddingScreenHorizontal,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: const ValueKey('explore_urgent_chip'),
                          avatar: Icon(
                            _viewModel.urgentMode
                                ? Icons.bolt_rounded
                                : Icons.bolt_outlined,
                            size: 16,
                            color: _viewModel.urgentMode
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                          label: Text(strings.exploreUrgentFilter),
                          selected: _viewModel.urgentMode,
                          showCheckmark: false,
                          onSelected: (_) => _viewModel.toggleUrgentMode(),
                        ),
                      ),
                      if (_viewModel.urgentMode)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            key: const ValueKey('explore_available_only_chip'),
                            avatar: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: _viewModel.availableOnly
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            label: Text(strings.exploreAvailableOnlyFilter),
                            selected: _viewModel.availableOnly,
                            showCheckmark: false,
                            onSelected: (_) => _viewModel.toggleAvailableOnly(),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          key: const ValueKey('explore_favorites_chip'),
                          avatar: Icon(
                            _viewModel.favoritesOnly
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: _viewModel.favoritesOnly
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                          label: Text(strings.exploreFavoritesFilter),
                          selected: _viewModel.favoritesOnly,
                          showCheckmark: false,
                          onSelected: (_) => _viewModel.toggleFavoritesOnly(),
                        ),
                      ),
                      if (catalogServices.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: const ValueKey('explore_service_chip_all'),
                            label: Text(strings.exploreAllFilter),
                            selected: _viewModel.selectedServiceId == null,
                            onSelected: (_) => _viewModel.selectService(null),
                          ),
                        ),
                        for (final service in catalogServices)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              key: ValueKey(
                                'explore_service_chip_${service.id}',
                              ),
                              label: Text(service.name),
                              selected:
                                  _viewModel.selectedServiceId == service.id,
                              onSelected: (selected) => _viewModel
                                  .selectService(selected ? service.id : null),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),

                // Lista de fornecedores
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _viewModel.search.execute,
                    child: _buildBody(
                      context: context,
                      theme: theme,
                      colorScheme: colorScheme,
                      dogmeColors: dogmeColors,
                      dimens: dimens,
                      strings: strings,
                      providers: providers,
                      isLoading: isLoading,
                      isLoadingMore: isLoadingMore,
                      errorMessage: errorMessage,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required Dimens dimens,
    required AppStrings strings,
    required List<ProviderModel> providers,
    required bool isLoading,
    required bool isLoadingMore,
    required String? errorMessage,
  }) {
    if (isLoading && providers.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null && providers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: dimens.edgeInsetsScreenSymmetric,
        children: [
          const SizedBox(height: 48),
          Icon(Icons.error_outline_rounded, size: 44, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              key: const ValueKey('explore_retry_button'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: _viewModel.search.execute,
              child: Text(strings.retryButton),
            ),
          ),
        ],
      );
    }

    if (providers.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: dimens.edgeInsetsScreenSymmetric,
        children: [
          const SizedBox(height: 48),
          Icon(
            Icons.storefront_outlined,
            size: 48,
            color: dogmeColors.inkMuted,
          ),
          const SizedBox(height: 12),
          Text(
            strings.exploreEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            strings.exploreEmptySubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
          if (_viewModel.hasAnyFilter) ...[
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton(
                key: const ValueKey('explore_clear_filters_button'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: _clearAllFilters,
                child: Text(strings.exploreClearFilters),
              ),
            ),
          ],
        ],
      );
    }

    final banners = _viewModel.banners;
    final feedBanners = _viewModel.feedBanners;
    final hasBanners = banners.isNotEmpty;
    final hasFeedBanners = feedBanners.isNotEmpty;
    final headerCount = (hasBanners ? 1 : 0) + 1;
    final feedSlotProviderIndex = providers.length >= 2 ? 2 : providers.length;
    final feedSlotListIndex = headerCount + feedSlotProviderIndex;
    final totalItems =
        headerCount +
        providers.length +
        (hasFeedBanners ? 1 : 0) +
        (_viewModel.hasMore ? 1 : 0);

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        dimens.paddingScreenHorizontal,
        8,
        dimens.paddingScreenHorizontal,
        24,
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (hasBanners && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BannersCarousel(
              carouselKey: const ValueKey('explore_banners_carousel'),
              banners: banners,
              onBannerTap: _handleBannerTap,
            ),
          );
        }

        final countHeaderIndex = hasBanners ? 1 : 0;
        if (index == countHeaderIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Text(
                  strings.exploreResultsCount(_viewModel.total),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: dogmeColors.inkMuted,
                  ),
                ),
                if (isLoading) ...[
                  const SizedBox(width: 8),
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],
              ],
            ),
          );
        }

        if (hasFeedBanners && index == feedSlotListIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BannersCarousel(
              carouselKey: const ValueKey('explore_feed_banners_carousel'),
              banners: feedBanners,
              onBannerTap: _handleBannerTap,
              height: 144,
            ),
          );
        }

        final adjustedIndex = hasFeedBanners && index > feedSlotListIndex
            ? index - 1
            : index;
        final providerIndex = adjustedIndex - headerCount;
        if (providerIndex >= providers.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: OutlinedButton(
                key: const ValueKey('explore_load_more_button'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: isLoadingMore ? null : _viewModel.loadMore.execute,
                child: isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(strings.exploreLoadMore),
              ),
            ),
          );
        }

        final provider = providers[providerIndex];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ExploreProviderCard(
            provider: provider,
            isTogglingFavorite: _viewModel.isTogglingFavorite(provider.id),
            onToggleFavorite: () => _handleToggleFavorite(provider),
            onTap: () => GoRouter.maybeOf(context)
                ?.push(Routes.exploreProvider(provider.id), extra: provider),
          ),
        );
      },
    );
  }
}

class _ExploreProviderCard extends StatelessWidget {
  const _ExploreProviderCard({
    required this.provider,
    required this.onTap,
    required this.onToggleFavorite,
    this.isTogglingFavorite = false,
  });

  final ProviderModel provider;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final bool isTogglingFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final displayName = provider.publicDisplayName;
    final initials = displayName.trim().isNotEmpty
        ? displayName
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((p) => p[0].toUpperCase())
              .join()
        : 'P';

    final primaryLocation = provider.locations.isNotEmpty
        ? provider.locations.first
        : null;
    final publicArea = primaryLocation?.publicLocationLabel ?? '';

    final lowestPrice = provider.lowestBasePrice;

    return Card(
      key: ValueKey('explore_provider_card_${provider.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Text(
                      initials,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (provider.distanceKm != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                '${provider.distanceKm!.toStringAsFixed(1)} km',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            IconButton(
                              key: ValueKey(
                                'explore_favorite_btn_${provider.id}',
                              ),
                              tooltip: provider.isFavorited
                                  ? strings.favoriteRemoveTooltip
                                  : strings.favoriteAddTooltip,
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              onPressed: isTogglingFavorite
                                  ? null
                                  : onToggleFavorite,
                              icon: Icon(
                                provider.isFavorited
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                                color: provider.isFavorited
                                    ? colorScheme.error
                                    : dogmeColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (provider.averageRating > 0) ...[
                              Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: colorScheme.tertiary,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${provider.averageRating.toStringAsFixed(1)} ${strings.exploreReviewsCount(provider.reviewsCount)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Text(
                                provider.type == ProviderType.organization
                                    ? strings.providerTypeOrganization
                                    : strings.providerTypeIndividual,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (provider.isSponsored ||
                  provider.isNew ||
                  provider.isAvailableNow) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (provider.isAvailableNow)
                      _SmallBadge(
                        label: strings.exploreAvailableNowBadge,
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                      ),
                    if (provider.isSponsored)
                      _SmallBadge(
                        label: strings.exploreSponsoredBadge,
                        backgroundColor: colorScheme.tertiaryContainer,
                        foregroundColor: colorScheme.onTertiaryContainer,
                      ),
                    if (provider.isNew)
                      _SmallBadge(
                        label: strings.exploreNewBadge,
                        backgroundColor: colorScheme.secondaryContainer,
                        foregroundColor: colorScheme.onSecondaryContainer,
                      ),
                  ],
                ),
              ],
              if (provider.services.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final service in provider.services.take(3))
                      _SmallBadge(
                        label: service.displayName,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        foregroundColor: colorScheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ],
              if (publicArea.isNotEmpty || lowestPrice != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (publicArea.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: dogmeColors.inkMuted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                publicArea,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const Spacer(),
                    if (lowestPrice != null)
                      Text(
                        strings.exploreFromPrice(
                          '\$ ${lowestPrice.toStringAsFixed(2)}',
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(Dimens.radiusSm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ExploreFiltersResult {
  const _ExploreFiltersResult({
    this.modality,
    this.providerType,
    this.petId,
    this.minRating,
    this.sort,
    this.radiusKm,
  });

  final ServiceModality? modality;
  final ProviderType? providerType;
  final String? petId;
  final double? minRating;
  final String? sort;
  final double? radiusKm;
}

class _ExploreFiltersSheet extends StatefulWidget {
  const _ExploreFiltersSheet({
    this.initialModality,
    this.initialType,
    this.initialPetId,
    this.initialMinRating,
    this.initialSort,
    this.initialRadiusKm,
    required this.hasCoordinates,
    this.pets = const [],
  });

  final ServiceModality? initialModality;
  final ProviderType? initialType;
  final String? initialPetId;
  final double? initialMinRating;
  final String? initialSort;
  final double? initialRadiusKm;
  final bool hasCoordinates;
  final List<PetModel> pets;

  @override
  State<_ExploreFiltersSheet> createState() => _ExploreFiltersSheetState();
}

class _ExploreFiltersSheetState extends State<_ExploreFiltersSheet> {
  static const _radiusOptions = [5.0, 10.0, 25.0, 50.0];
  static const _ratingOptions = [3.5, 4.0, 4.5];

  ServiceModality? _modality;
  ProviderType? _type;
  String? _petId;
  double? _minRating;
  String? _sort;
  double? _radiusKm;

  @override
  void initState() {
    super.initState();
    _modality = widget.initialModality;
    _type = widget.initialType;
    _petId = widget.initialPetId;
    _minRating = widget.initialMinRating;
    _sort = widget.initialSort;
    _radiusKm = widget.initialRadiusKm;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);
    final isRemote = _modality == ServiceModality.remote;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.exploreFiltersTitle,
                      style: theme.textTheme.titleLarge,
                    ),
            const SizedBox(height: 16),

            // Modalidade
            Text(
              strings.exploreModalityLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(strings.exploreAllFilter),
                  selected: _modality == null,
                  onSelected: (_) => setState(() => _modality = null),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_modality_at_home'),
                  label: Text(strings.providerModalityAtHome),
                  selected: _modality == ServiceModality.atHome,
                  onSelected: (_) =>
                      setState(() => _modality = ServiceModality.atHome),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_modality_on_site'),
                  label: Text(strings.providerModalityOnSite),
                  selected: _modality == ServiceModality.onSite,
                  onSelected: (_) =>
                      setState(() => _modality = ServiceModality.onSite),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_modality_remote'),
                  label: Text(strings.providerModalityRemote),
                  selected: _modality == ServiceModality.remote,
                  onSelected: (_) => setState(() {
                    _modality = ServiceModality.remote;
                    _radiusKm = null;
                    if (_sort == 'distance') _sort = null;
                  }),
                ),
              ],
            ),
            if (isRemote) ...[
              const SizedBox(height: 6),
              Text(
                strings.exploreRemoteNoLocationHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: dogmeColors.inkMuted,
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Filtro opcional por Pet
            if (widget.pets.isNotEmpty) ...[
              Text(
                strings.explorePetFilterLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    key: const ValueKey('explore_filter_pet_none'),
                    label: Text(strings.explorePetFilterNone),
                    selected: _petId == null,
                    onSelected: (_) => setState(() => _petId = null),
                  ),
                  for (final pet in widget.pets)
                    ChoiceChip(
                      key: ValueKey('explore_filter_pet_${pet.id}'),
                      label: Text(pet.name),
                      selected: _petId == pet.id,
                      onSelected: (_) => setState(() => _petId = pet.id),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Classificação mínima
            Text(
              strings.exploreMinRatingLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('explore_filter_rating_all'),
                  label: Text(strings.exploreAllFilter),
                  selected: _minRating == null,
                  onSelected: (_) => setState(() => _minRating = null),
                ),
                for (final rating in _ratingOptions)
                  ChoiceChip(
                    key: ValueKey('explore_filter_rating_$rating'),
                    label: Text('${rating.toStringAsFixed(1)}+ ★'),
                    selected: _minRating == rating,
                    onSelected: (_) => setState(() => _minRating = rating),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Tipo de fornecedor
            Text(
              strings.exploreProviderTypeLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(strings.exploreAllFilter),
                  selected: _type == null,
                  onSelected: (_) => setState(() => _type = null),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_type_individual'),
                  label: Text(strings.providerTypeIndividual),
                  selected: _type == ProviderType.individual,
                  onSelected: (_) =>
                      setState(() => _type = ProviderType.individual),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_type_organization'),
                  label: Text(strings.providerTypeOrganization),
                  selected: _type == ProviderType.organization,
                  onSelected: (_) =>
                      setState(() => _type = ProviderType.organization),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ordenação
            Text(strings.exploreSortLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(strings.exploreSortRelevance),
                  selected: _sort == null,
                  onSelected: (_) => setState(() => _sort = null),
                ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_sort_rating'),
                  label: Text(strings.exploreSortRating),
                  selected: _sort == '-average_rating',
                  onSelected: (_) => setState(() => _sort = '-average_rating'),
                ),
                if (widget.hasCoordinates && !isRemote)
                  ChoiceChip(
                    key: const ValueKey('explore_filter_sort_distance'),
                    label: Text(strings.exploreSortDistance),
                    selected: _sort == 'distance',
                    onSelected: (_) => setState(() => _sort = 'distance'),
                  ),
                ChoiceChip(
                  key: const ValueKey('explore_filter_sort_name'),
                  label: Text(strings.exploreSortName),
                  selected: _sort == 'business_name',
                  onSelected: (_) => setState(() => _sort = 'business_name'),
                ),
              ],
            ),

            if (widget.hasCoordinates && !isRemote) ...[
              const SizedBox(height: 16),
              Text(
                strings.exploreRadiusLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(strings.exploreAllFilter),
                    selected: _radiusKm == null,
                    onSelected: (_) => setState(() => _radiusKm = null),
                  ),
                  for (final km in _radiusOptions)
                    ChoiceChip(
                      label: Text('${km.toInt()} km'),
                      selected: _radiusKm == km,
                      onSelected: (_) => setState(() => _radiusKm = km),
                    ),
                ],
              ),
            ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(const _ExploreFiltersResult());
                    },
                    child: Text(strings.exploreClearFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('explore_filters_apply_button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 46),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(
                        _ExploreFiltersResult(
                          modality: _modality,
                          providerType: _type,
                          petId: _petId,
                          minRating: _minRating,
                          sort: _sort,
                          radiusKm: isRemote ? null : _radiusKm,
                        ),
                      );
                    },
                    child: Text(strings.exploreApplyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
