import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        showCupertinoModalPopup;
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/pet_models.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/pet_create_viewmodel.dart';

typedef PetPhotoPickerCallback =
    Future<PetPhotoFile?> Function(ImageSource source);

/// Fluxo guiado em 2 etapas para cadastro e edição de um pet, com upload de foto.
class PetCreateScreen extends StatefulWidget {
  const PetCreateScreen({
    super.key,
    required this.viewModel,
    this.photoPicker,
  });

  final PetCreateViewModel viewModel;

  /// Injetável em testes para simular seleção de foto sem plugins nativos.
  final PetPhotoPickerCallback? photoPicker;

  @override
  State<PetCreateScreen> createState() => _PetCreateScreenState();
}

class _PetCreateScreenState extends State<PetCreateScreen> {
  static const _maxPhotoBytes = 5 * 1024 * 1024; // 5 MB (UploadPetPhotoRequest)

  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicalConditionsController = TextEditingController();
  final _notesController = TextEditingController();
  final _scrollController = ScrollController();

  final _imagePicker = ImagePicker();

  int _currentStep = 0;
  bool _showStep1ValidationErrors = false;
  bool _hydratedInitialFields = false;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_initializeForm);
  }

  Future<void> _initializeForm() async {
    await widget.viewModel.initialize.execute();
    if (!mounted) return;
    _hydrateFromInitialPet();
  }

  void _hydrateFromInitialPet() {
    if (_hydratedInitialFields) return;
    final pet = widget.viewModel.initialPet;
    if (pet == null) return;

    _hydratedInitialFields = true;
    _nameController.text = pet.name;
    _weightController.text = pet.weightKg ?? '';
    _allergiesController.text = pet.allergies ?? '';
    _medicalConditionsController.text = pet.medicalConditions ?? '';
    _notesController.text = pet.notes ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _medicalConditionsController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _openPhotoSourceSheet() async {
    final strings = AppStrings.of(context);
    final hasLocalSelection = widget.viewModel.selectedPhoto != null;

    final action = await showModalBottomSheet<_PhotoSheetAction>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  key: const ValueKey('pet_photo_gallery_option'),
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(strings.petPhotoFromGallery),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_PhotoSheetAction.gallery),
                ),
                ListTile(
                  key: const ValueKey('pet_photo_camera_option'),
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(strings.petPhotoFromCamera),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_PhotoSheetAction.camera),
                ),
                if (hasLocalSelection)
                  ListTile(
                    key: const ValueKey('pet_photo_clear_option'),
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(sheetContext).colorScheme.error,
                    ),
                    title: Text(
                      strings.petPhotoClearSelection,
                      style: TextStyle(
                        color: Theme.of(sheetContext).colorScheme.error,
                      ),
                    ),
                    onTap: () => Navigator.of(
                      sheetContext,
                    ).pop(_PhotoSheetAction.clear),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == _PhotoSheetAction.clear) {
      setState(() {
        _photoError = null;
      });
      widget.viewModel.setSelectedPhoto(null);
      return;
    }

    final source = action == _PhotoSheetAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    await _pickPhoto(source);
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final strings = AppStrings.of(context);
    try {
      final PetPhotoFile? photo;
      if (widget.photoPicker != null) {
        photo = await widget.photoPicker!(source);
      } else {
        final picked = await _imagePicker.pickImage(
          source: source,
          maxWidth: 2048,
          maxHeight: 2048,
          imageQuality: 90,
        );
        if (picked == null) return;
        final bytes = await picked.readAsBytes();
        photo = PetPhotoFile(
          bytes: bytes,
          filename: picked.name.isEmpty ? 'pet_photo.jpg' : picked.name,
          mimeType: _inferMimeType(picked.name),
        );
      }

      if (!mounted || photo == null) return;

      if (photo.bytes.length > _maxPhotoBytes) {
        setState(() {
          _photoError = strings.petPhotoTooLarge;
        });
        return;
      }

      setState(() {
        _photoError = null;
      });
      widget.viewModel.setSelectedPhoto(photo);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _photoError = strings.petPhotoPickError;
      });
    }
  }

  String _inferMimeType(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  void _handleContinue() {
    final formValid = _step1FormKey.currentState?.validate() ?? false;
    final hasSpecies = widget.viewModel.selectedSpecies != null;
    final hasBreed = widget.viewModel.selectedBreed != null;
    final hasSex = widget.viewModel.selectedSex != null;
    final hasSize = widget.viewModel.selectedSize != null;

    if (!formValid || !hasSpecies || !hasBreed || !hasSex || !hasSize) {
      setState(() {
        _showStep1ValidationErrors = true;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _showStep1ValidationErrors = false;
      _currentStep = 1;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _exitScreen([bool? result]) {
    final goRouter = GoRouter.maybeOf(context);
    if (goRouter != null) {
      if (goRouter.canPop()) {
        goRouter.pop(result);
      } else {
        goRouter.go(Routes.pets);
      }
      return;
    }

    Navigator.of(context).maybePop(result);
  }

  void _handleBack() {
    if (_currentStep > 0) {
      FocusScope.of(context).unfocus();
      setState(() {
        _currentStep = 0;
      });
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      return;
    }

    _exitScreen();
  }

  Future<void> _handlePickBirthDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDate = DateTime(now.year - 35, 1, 1);
    final rawInitial =
        widget.viewModel.birthDate ?? DateTime(now.year - 1, now.month, now.day);
    final initialDate = rawInitial.isAfter(today)
        ? today
        : rawInitial.isBefore(firstDate)
        ? firstDate
        : rawInitial;

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final picked = isIOS
        ? await _showCupertinoBirthDatePicker(
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: today,
          )
        : await showDatePicker(
            context: context,
            initialDate: initialDate,
            firstDate: firstDate,
            lastDate: today,
          );

    if (picked != null && mounted) {
      widget.viewModel.setBirthDate(picked);
    }
  }

  Future<DateTime?> _showCupertinoBirthDatePicker({
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);
    var tempDate = initialDate;

    return showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (sheetContext) {
        return Container(
          key: const ValueKey('pet_ios_date_picker_sheet'),
          color: dogmeColors.surfaceCard,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: dogmeColors.lineSubtle),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        key: const ValueKey('pet_ios_date_picker_cancel'),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text(
                          strings.cancelButton,
                          style: TextStyle(color: dogmeColors.inkMuted),
                        ),
                      ),
                      CupertinoButton(
                        key: const ValueKey('pet_ios_date_picker_done'),
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(tempDate),
                        child: Text(
                          strings.doneButton,
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 216,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: initialDate,
                    minimumDate: firstDate,
                    maximumDate: lastDate,
                    onDateTimeChanged: (date) {
                      tempDate = date;
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openBreedPicker() async {
    if (widget.viewModel.selectedSpecies == null) return;
    if (widget.viewModel.loadBreeds.running) return;

    final selected = await showModalBottomSheet<BreedModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _BreedPickerSheet(
        breeds: widget.viewModel.breeds,
        selectedBreedId: widget.viewModel.selectedBreed?.id,
      ),
    );

    if (selected != null && mounted) {
      widget.viewModel.selectBreed(selected);
    }
  }

  Future<void> _handleSubmit() async {
    final formValid = _step2FormKey.currentState?.validate() ?? true;
    if (!formValid) return;

    final breed = widget.viewModel.selectedBreed;
    final sex = widget.viewModel.selectedSex;
    final size = widget.viewModel.selectedSize;
    if (breed == null || sex == null || size == null) {
      setState(() {
        _currentStep = 0;
        _showStep1ValidationErrors = true;
      });
      return;
    }

    FocusScope.of(context).unfocus();

    final normalizedWeight = _weightController.text.trim().replaceAll(',', '.');
    final payload = PetFormPayload(
      name: _nameController.text.trim(),
      breedId: breed.id,
      petSize: size,
      sex: sex,
      birthDate: widget.viewModel.birthDate,
      isNeutered: widget.viewModel.isNeutered,
      weightKg: normalizedWeight.isEmpty ? null : normalizedWeight,
      allergies: _allergiesController.text.trim(),
      medicalConditions: _medicalConditionsController.text.trim(),
      notes: _notesController.text.trim(),
    );

    await widget.viewModel.savePet.execute(payload);
    if (!mounted) return;

    final result = widget.viewModel.savePet.result;
    if (result is Ok<PetSaveOutcome>) {
      final outcome = result.value;
      final strings = AppStrings.of(context);
      widget.viewModel.savePet.clearResult();

      final message = outcome.hasPhotoUploadWarning
          ? strings.petPhotoUploadPartialWarning
          : widget.viewModel.isEditing
          ? strings.petUpdatedSuccess
          : strings.petCreatedSuccess;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      _exitScreen(true);
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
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
    final isEditing = widget.viewModel.isEditing;

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStep > 0) {
          setState(() {
            _currentStep = 0;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? strings.petEditTitle : strings.petCreateTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _handleBack,
          ),
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.viewModel,
              widget.viewModel.initialize,
              widget.viewModel.loadSpecies,
              widget.viewModel.loadBreeds,
              widget.viewModel.savePet,
            ]),
            builder: (context, _) {
              final isInitializing = widget.viewModel.initialize.running;
              final initError = switch (widget.viewModel.initialize.result) {
                Error(:final error) => error,
                _ => null,
              };

              if (isInitializing &&
                  widget.viewModel.species.isEmpty &&
                  (!isEditing || widget.viewModel.initialPet == null)) {
                return const Center(child: CircularProgressIndicator());
              }

              if (initError != null &&
                  isEditing &&
                  widget.viewModel.initialPet == null) {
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
                                initError,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: _initializeForm,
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

              final isSubmitting = widget.viewModel.savePet.running;
              final submitError = switch (widget.viewModel.savePet.result) {
                Error(:final error) => error,
                _ => null,
              };

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      dimens.paddingScreenHorizontal,
                      12,
                      dimens.paddingScreenHorizontal,
                      8,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Dimens.maxFormWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  strings.petCreateStepIndicator(
                                    _currentStep + 1,
                                    2,
                                  ),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _currentStep == 0
                                      ? strings.petCreateStepBasicTitle
                                      : strings.petCreateStepHealthTitle,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: dogmeColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: (_currentStep + 1) / 2,
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: dimens.edgeInsetsScreenSymmetric,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: Dimens.maxFormWidth,
                          ),
                          child: _currentStep == 0
                              ? _buildStep1(
                                  context,
                                  theme: theme,
                                  colorScheme: colorScheme,
                                  dogmeColors: dogmeColors,
                                  strings: strings,
                                  isBusy: isSubmitting,
                                )
                              : _buildStep2(
                                  context,
                                  theme: theme,
                                  colorScheme: colorScheme,
                                  dogmeColors: dogmeColors,
                                  strings: strings,
                                  isSubmitting: isSubmitting,
                                  submitError: submitError,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPickerSection({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isBusy,
  }) {
    final vm = widget.viewModel;
    final selectedPhoto = vm.selectedPhoto;
    final existingUrl = vm.existingPhotoUrl;
    final hasAnyPhoto = selectedPhoto != null || existingUrl != null;

    Widget avatarContent;
    if (selectedPhoto != null) {
      avatarContent = Image.memory(
        selectedPhoto.bytes,
        key: const ValueKey('pet_photo_local_preview'),
        fit: BoxFit.cover,
        width: 96,
        height: 96,
      );
    } else if (existingUrl != null) {
      avatarContent = Image.network(
        existingUrl,
        key: const ValueKey('pet_photo_remote_preview'),
        fit: BoxFit.cover,
        width: 96,
        height: 96,
        errorBuilder: (_, _, _) => Icon(
          Icons.pets_rounded,
          size: 40,
          color: colorScheme.primary,
        ),
      );
    } else {
      avatarContent = Icon(
        Icons.pets_rounded,
        size: 40,
        color: colorScheme.primary,
      );
    }

    return Column(
      children: [
        Center(
          child: InkWell(
            key: const ValueKey('pet_photo_picker_button'),
            onTap: isBusy ? null : _openPhotoSourceSheet,
            borderRadius: BorderRadius.circular(Dimens.radiusXl),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(Dimens.radiusXl),
                    border: Border.all(color: dogmeColors.lineSubtle),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatarContent,
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.surface,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          key: const ValueKey('pet_photo_action_button'),
          onPressed: isBusy ? null : _openPhotoSourceSheet,
          icon: const Icon(Icons.add_a_photo_outlined, size: 18),
          label: Text(
            hasAnyPhoto
                ? strings.petPhotoChangeAction
                : strings.petPhotoAddAction,
          ),
        ),
        if (_photoError != null && _photoError!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            _photoError!,
            key: const ValueKey('pet_photo_error_text'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep1(
    BuildContext context, {
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isBusy,
  }) {
    final vm = widget.viewModel;
    final speciesLoading = vm.loadSpecies.running;
    final speciesError = switch (vm.loadSpecies.result) {
      Error(:final error) => error,
      _ => null,
    };
    final breedsLoading = vm.loadBreeds.running;
    final breedsError = switch (vm.loadBreeds.result) {
      Error(:final error) => error,
      _ => null,
    };

    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.petCreateStepBasicTitle,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            strings.petCreateStepBasicSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
          const SizedBox(height: 20),

          // Foto do pet
          _buildPhotoPickerSection(
            theme: theme,
            colorScheme: colorScheme,
            dogmeColors: dogmeColors,
            strings: strings,
            isBusy: isBusy,
          ),
          const SizedBox(height: 20),

          // Nome
          TextFormField(
            key: const ValueKey('pet_name_field'),
            controller: _nameController,
            enabled: !isBusy,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.petNameLabel,
              hintText: strings.petNameHint,
              prefixIcon: const Icon(Icons.pets_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.petNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Espécie
          Text(strings.petSpeciesLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          if (speciesLoading && vm.species.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (speciesError != null && vm.species.isEmpty)
            _InlineErrorCard(
              message: speciesError,
              retryLabel: strings.retryButton,
              onRetry: vm.loadSpecies.execute,
            )
          else if (vm.species.isEmpty)
            Text(
              strings.petSpeciesEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: dogmeColors.inkMuted,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in vm.species)
                  ChoiceChip(
                    key: ValueKey('pet_species_${item.id}'),
                    label: Text(item.name),
                    selected: vm.selectedSpecies?.id == item.id,
                    onSelected: isBusy ? null : (_) => vm.selectSpecies(item),
                  ),
              ],
            ),
          if (_showStep1ValidationErrors && vm.selectedSpecies == null) ...[
            const SizedBox(height: 6),
            Text(
              strings.petSpeciesRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Raça
          Text(strings.petBreedLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          InkWell(
            key: const ValueKey('pet_breed_selector'),
            borderRadius: BorderRadius.circular(Dimens.radiusMd),
            onTap: (isBusy || vm.selectedSpecies == null || breedsLoading)
                ? null
                : _openBreedPicker,
            child: InputDecorator(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.category_outlined),
                suffixIcon: breedsLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Icon(Icons.keyboard_arrow_down_rounded),
                errorText:
                    _showStep1ValidationErrors && vm.selectedBreed == null
                    ? strings.petBreedRequired
                    : null,
              ),
              child: Text(
                vm.selectedBreed?.name ??
                    (vm.selectedSpecies == null
                        ? strings.petBreedSelectSpeciesFirst
                        : strings.petBreedHint),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: vm.selectedBreed != null
                      ? colorScheme.onSurface
                      : dogmeColors.inkMuted,
                ),
              ),
            ),
          ),
          if (breedsError != null && vm.selectedSpecies != null) ...[
            const SizedBox(height: 8),
            _InlineErrorCard(
              message: breedsError,
              retryLabel: strings.retryButton,
              onRetry: () => vm.loadBreeds.execute(vm.selectedSpecies!.id),
            ),
          ],
          const SizedBox(height: 20),

          // Sexo
          Text(strings.petSexLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<PetSex>(
            key: const ValueKey('pet_sex_selector'),
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              ButtonSegment<PetSex>(
                value: PetSex.male,
                label: Text(strings.petSexMale),
                icon: const Icon(Icons.male_rounded),
              ),
              ButtonSegment<PetSex>(
                value: PetSex.female,
                label: Text(strings.petSexFemale),
                icon: const Icon(Icons.female_rounded),
              ),
            ],
            selected: {if (vm.selectedSex != null) vm.selectedSex!},
            onSelectionChanged: isBusy
                ? null
                : (selection) {
                    if (selection.isNotEmpty) {
                      vm.selectSex(selection.first);
                    }
                  },
          ),
          if (_showStep1ValidationErrors && vm.selectedSex == null) ...[
            const SizedBox(height: 6),
            Text(
              strings.petSexRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // Porte
          Text(strings.petSizeLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final size in PetSize.values)
                ChoiceChip(
                  key: ValueKey('pet_size_${size.apiValue}'),
                  label: Text(_sizeLabel(size, strings)),
                  selected: vm.selectedSize == size,
                  onSelected: isBusy ? null : (_) => vm.selectSize(size),
                ),
            ],
          ),
          if (_showStep1ValidationErrors && vm.selectedSize == null) ...[
            const SizedBox(height: 6),
            Text(
              strings.petSizeRequired,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 28),

          FilledButton(
            key: const ValueKey('pet_create_continue_button'),
            onPressed: isBusy ? null : _handleContinue,
            child: Text(strings.continueButton),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2(
    BuildContext context, {
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isSubmitting,
    required String? submitError,
  }) {
    final vm = widget.viewModel;
    final saveLabel = vm.isEditing
        ? strings.petUpdateButton
        : strings.petSaveButton;
    final savingLabel = vm.isEditing
        ? strings.petUpdatingButton
        : strings.petSavingButton;

    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.petCreateStepHealthTitle,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            strings.petCreateStepHealthSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
          const SizedBox(height: 20),

          if (submitError != null && submitError.isNotEmpty) ...[
            Container(
              key: const ValueKey('pet_create_error_banner'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
              ),
              child: Text(
                submitError,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Data de nascimento
          InkWell(
            key: const ValueKey('pet_birth_date_field'),
            borderRadius: BorderRadius.circular(Dimens.radiusMd),
            onTap: isSubmitting ? null : _handlePickBirthDate,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: strings.petBirthDateLabel,
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: vm.birthDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: isSubmitting
                            ? null
                            : () => vm.setBirthDate(null),
                      )
                    : const Icon(Icons.calendar_today_outlined),
              ),
              child: Text(
                vm.birthDate != null
                    ? _formatDate(vm.birthDate!)
                    : strings.petBirthDateHint,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: vm.birthDate != null
                      ? colorScheme.onSurface
                      : dogmeColors.inkMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Castrado
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              key: const ValueKey('pet_neutered_switch'),
              value: vm.isNeutered,
              onChanged: isSubmitting ? null : vm.setIsNeutered,
              title: Text(strings.petNeuteredLabel),
              subtitle: Text(
                strings.petNeuteredSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: dogmeColors.inkMuted,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Peso
          TextFormField(
            key: const ValueKey('pet_weight_field'),
            controller: _weightController,
            enabled: !isSubmitting,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.petWeightLabel,
              hintText: strings.petWeightHint,
              prefixIcon: const Icon(Icons.monitor_weight_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              final normalized = value.trim().replaceAll(',', '.');
              final parsed = double.tryParse(normalized);
              if (parsed == null || parsed <= 0 || normalized.length > 10) {
                return strings.petWeightInvalid;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Alergias
          TextFormField(
            key: const ValueKey('pet_allergies_field'),
            controller: _allergiesController,
            enabled: !isSubmitting,
            maxLength: 255,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: strings.petAllergiesLabel,
              hintText: strings.petAllergiesHint,
              prefixIcon: const Icon(Icons.healing_outlined),
            ),
          ),
          const SizedBox(height: 12),

          // Condições médicas
          TextFormField(
            key: const ValueKey('pet_medical_conditions_field'),
            controller: _medicalConditionsController,
            enabled: !isSubmitting,
            minLines: 2,
            maxLines: 4,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              labelText: strings.petMedicalConditionsLabel,
              hintText: strings.petMedicalConditionsHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),

          // Observações
          TextFormField(
            key: const ValueKey('pet_notes_field'),
            controller: _notesController,
            enabled: !isSubmitting,
            minLines: 2,
            maxLines: 4,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: strings.petNotesLabel,
              hintText: strings.petNotesHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('pet_create_back_button'),
                  onPressed: isSubmitting ? null : _handleBack,
                  child: Text(strings.backButton),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const ValueKey('pet_create_submit_button'),
                  onPressed: isSubmitting ? null : _handleSubmit,
                  child: isSubmitting
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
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
                            Text(savingLabel),
                          ],
                        )
                      : Text(saveLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _PhotoSheetAction { gallery, camera, clear }

class _InlineErrorCard extends StatelessWidget {
  const _InlineErrorCard({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(Dimens.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}

class _BreedPickerSheet extends StatefulWidget {
  const _BreedPickerSheet({
    required this.breeds,
    required this.selectedBreedId,
  });

  final List<BreedModel> breeds;
  final String? selectedBreedId;

  @override
  State<_BreedPickerSheet> createState() => _BreedPickerSheetState();
}

class _BreedPickerSheetState extends State<_BreedPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final strings = AppStrings.of(context);

    final filtered = _query.trim().isEmpty
        ? widget.breeds
        : widget.breeds
              .where(
                (b) => b.name.toLowerCase().contains(
                  _query.trim().toLowerCase(),
                ),
              )
              .toList();

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    strings.petBreedLabel,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: TextField(
              key: const ValueKey('pet_breed_search_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: strings.petBreedSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (value) {
                setState(() {
                  _query = value;
                });
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        strings.petBreedEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final breed = filtered[index];
                      final isSelected = breed.id == widget.selectedBreedId;
                      return ListTile(
                        key: ValueKey('pet_breed_option_${breed.id}'),
                        title: Text(breed.name),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: colorScheme.primary,
                              )
                            : null,
                        onTap: () => Navigator.of(context).pop(breed),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
