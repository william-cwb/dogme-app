import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../routing/routes.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/role/user_role_mode_controller.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/provider_register_viewmodel.dart';

typedef ProviderDocumentPickerCallback =
    Future<ProviderDocumentFile?> Function(ImageSource source);

/// Fluxo guiado em 3 etapas de cadastro de fornecedor (exclusivo para role `user`):
/// Etapa 1: Dados do negócio
/// Etapa 2: Serviços oferecidos e modalidade
/// Etapa 3: Upload dos documentos exigidos pelos serviços selecionados
class ProviderRegisterScreen extends StatefulWidget {
  const ProviderRegisterScreen({
    super.key,
    required this.viewModel,
    this.documentPicker,
  });

  final ProviderRegisterViewModel viewModel;

  /// Injetável em testes para simular seleção de arquivo sem plugins nativos.
  final ProviderDocumentPickerCallback? documentPicker;

  @override
  State<ProviderRegisterScreen> createState() => _ProviderRegisterScreenState();
}

class _ProviderRegisterScreenState extends State<ProviderRegisterScreen> {
  static const _totalSteps = 3;
  static const _maxDocumentBytes = 10 * 1024 * 1024; // 10 MB

  final _step1FormKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _businessDocumentController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _serviceSearchController = TextEditingController();
  final _scrollController = ScrollController();

  final _imagePicker = ImagePicker();

