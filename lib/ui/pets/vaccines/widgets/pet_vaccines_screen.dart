import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        showCupertinoModalPopup;
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/pet_vaccines_viewmodel.dart';
import 'pet_vaccine_picker_screen.dart';

/// Tela de carteira de vacinas de um pet.
class PetVaccinesScreen extends StatefulWidget {
  const PetVaccinesScreen({
    super.key,
    required this.viewModel,
  });

  final PetVaccinesViewModel viewModel;

  @override
  State<PetVaccinesScreen> createState() => _PetVaccinesScreenState();
}

class _PetVaccinesScreenState extends State<PetVaccinesScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadAll.execute);
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  Future<void> _confirmDelete(PetVaccineModel vaccine) async {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.petVaccineDeleteTitle),
        content: Text(strings.petVaccineDeleteMessage(vaccine.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelButton),
          ),
          TextButton(
            key: const ValueKey('pet_vaccine_confirm_delete_button'),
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

    await widget.viewModel.deleteVaccine.execute(vaccine.id);
    if (!mounted) return;

    switch (widget.viewModel.deleteVaccine.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.petVaccineDeletedSuccess)),
        );
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  Future<void> _openAddVaccinePage() async {
    final strings = AppStrings.of(context);
    final catalog = widget.viewModel.catalogVaccines;
    if (catalog.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.petVaccineNoCatalog)),
      );
      return;
    }

    final created = await Navigator.of(context).push<CreatePetVaccineRequest>(
      MaterialPageRoute<CreatePetVaccineRequest>(
        builder: (_) => PetVaccineCreateScreen(
          petId: widget.viewModel.petId,
          catalogVaccines: catalog,
        ),
      ),
    );

    if (created == null || !mounted) return;

    await widget.viewModel.addVaccine.execute(created);
    if (!mounted) return;

    switch (widget.viewModel.addVaccine.result) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.petVaccineAddedSuccess)),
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
        widget.viewModel.loadAll,
        widget.viewModel.addVaccine,
        widget.viewModel.deleteVaccine,
      ]),
      builder: (context, _) {
        final pet = widget.viewModel.pet;
        final vaccines = widget.viewModel.vaccines;
        final isLoading = widget.viewModel.loadAll.running;
        final isSaving = widget.viewModel.addVaccine.running;
        final loadError = switch (widget.viewModel.loadAll.result) {
          Error(:final error) => error,
          _ => null,
        };

        return Scaffold(
          appBar: AppBar(
            title: Text(
              pet != null
                  ? '${strings.petVaccinesTitle} · ${pet.name}'
                  : strings.petVaccinesTitle,
            ),
          ),
          floatingActionButton: widget.viewModel.isOwner && !isLoading
              ? FloatingActionButton.extended(
                  key: const ValueKey('pet_vaccines_add_fab'),
                  onPressed: isSaving ? null : _openAddVaccinePage,
                  icon: isSaving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.add_rounded),
                  label: Text(strings.petVaccinesAddButton),
                )
              : null,
          body: SafeArea(
            child: Builder(
              builder: (context) {
                if (isLoading && vaccines.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (loadError != null && vaccines.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: dimens.edgeInsetsScreenSymmetric,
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
                                onPressed: widget.viewModel.loadAll.execute,
                                child: Text(strings.retryButton),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                if (vaccines.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: dimens.edgeInsetsScreenSymmetric,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Dimens.maxFormWidth,
                        ),
                        child: Card(
                          key: const ValueKey('pet_vaccines_empty_state'),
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
                                    Icons.vaccines_outlined,
                                    size: 32,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  strings.petVaccinesEmptyTitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  strings.petVaccinesEmptySubtitle,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: dogmeColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: widget.viewModel.loadAll.execute,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      dimens.paddingScreenHorizontal,
                      dimens.paddingScreenVertical,
                      dimens.paddingScreenHorizontal,
                      dimens.paddingScreenVertical + 80,
                    ),
                    itemCount: vaccines.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final vaccine = vaccines[index];
                      final isDeleting =
                          widget.viewModel.deletingId == vaccine.id;

                      return Card(
                        key: ValueKey('pet_vaccine_card_${vaccine.id}'),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    Dimens.radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  Icons.vaccines_outlined,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vaccine.displayName,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        if (vaccine.appliedDate != null)
                                          _VaccineTag(
                                            icon: Icons.event_available_rounded,
                                            label:
                                                '${strings.petVaccineAppliedDateLabel}: ${_formatDate(vaccine.appliedDate!)}',
                                          ),
                                        if (vaccine.nextDoseDate != null)
                                          _VaccineTag(
                                            icon: Icons.event_repeat_rounded,
                                            label:
                                                '${strings.petVaccineNextDoseDateLabel.replaceAll(' (opcional)', '').replaceAll(' (optional)', '')}: ${_formatDate(vaccine.nextDoseDate!)}',
                                          ),
                                        if (vaccine.batchNumber != null)
                                          _VaccineTag(
                                            icon: Icons.tag_rounded,
                                            label: vaccine.batchNumber!,
                                          ),
                                      ],
                                    ),
                                    if (vaccine.appliedByName != null ||
                                        vaccine.appliedByProviderName !=
                                            null) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        vaccine.appliedByProviderName ??
                                            vaccine.appliedByName!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                      ),
                                    ],
                                    if (vaccine.notes != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        vaccine.notes!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: dogmeColors.inkMuted,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (widget.viewModel.isOwner)
                                IconButton(
                                  key: ValueKey(
                                    'pet_vaccine_delete_${vaccine.id}',
                                  ),
                                  onPressed: isDeleting
                                      ? null
                                      : () => _confirmDelete(vaccine),
                                  icon: isDeleting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Icon(
                                          Icons.delete_outline_rounded,
                                          color: colorScheme.error,
                                        ),
                                ),
                            ],
                          ),
                        ),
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

class _VaccineTag extends StatelessWidget {
  const _VaccineTag({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: dogmeColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(Dimens.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: dogmeColors.inkMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tela de formulário para registrar uma vacina aplicada ao pet.
/// Ao tocar no campo de vacina, navega para [PetVaccinePickerScreen] e retorna com a seleção.
class PetVaccineCreateScreen extends StatefulWidget {
  const PetVaccineCreateScreen({
    super.key,
    required this.petId,
    required this.catalogVaccines,
  });

  final String petId;
  final List<CatalogVaccineModel> catalogVaccines;

  @override
  State<PetVaccineCreateScreen> createState() => _PetVaccineCreateScreenState();
}

class _PetVaccineCreateScreenState extends State<PetVaccineCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _batchController = TextEditingController();
  final _appliedByController = TextEditingController();
  final _notesController = TextEditingController();

  CatalogVaccineModel? _selectedVaccine;
  DateTime? _appliedDate;
  DateTime? _nextDoseDate;
  bool _showVaccineRequiredError = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _appliedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _batchController.dispose();
    _appliedByController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _autoComputeNextDose(CatalogVaccineModel vaccine) {
    if (_appliedDate != null &&
        vaccine.validityDays != null &&
        vaccine.validityDays! > 0) {
      _nextDoseDate = _appliedDate!.add(Duration(days: vaccine.validityDays!));
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  Future<void> _openVaccinePicker() async {
    FocusScope.of(context).unfocus();
    final picked = await Navigator.of(context).push<CatalogVaccineModel>(
      MaterialPageRoute<CatalogVaccineModel>(
        builder: (_) => PetVaccinePickerScreen(
          catalogVaccines: widget.catalogVaccines,
          selectedVaccineId: _selectedVaccine?.id,
        ),
      ),
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedVaccine = picked;
        _showVaccineRequiredError = false;
        _autoComputeNextDose(picked);
      });
    }
  }

  Future<DateTime?> _pickDate({
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) async {
    final clampedInitial = initialDate.isAfter(lastDate)
        ? lastDate
        : initialDate.isBefore(firstDate)
        ? firstDate
        : initialDate;

    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    if (isIOS) {
      return _showCupertinoVaccineDatePicker(
        initialDate: clampedInitial,
        firstDate: firstDate,
        lastDate: lastDate,
      );
    }

    return showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
  }

  Future<DateTime?> _showCupertinoVaccineDatePicker({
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
          key: const ValueKey('pet_vaccine_ios_date_picker_sheet'),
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
                        key: const ValueKey(
                          'pet_vaccine_ios_date_picker_cancel',
                        ),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text(
                          strings.cancelButton,
                          style: TextStyle(color: dogmeColors.inkMuted),
                        ),
                      ),
                      CupertinoButton(
                        key: const ValueKey('pet_vaccine_ios_date_picker_done'),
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

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (_selectedVaccine == null) {
      setState(() => _showVaccineRequiredError = true);
      return;
    }
    if (!formValid) return;

    Navigator.of(context).pop(
      CreatePetVaccineRequest(
        petId: widget.petId,
        catalogVaccineId: _selectedVaccine!.id,
        appliedDate: _appliedDate,
        nextDoseDate: _nextDoseDate,
        batchNumber: _batchController.text,
        appliedByName: _appliedByController.text,
        notes: _notesController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.petVaccinesAddButton),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: dimens.edgeInsetsScreenSymmetric,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Dimens.maxFormWidth),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          key: const ValueKey('pet_vaccine_selector_field'),
                          borderRadius: BorderRadius.circular(Dimens.radiusMd),
                          onTap: _openVaccinePicker,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: strings.petVaccineSelectLabel,
                              errorText: _showVaccineRequiredError
                                  ? strings.petVaccineSelectRequired
                                  : null,
                              prefixIcon: const Icon(Icons.vaccines_outlined),
                              suffixIcon: const Icon(
                                Icons.chevron_right_rounded,
                              ),
                            ),
                            child: Text(
                              _selectedVaccine?.name ??
                                  strings.petVaccinePickerPlaceholder,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: _selectedVaccine != null
                                    ? theme.colorScheme.onSurface
                                    : dogmeColors.inkMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          key: const ValueKey('pet_vaccine_applied_date_field'),
                          borderRadius: BorderRadius.circular(Dimens.radiusMd),
                          onTap: () async {
                            final now = DateTime.now();
                            final today = DateTime(
                              now.year,
                              now.month,
                              now.day,
                            );
                            final picked = await _pickDate(
                              initialDate: _appliedDate ?? today,
                              firstDate: DateTime(now.year - 25, 1, 1),
                              lastDate: today,
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _appliedDate = picked;
                                if (_selectedVaccine != null) {
                                  _autoComputeNextDose(_selectedVaccine!);
                                }
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: strings.petVaccineAppliedDateLabel,
                              prefixIcon: const Icon(
                                Icons.event_available_rounded,
                              ),
                            ),
                            child: Text(
                              _appliedDate != null
                                  ? _formatDate(_appliedDate!)
                                  : strings.petVaccinePickDateHint,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          key: const ValueKey(
                            'pet_vaccine_next_dose_date_field',
                          ),
                          borderRadius: BorderRadius.circular(Dimens.radiusMd),
                          onTap: () async {
                            final now = DateTime.now();
                            final defaultNext = DateTime(
                              now.year + 1,
                              now.month,
                              now.day,
                            );
                            final picked = await _pickDate(
                              initialDate: _nextDoseDate ?? defaultNext,
                              firstDate: DateTime(now.year - 1, 1, 1),
                              lastDate: DateTime(now.year + 10, 12, 31),
                            );
                            if (picked != null && mounted) {
                              setState(() => _nextDoseDate = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: strings.petVaccineNextDoseDateLabel,
                              prefixIcon: const Icon(
                                Icons.event_repeat_rounded,
                              ),
                              suffixIcon: _nextDoseDate != null
                                  ? IconButton(
                                      tooltip: strings.petVaccineClearDate,
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          setState(() => _nextDoseDate = null),
                                    )
                                  : null,
                            ),
                            child: Text(
                              _nextDoseDate != null
                                  ? _formatDate(_nextDoseDate!)
                                  : strings.petVaccinePickDateHint,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: _nextDoseDate != null
                                    ? theme.colorScheme.onSurface
                                    : dogmeColors.inkMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey('pet_vaccine_batch_field'),
                          controller: _batchController,
                          decoration: InputDecoration(
                            labelText: strings.petVaccineBatchLabel,
                            prefixIcon: const Icon(Icons.tag_rounded),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey('pet_vaccine_applied_by_field'),
                          controller: _appliedByController,
                          decoration: InputDecoration(
                            labelText: strings.petVaccineAppliedByLabel,
                            prefixIcon: const Icon(
                              Icons.medical_services_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey('pet_vaccine_notes_field'),
                          controller: _notesController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: strings.petVaccineNotesLabel,
                            prefixIcon: const Icon(Icons.notes_rounded),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          key: const ValueKey('pet_vaccine_save_button'),
                          onPressed: _submit,
                          child: Text(strings.petVaccineSaveButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
