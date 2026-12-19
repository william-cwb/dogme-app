import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/banner_models.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/ui/banners_carousel.dart';
import '../../../core/ui/notifications_bell_button.dart';
import '../../../core/ui/role_mode_switcher_chip.dart';
import '../view_models/pets_viewmodel.dart';

/// Tela principal da aba Meus Pets com listagem e acesso ao fluxo de cadastro.
class PetsScreen extends StatefulWidget {
  const PetsScreen({
    super.key,
    required this.viewModel,
  });

  final PetsViewModel viewModel;

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadPets.execute);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _openCreatePet() async {
    await context.push(Routes.petCreate);
  }

  Future<void> _openEditPet(PetModel pet) async {
    await context.push(Routes.petEdit(pet.id));
  }

  Future<void> _openInvitePet(PetModel pet) async {
    await context.push(Routes.petInvite(pet.id));
  }

  Future<void> _openPetVaccines(PetModel pet) async {
    await context.push(Routes.petVaccines(pet.id));
  }

  void _handleBannerTap(BannerModel banner) {
    final value = banner.actionValue?.trim() ?? '';
    switch (banner.actionType) {
      case 'provider':
        if (value.isNotEmpty) {
          context.go(Routes.exploreProvider(value));
        }
      case 'external_url':
        if (value.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(value)),
          );
        }
    }
  }

  String _sexLabel(PetSex sex, AppStrings strings) {
    return switch (sex) {
      PetSex.male => strings.petSexMale,
      PetSex.female => strings.petSexFemale,
    };
  }

  String _sizeLabel(PetSize size, AppStrings strings) {
    return switch (size) {
      PetSize.verySmall => strings.petSizeVerySmall,
      PetSize.small => strings.petSizeSmall,
      PetSize.medium => strings.petSizeMedium,
      PetSize.large => strings.petSizeLarge,
      PetSize.veryLarge => strings.petSizeVeryLarge,
    };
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
        widget.viewModel.loadPets,
      ]),
      builder: (context, _) {
        final pets = widget.viewModel.pets;
        final isLoading = widget.viewModel.loadPets.running;
        final loadError = switch (widget.viewModel.loadPets.result) {
          Error(:final error) => error,
          _ => null,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.navPets),
            actions: const [
              RoleModeSwitcherChip(),
              NotificationsBellButton(),
            ],
          ),
          floatingActionButton: pets.isNotEmpty
              ? FloatingActionButton.extended(
                  key: const ValueKey('pets_add_fab'),
                  onPressed: _openCreatePet,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.petsAddButton),
                )
              : null,
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (isLoading && pets.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (loadError != null && pets.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: dimens.edgeInsetsScreenSymmetric,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Dimens.maxFormWidth,
                        ),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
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
                                  loadError,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: widget.viewModel.loadPets.execute,
                                  child: Text(strings.retryButton),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                if (pets.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: dimens.edgeInsetsScreenSymmetric,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Dimens.maxFormWidth,
                        ),
                        child: Card(
                          key: const ValueKey('pets_empty_state'),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      Dimens.radiusLg,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.pets_rounded,
                                    size: 32,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  strings.petsEmptyTitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  strings.petsEmptySubtitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: dogmeColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton.icon(
                                  key: const ValueKey('pets_empty_add_button'),
                                  onPressed: _openCreatePet,
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(strings.petsAddButton),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final banners = widget.viewModel.banners;
                final hasBanners = banners.isNotEmpty;

                return RefreshIndicator(
                  onRefresh: widget.viewModel.loadPets.execute,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      dimens.paddingScreenHorizontal,
                      dimens.paddingScreenVertical,
                      dimens.paddingScreenHorizontal,
                      dimens.paddingScreenVertical + 80,
                    ),
                    itemCount: pets.length + (hasBanners ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (hasBanners && index == 0) {
                        return BannersCarousel(
                          carouselKey: const ValueKey('pets_banners_carousel'),
                          banners: banners,
                          onBannerTap: _handleBannerTap,
                          height: 144,
                        );
                      }
                      final pet = pets[hasBanners ? index - 1 : index];
                      return _PetCard(
                        pet: pet,
                        sexLabel: _sexLabel(pet.sex, strings),
                        sizeLabel: _sizeLabel(pet.petSize, strings),
                        neuteredLabel: strings.petNeuteredLabel,
                        guestBadgeLabel: strings.petGuestBadge,
                        editTooltip: strings.petEditTooltip,
                        inviteTooltip: strings.petInviteTooltip,
                        vaccinesTooltip: strings.petVaccinesTooltip,
                        onEdit: () => _openEditPet(pet),
                        onInvite: () => _openInvitePet(pet),
                        onVaccines: () => _openPetVaccines(pet),
                      );
                    },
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

class _PetCard extends StatelessWidget {
  const _PetCard({
    required this.pet,
    required this.sexLabel,
    required this.sizeLabel,
    required this.neuteredLabel,
    required this.guestBadgeLabel,
    required this.editTooltip,
    required this.inviteTooltip,
    required this.vaccinesTooltip,
    required this.onEdit,
    required this.onInvite,
    required this.onVaccines,
  });

  final PetModel pet;
  final String sexLabel;
  final String sizeLabel;
  final String neuteredLabel;
  final String guestBadgeLabel;
  final String editTooltip;
  final String inviteTooltip;
  final String vaccinesTooltip;
  final VoidCallback onEdit;
  final VoidCallback onInvite;
  final VoidCallback onVaccines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final photoUrl = pet.displayPhotoUrl;

    final tags = <String>[
      sexLabel,
      sizeLabel,
      if (pet.weightKg != null) '${pet.weightKg} kg',
      if (pet.isNeutered) neuteredLabel,
    ];

    return Card(
      key: ValueKey('pet_card_${pet.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: pet.isOwner ? onEdit : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(Dimens.radiusMd),
                ),
                clipBehavior: Clip.antiAlias,
                child: photoUrl != null
                    ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        width: 56,
                        height: 56,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.pets_rounded,
                          size: 26,
                          color: colorScheme.primary,
                        ),
                      )
                    : Icon(
                        Icons.pets_rounded,
                        size: 26,
                        color: colorScheme.primary,
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            pet.name,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (!pet.isOwner) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: dogmeColors.infoSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              guestBadgeLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: dogmeColors.info,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in tags)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: dogmeColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(
                                Dimens.radiusSm,
                              ),
                            ),
                            child: Text(
                              tag,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (pet.allergies != null && pet.allergies!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        pet.allergies!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: ValueKey('pet_vaccines_button_${pet.id}'),
                tooltip: vaccinesTooltip,
                onPressed: onVaccines,
                icon: Icon(
                  Icons.vaccines_outlined,
                  size: 20,
                  color: dogmeColors.inkMuted,
                ),
              ),
              if (pet.isOwner) ...[
                IconButton(
                  key: ValueKey('pet_invite_button_${pet.id}'),
                  tooltip: inviteTooltip,
                  onPressed: onInvite,
                  icon: Icon(
                    Icons.person_add_alt_1_outlined,
                    size: 20,
                    color: dogmeColors.inkMuted,
                  ),
                ),
                IconButton(
                  key: ValueKey('pet_edit_button_${pet.id}'),
                  tooltip: editTooltip,
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: dogmeColors.inkMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