  int _currentStep = 0;
  String _serviceQuery = '';
  bool _showStep2ValidationError = false;
  bool _showStep3ValidationError = false;
  String? _documentPickError;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      widget.viewModel.loadCatalogServices.execute();
    });
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessDocumentController.dispose();
    _descriptionController.dispose();
    _serviceSearchController.dispose();
    _scrollController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _goToStep(int step) {
    if (step == _currentStep) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _currentStep = step;
      _documentPickError = null;
      if (step != 1) _showStep2ValidationError = false;
      if (step != 2) _showStep3ValidationError = false;
    });
    _scrollToTop();
  }

  void _handleStep1Next() {
    final form = _step1FormKey.currentState;
    if (form == null || !form.validate()) return;

    if (widget.viewModel.catalogServices.isEmpty &&
        !widget.viewModel.loadCatalogServices.running) {
      widget.viewModel.loadCatalogServices.execute();
    }
    _goToStep(1);
  }

  void _handleStep2Next() {
    if (widget.viewModel.selectedServices.isEmpty) {
      setState(() {
        _showStep2ValidationError = true;
      });
      _scrollToTop();
      return;
    }
    _goToStep(2);
  }

  Future<void> _openDocumentSourceSheet(CatalogDocumentTypeModel doc) async {
    final strings = AppStrings.of(context);
    final hasAttached = widget.viewModel.documentFileFor(doc.id) != null;

    final action = await showModalBottomSheet<_DocSheetAction>(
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
                  key: const ValueKey('provider_doc_gallery_option'),
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(strings.petPhotoFromGallery),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSheetAction.gallery),
                ),
                ListTile(
                  key: const ValueKey('provider_doc_camera_option'),
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(strings.petPhotoFromCamera),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSheetAction.camera),
                ),
                if (hasAttached)
                  ListTile(
                    key: const ValueKey('provider_doc_remove_option'),
                    leading: Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(sheetContext).colorScheme.error,
                    ),
                    title: Text(
                      strings.providerDocumentRemoveAction,
                      style: TextStyle(
                        color: Theme.of(sheetContext).colorScheme.error,
                      ),
                    ),
                    onTap: () => Navigator.of(
                      sheetContext,
                    ).pop(_DocSheetAction.remove),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (action == _DocSheetAction.remove) {
      setState(() {
        _documentPickError = null;
      });
      widget.viewModel.removeDocumentFile(doc.id);
      return;
    }

    final source = action == _DocSheetAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    await _pickDocumentFile(doc.id, source);
  }

  Future<void> _pickDocumentFile(
    String documentTypeId,
    ImageSource source,
  ) async {
    final strings = AppStrings.of(context);
    setState(() {
      _documentPickError = null;
    });

    try {
      final picked = widget.documentPicker != null
          ? await widget.documentPicker!(source)
          : await _pickWithImagePicker(source);

      if (!mounted || picked == null) return;

      if (picked.bytes.length > _maxDocumentBytes) {
        setState(() {
          _documentPickError = strings.providerDocumentTooLarge;
        });
        return;
      }

      widget.viewModel.setDocumentFile(documentTypeId, picked);
      if (widget.viewModel.hasAllRequiredDocumentsAttached &&
          _showStep3ValidationError) {
        setState(() {
          _showStep3ValidationError = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _documentPickError = strings.providerDocumentPickError;
      });
    }
  }

  Future<ProviderDocumentFile?> _pickWithImagePicker(ImageSource source) async {
    final xFile = await _imagePicker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    if (xFile == null) return null;

    final bytes = await xFile.readAsBytes();
    final filename = xFile.name.isNotEmpty ? xFile.name : 'document.jpg';
    final lower = filename.toLowerCase();
    final mimeType = lower.endsWith('.png')
        ? 'image/png'
        : lower.endsWith('.pdf')
        ? 'application/pdf'
        : 'image/jpeg';

    return ProviderDocumentFile(
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }

  Future<void> _handleSubmit() async {
    if (!widget.viewModel.hasAllRequiredDocumentsAttached) {
      setState(() {
        _showStep3ValidationError = true;
      });
      _scrollToTop();
      return;
    }

    final command = widget.viewModel.registerProvider;
    if (command.running) return;

    FocusScope.of(context).unfocus();

    final request = CreateProviderRequest(
      type: widget.viewModel.type,
      businessName: _businessNameController.text.trim(),
      businessDocument: _businessDocumentController.text.trim(),
      description: _descriptionController.text.trim(),
      tenantId: widget.viewModel.activeTenantId,
    );

    await command.execute(request);
    if (!mounted) return;

    if (command.completed) {
      final result = command.result;
      final outcome = result is Ok<ProviderRegistrationOutcome>
          ? result.value
          : null;
      final strings = AppStrings.of(context);
      final roleController = context.read<UserRoleModeController>();
      command.clearResult();

      roleController.setMode(AppRoleMode.provider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            outcome?.hasPartialFailures == true
                ? strings.providerRegisterPartialWarning
                : strings.providerRegisterSuccess,
          ),
        ),
      );

      final goRouter = GoRouter.maybeOf(context);
      if (goRouter != null) {
        goRouter.go(Routes.providerDashboard);
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  String _modalityLabel(AppStrings strings, ServiceModality modality) {
    return switch (modality) {
      ServiceModality.atHome => strings.providerModalityAtHome,
      ServiceModality.onSite => strings.providerModalityOnSite,
      ServiceModality.remote => strings.providerModalityRemote,
    };
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  String _stepTitle(AppStrings strings) {
    return switch (_currentStep) {
      0 => strings.providerStepBusinessTitle,
      1 => strings.providerStepServicesTitle,
      _ => strings.providerStepDocumentsTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentStep > 0) {
          _goToStep(_currentStep - 1);
        }
      },
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.viewModel,
          widget.viewModel.loadCatalogServices,
          widget.viewModel.registerProvider,
        ]),
        builder: (context, _) {
          final isSubmitting = widget.viewModel.registerProvider.running;
          final submitError = switch (widget
              .viewModel
              .registerProvider
              .result) {
            Error(:final error) => error,
            _ => null,
          };
          final allServices = widget.viewModel.catalogServices;
          final selectedServicesCount =
              widget.viewModel.selectedServices.length;

          Widget? floatingActionButton;
          if (_currentStep == 1 && allServices.isNotEmpty) {
            floatingActionButton = FloatingActionButton.extended(
              key: const ValueKey('provider_step2_continue_button'),
              onPressed: isSubmitting ? null : _handleStep2Next,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(
                selectedServicesCount > 0
                    ? '${strings.continueButton} ($selectedServicesCount)'
                    : strings.continueButton,
              ),
            );
          } else if (_currentStep == 2) {
            floatingActionButton = FloatingActionButton.extended(
              key: const ValueKey('provider_register_submit_button'),
              onPressed: isSubmitting ? null : _handleSubmit,
              icon: isSubmitting
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(
                isSubmitting
                    ? strings.providerRegisterSubmittingButton
                    : strings.providerRegisterSubmitButton,
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(strings.providerRegisterTitle),
              leading: _currentStep > 0
                  ? IconButton(
                      tooltip: strings.backButton,
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: isSubmitting
                          ? null
                          : () => _goToStep(_currentStep - 1),
                    )
                  : null,
            ),
            floatingActionButton: floatingActionButton,
            body: SafeArea(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: dimens.edgeInsetsScreenSymmetric,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Dimens.maxFormWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Cabeçalho de progresso das 3 etapas
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              strings.providerStepIndicator(
                                _currentStep + 1,
                                _totalSteps,
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _stepTitle(strings),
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
                            value: (_currentStep + 1) / _totalSteps,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 20),

                        if (_currentStep == 0)
                          _buildStep1Business(
                            theme: theme,
                            colorScheme: colorScheme,
                            dogmeColors: dogmeColors,
                            strings: strings,
                            isSubmitting: isSubmitting,
                          )
                        else if (_currentStep == 1)
                          _buildStep2Services(
                            theme: theme,
                            colorScheme: colorScheme,
                            dogmeColors: dogmeColors,
                            strings: strings,
                            isSubmitting: isSubmitting,
                          )
                        else
                          _buildStep3Documents(
                            theme: theme,
                            colorScheme: colorScheme,
                            dogmeColors: dogmeColors,
                            strings: strings,
                            isSubmitting: isSubmitting,
                            submitError: submitError,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep1Business({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isSubmitting,
  }) {
    final isOrganization = widget.viewModel.type == ProviderType.organization;

    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(Dimens.radiusMd),
                ),
                child: Icon(
                  Icons.storefront_rounded,
                  size: 24,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  strings.providerRegisterHeadline,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.providerRegisterSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
          const SizedBox(height: 20),

          // Tipo de cadastro (Autônomo / Empresa)
          Text(
            strings.providerTypeLabel,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SegmentedButton<ProviderType>(
            key: const ValueKey('provider_type_selector'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment<ProviderType>(
                value: ProviderType.individual,
                icon: const Icon(Icons.person_outline_rounded),
                label: Text(strings.providerTypeIndividual),
              ),
              ButtonSegment<ProviderType>(
                value: ProviderType.organization,
                icon: const Icon(Icons.business_outlined),
                label: Text(strings.providerTypeOrganization),
              ),
            ],
            selected: {widget.viewModel.type},
            onSelectionChanged: isSubmitting
                ? null
                : (selection) {
                    if (selection.isNotEmpty) {
                      widget.viewModel.setType(selection.first);
                    }
                  },
          ),
          const SizedBox(height: 20),

          // Nome profissional / comercial
          TextFormField(
            key: const ValueKey('provider_business_name_field'),
            controller: _businessNameController,
            enabled: !isSubmitting,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (widget.viewModel.registerProvider.error) {
                widget.viewModel.registerProvider.clearResult();
              }
            },
            decoration: InputDecoration(
              labelText: isOrganization
                  ? strings.providerBusinessNameOrganizationLabel
                  : strings.providerBusinessNameIndividualLabel,
              hintText: isOrganization
                  ? strings.providerBusinessNameOrganizationHint
                  : strings.providerBusinessNameIndividualHint,
              prefixIcon: Icon(
                isOrganization
                    ? Icons.storefront_outlined
                    : Icons.badge_outlined,
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.providerBusinessNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Documento (CPF / CNPJ / RFC)
          TextFormField(
            key: const ValueKey('provider_business_document_field'),
            controller: _businessDocumentController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (widget.viewModel.registerProvider.error) {
                widget.viewModel.registerProvider.clearResult();
              }
            },
            decoration: InputDecoration(
              labelText: isOrganization
                  ? strings.providerDocumentOrganizationLabel
                  : strings.providerDocumentIndividualLabel,
              hintText: strings.providerDocumentHint,
              prefixIcon: const Icon(Icons.assignment_ind_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.providerDocumentRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Descrição
          TextFormField(
            key: const ValueKey('provider_description_field'),
            controller: _descriptionController,
            enabled: !isSubmitting,
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: strings.providerDescriptionLabel,
              hintText: strings.providerDescriptionHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),

          FilledButton(
            key: const ValueKey('provider_step1_continue_button'),
            onPressed: isSubmitting ? null : _handleStep1Next,
            child: Text(strings.continueButton),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Services({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isSubmitting,
  }) {
    final loadCmd = widget.viewModel.loadCatalogServices;
    final allServices = widget.viewModel.catalogServices;
    final query = _serviceQuery.trim().toLowerCase();
    final filteredServices = query.isEmpty
        ? allServices
        : allServices.where((service) {
            final nameMatch = service.name.toLowerCase().contains(query);
            final descMatch =
                service.description?.toLowerCase().contains(query) ?? false;
            return nameMatch || descMatch;
          }).toList();
    final selectedCount = widget.viewModel.selectedServices.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.providerStepServicesTitle,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          strings.providerStepServicesSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: dogmeColors.inkMuted,
          ),
        ),
        const SizedBox(height: 16),

        if (_showStep2ValidationError && selectedCount == 0) ...[
          _ErrorBanner(
            key: const ValueKey('provider_services_error'),
            message: strings.providerServicesRequiredError,
          ),
          const SizedBox(height: 12),
        ],

        if (loadCmd.running && allServices.isEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          ),
        ] else if (loadCmd.error && allServices.isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 32,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.providerServicesLoadError,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => loadCmd.execute(),
                    child: Text(strings.retryButton),
                  ),
                ],
              ),
            ),
          ),
        ] else if (allServices.isEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                strings.providerServicesEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: dogmeColors.inkMuted,
                ),
              ),
            ),
          ),
        ] else ...[
          // Campo de busca + contador de selecionados
          TextField(
            key: const ValueKey('provider_services_search_field'),
            controller: _serviceSearchController,
            onChanged: (value) {
              setState(() {
                _serviceQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: strings.providerServicesSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _serviceQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _serviceSearchController.clear();
                        setState(() {
                          _serviceQuery = '';
                        });
                      },
                    )
                  : null,
            ),
          ),
          if (selectedCount > 0) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  strings.providerServicesSelectedCount(selectedCount),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),

          if (filteredServices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                strings.providerServicesSearchEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: dogmeColors.inkMuted,
                ),
              ),
            )
          else
            ...filteredServices.map((service) {
              final selected = widget.viewModel.isServiceSelected(service.id);
              final modality = widget.viewModel.modalityForService(service.id);
              final requiredDocsCount = service.documentTypes
                  .where((d) => d.isRequired)
                  .length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Dimens.radiusMd),
                    side: BorderSide(
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CheckboxListTile(
                        key: ValueKey('provider_service_tile_${service.id}'),
                        value: selected,
                        onChanged: isSubmitting
                            ? null
                            : (_) {
                                widget.viewModel.toggleService(service.id);
                                if (_showStep2ValidationError &&
                                    widget
                                        .viewModel
                                        .selectedServices
                                        .isNotEmpty) {
                                  setState(() {
                                    _showStep2ValidationError = false;
                                  });
                                }
                              },
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          service.name,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (service.description != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                service.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                            ],
                            if (requiredDocsCount > 0) ...[
                              const SizedBox(height: 4),
                              Text(
                                strings.providerServiceDocsRequiredCount(
                                  requiredDocsCount,
                                ),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (selected)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.providerServiceModalityLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: ServiceModality.values.map((m) {
                                  final isCurrent = modality == m;
                                  return ChoiceChip(
                                    key: ValueKey(
                                      'provider_service_modality_${service.id}_${m.apiValue}',
                                    ),
                                    label: Text(_modalityLabel(strings, m)),
                                    selected: isCurrent,
                                    onSelected: isSubmitting
                                        ? null
                                        : (_) => widget.viewModel
                                              .setServiceModality(
                                                service.id,
                                                m,
                                              ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],

        const SizedBox(height: 88),
      ],
    );
  }

  Widget _buildStep3Documents({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required bool isSubmitting,
    required String? submitError,
  }) {
    final documents = widget.viewModel.requiredDocumentsForSelectedServices;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.providerStepDocumentsTitle,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          strings.providerStepDocumentsSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: dogmeColors.inkMuted,
          ),
        ),
        const SizedBox(height: 16),

        if (submitError != null && submitError.isNotEmpty) ...[
          _ErrorBanner(
            key: const ValueKey('provider_register_error_banner'),
            message: submitError,
          ),
          const SizedBox(height: 12),
        ],

        if (_showStep3ValidationError &&
            !widget.viewModel.hasAllRequiredDocumentsAttached) ...[
          _ErrorBanner(
            key: const ValueKey('provider_documents_error'),
            message: strings.providerDocumentsRequiredMissing,
          ),
          const SizedBox(height: 12),
        ],

        if (_documentPickError != null && _documentPickError!.isNotEmpty) ...[
          _ErrorBanner(
            key: const ValueKey('provider_document_pick_error'),
            message: _documentPickError!,
          ),
          const SizedBox(height: 12),
        ],

        if (documents.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 36,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.providerDocumentsNoneRequiredTitle,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    strings.providerDocumentsNoneRequiredSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          ...documents.map((doc) {
            final attached = widget.viewModel.documentFileFor(doc.id);
            final missingRequired =
                _showStep3ValidationError && doc.isRequired && attached == null;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                key: ValueKey('provider_document_card_${doc.id}'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimens.radiusMd),
                  side: BorderSide(
                    color: missingRequired
                        ? colorScheme.error
                        : attached != null
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    width: missingRequired || attached != null ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              doc.code,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: doc.isRequired
                                  ? colorScheme.errorContainer
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              doc.isRequired
                                  ? strings.providerDocumentRequiredBadge
                                  : strings.providerDocumentOptionalBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: doc.isRequired
                                    ? colorScheme.onErrorContainer
                                    : dogmeColors.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (attached != null)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        doc.name,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (doc.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          doc.description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (attached != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(
                              alpha: 0.35,
                            ),
                            borderRadius: BorderRadius.circular(
                              Dimens.radiusSm,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${attached.filename} (${_formatBytes(attached.bytes.length)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                              IconButton(
                                key: ValueKey(
                                  'provider_document_remove_${doc.id}',
                                ),
                                tooltip: strings.providerDocumentRemoveAction,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: colorScheme.error,
                                ),
                                onPressed: isSubmitting
                                    ? null
                                    : () => widget.viewModel.removeDocumentFile(
                                        doc.id,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: ValueKey('provider_document_upload_${doc.id}'),
                        onPressed: isSubmitting
                            ? null
                            : () => _openDocumentSourceSheet(doc),
                        icon: Icon(
                          attached != null
                              ? Icons.swap_horiz_rounded
                              : Icons.upload_file_rounded,
                          size: 18,
                        ),
                        label: Text(
                          attached != null
                              ? strings.providerDocumentChangeAction
                              : strings.providerDocumentUploadAction,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

        const SizedBox(height: 88),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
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

enum _DocSheetAction {
  gallery,
  camera,
  remove,
}
