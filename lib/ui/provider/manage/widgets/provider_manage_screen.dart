import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/ui/notifications_bell_button.dart';
import '../../../core/ui/role_mode_switcher_chip.dart';
import '../../register/widgets/provider_register_screen.dart'
    show ProviderDocumentPickerCallback;
import '../view_models/provider_manage_viewmodel.dart';
import 'provider_add_service_screen.dart';

enum _ManageTab {
  profile,
  services,
  documents,
}

enum _DocSourceAction {
  gallery,
  camera,
}

/// Tela de gestão do fornecedor: dados do negócio, serviços oferecidos e documentos.
class ProviderManageScreen extends StatefulWidget {
  const ProviderManageScreen({
    super.key,
    required this.viewModel,
    this.documentPicker,
  });

  final ProviderManageViewModel viewModel;

  /// Injetável em testes para simular seleção de arquivo sem plugins nativos.
  final ProviderDocumentPickerCallback? documentPicker;

  @override
  State<ProviderManageScreen> createState() => _ProviderManageScreenState();
}

class _ProviderManageScreenState extends State<ProviderManageScreen> {
  static const _maxDocumentBytes = 10 * 1024 * 1024; // 10 MB

  final _profileFormKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _businessDocumentController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  _ManageTab _activeTab = _ManageTab.services;
  bool _hydratedProfile = false;
  String? _uploadingDocumentTypeId;
  String? _viewingDocumentId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_loadInitial);
  }

  Future<void> _loadInitial() async {
    await widget.viewModel.loadAll.execute();
    if (!mounted) return;
    _hydrateProfileFields();
  }

  void _hydrateProfileFields({bool force = false}) {
    final provider = widget.viewModel.provider;
    if (provider == null) return;
    if (_hydratedProfile && !force) return;

    _hydratedProfile = true;
    _businessNameController.text = provider.businessName;
    _businessDocumentController.text = provider.businessDocument;
    _descriptionController.text = provider.description ?? '';
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessDocumentController.dispose();
    _descriptionController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  String _providerStatusLabel(AppStrings strings, String status) {
    return switch (status) {
      'active' => strings.providerStatusActive,
      'refused' => strings.providerStatusRefused,
      'suspended' => strings.providerStatusSuspended,
      'blocked' => strings.providerStatusBlocked,
      'incomplete' => strings.providerStatusIncomplete,
      _ => strings.providerStatusUnderReview,
    };
  }

  String _modalityLabel(AppStrings strings, ServiceModality modality) {
    return switch (modality) {
      ServiceModality.atHome => strings.providerModalityAtHome,
      ServiceModality.onSite => strings.providerModalityOnSite,
      ServiceModality.remote => strings.providerModalityRemote,
    };
  }

  Future<void> _handleSaveProfile() async {
    final form = _profileFormKey.currentState;
    if (form == null || !form.validate()) return;
    if (widget.viewModel.updateProfile.running) return;

    FocusScope.of(context).unfocus();

    await widget.viewModel.updateProfile.execute(
      UpdateProviderRequest(
        type: widget.viewModel.draftType,
        businessName: _businessNameController.text.trim(),
        businessDocument: _businessDocumentController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
    if (!mounted) return;

    final strings = AppStrings.of(context);
    final result = widget.viewModel.updateProfile.result;
    if (result is Ok<ProviderModel>) {
      _hydrateProfileFields(force: true);
      widget.viewModel.updateProfile.clearResult();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerManageUpdatedSuccess)),
      );
    } else if (result is Error<ProviderModel>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error)),
      );
    }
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

  Future<void> _openDocumentUploadSheet(ProviderDocumentItem item) async {
    if (item.documentTypeId.isEmpty) return;
    final strings = AppStrings.of(context);

    final action = await showModalBottomSheet<_DocSourceAction>(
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
                  key: const ValueKey('manage_doc_gallery_option'),
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(strings.petPhotoFromGallery),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSourceAction.gallery),
                ),
                ListTile(
                  key: const ValueKey('manage_doc_camera_option'),
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(strings.petPhotoFromCamera),
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(_DocSourceAction.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    final source = action == _DocSourceAction.camera
        ? ImageSource.camera
        : ImageSource.gallery;

    try {
      final picked = widget.documentPicker != null
          ? await widget.documentPicker!(source)
          : await _pickWithImagePicker(source);

      if (!mounted || picked == null) return;

      if (picked.bytes.length > _maxDocumentBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerDocumentTooLarge)),
        );
        return;
      }

      setState(() {
        _uploadingDocumentTypeId = item.documentTypeId;
      });

      await widget.viewModel.uploadDocument.execute((
        documentTypeId: item.documentTypeId,
        file: picked,
      ));

      if (!mounted) return;
      final result = widget.viewModel.uploadDocument.result;
      if (result is Ok<ProviderDocumentModel>) {
        widget.viewModel.uploadDocument.clearResult();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(strings.providerManageDocumentUploadedSuccess)),
        );
      } else if (result is Error<ProviderDocumentModel>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.error)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.providerDocumentPickError)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploadingDocumentTypeId = null;
        });
      }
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

  Future<void> _openDocumentPreview(ProviderDocumentItem item) async {
    final doc = item.uploadedDocument;
    if (doc == null || _viewingDocumentId != null) return;

    final strings = AppStrings.of(context);
    setState(() {
      _viewingDocumentId = doc.id;
    });

    final result = await widget.viewModel.loadDocumentFile(doc.id);
    if (!mounted) return;

    setState(() {
      _viewingDocumentId = null;
    });

    switch (result) {
      case Ok<ProviderDocumentFile>(:final value):
        await Navigator.of(context, rootNavigator: true).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => _ProviderDocumentPreviewScreen(
              title: '[${item.code}] ${item.name}',
              file: value,
            ),
          ),
        );
      case Error<ProviderDocumentFile>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.isNotEmpty
                  ? error
                  : strings.providerManageViewDocumentError,
            ),
          ),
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
        widget.viewModel.loadAll,
        widget.viewModel.updateProfile,
        widget.viewModel.addService,
        widget.viewModel.removeService,
        widget.viewModel.uploadDocument,
      ]),
      builder: (context, _) {
        final provider = widget.viewModel.provider;
        final isLoading = widget.viewModel.loadAll.running;
        final loadError = switch (widget.viewModel.loadAll.result) {
          Error(:final error) => error,
          _ => null,
        };
        final rejectedCount = widget.viewModel.rejectedDocumentsCount;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTitle),
            actions: const [
              RoleModeSwitcherChip(),
              NotificationsBellButton(),
            ],
          ),
          floatingActionButton:
              provider != null && _activeTab == _ManageTab.services
              ? FloatingActionButton.extended(
                  key: const ValueKey('provider_manage_add_service_fab'),
                  onPressed: widget.viewModel.addService.running
                      ? null
                      : _openAddServicesPage,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(strings.providerManageAddServiceButton),
                )
              : null,
          body: SafeArea(
            child: Builder(
              builder: (context) {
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
                            loadError ?? strings.providerManageLoadError,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: _loadInitial,
                            child: Text(strings.retryButton),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await widget.viewModel.loadAll.execute();
                    if (mounted) _hydrateProfileFields(force: true);
                  },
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
                            // Card resumo com status atual
                            _ProviderStatusCard(
                              provider: provider,
                              statusLabel: _providerStatusLabel(
                                strings,
                                provider.status,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Seletor de seção (Serviços / Documentos / Cadastro)
                            SegmentedButton<_ManageTab>(
                              key: const ValueKey('provider_manage_tabs'),
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment<_ManageTab>(
                                  value: _ManageTab.services,
                                  label: Text(
                                    strings.providerManageTabServices,
                                  ),
                                ),
                                ButtonSegment<_ManageTab>(
                                  value: _ManageTab.documents,
                                  label: Text(
                                    rejectedCount > 0
                                        ? '${strings.providerManageTabDocuments} ($rejectedCount)'
                                        : strings.providerManageTabDocuments,
                                  ),
                                ),
                                ButtonSegment<_ManageTab>(
                                  value: _ManageTab.profile,
                                  label: Text(strings.providerManageTabProfile),
                                ),
                              ],
                              selected: {_activeTab},
                              onSelectionChanged: (selection) {
                                if (selection.isNotEmpty) {
                                  setState(() {
                                    _activeTab = selection.first;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 20),

                            if (_activeTab == _ManageTab.profile)
                              _buildProfileTab(
                                theme: theme,
                                colorScheme: colorScheme,
                                strings: strings,
                              )
                            else if (_activeTab == _ManageTab.services)
                              _buildServicesTab(
                                theme: theme,
                                colorScheme: colorScheme,
                                dogmeColors: dogmeColors,
                                strings: strings,
                                provider: provider,
                              )
                            else
                              _buildDocumentsTab(
                                theme: theme,
                                colorScheme: colorScheme,
                                dogmeColors: dogmeColors,
                                strings: strings,
                              ),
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
      },
    );
  }

  Widget _buildProfileTab({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required AppStrings strings,
  }) {
    final isSaving = widget.viewModel.updateProfile.running;
    final isOrganization =
        widget.viewModel.draftType == ProviderType.organization;

    return Form(
      key: _profileFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.providerTypeLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<ProviderType>(
            key: const ValueKey('provider_manage_type_selector'),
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
            selected: {widget.viewModel.draftType},
            onSelectionChanged: isSaving
                ? null
                : (selection) {
                    if (selection.isNotEmpty) {
                      widget.viewModel.setDraftType(selection.first);
                    }
                  },
          ),
          const SizedBox(height: 16),

          TextFormField(
            key: const ValueKey('provider_manage_business_name_field'),
            controller: _businessNameController,
            enabled: !isSaving,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: isOrganization
                  ? strings.providerBusinessNameOrganizationLabel
                  : strings.providerBusinessNameIndividualLabel,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.providerBusinessNameRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          TextFormField(
            key: const ValueKey('provider_manage_business_document_field'),
            controller: _businessDocumentController,
            enabled: !isSaving,
            decoration: InputDecoration(
              labelText: isOrganization
                  ? strings.providerDocumentOrganizationLabel
                  : strings.providerDocumentIndividualLabel,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.providerDocumentRequired;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          TextFormField(
            key: const ValueKey('provider_manage_description_field'),
            controller: _descriptionController,
            enabled: !isSaving,
            minLines: 3,
            maxLines: 5,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: strings.providerDescriptionLabel,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),

          FilledButton(
            key: const ValueKey('provider_manage_save_profile_button'),
            onPressed: isSaving ? null : _handleSaveProfile,
            child: isSaving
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
                      Text(strings.providerManageSavingButton),
                    ],
                  )
                : Text(strings.providerManageSaveButton),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildServicesTab({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
    required ProviderModel provider,
  }) {
    final services = provider.services;
    final isBusy =
        widget.viewModel.removeService.running ||
        widget.viewModel.addService.running;

    if (services.isEmpty) {
      return Padding(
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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: dogmeColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...services.map((service) {
          final serviceName =
              service.catalogServiceName ?? service.catalogServiceId;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              key: ValueKey('provider_manage_service_${service.id}'),
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(Dimens.radiusSm),
                  ),
                  child: Icon(
                    Icons.pets_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ),
                title: Text(serviceName, style: theme.textTheme.titleSmall),
                subtitle: Text(
                  _modalityLabel(strings, service.modality),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: dogmeColors.inkMuted,
                  ),
                ),
                trailing: IconButton(
                  key: ValueKey('provider_manage_remove_service_${service.id}'),
                  tooltip: strings.providerManageRemoveServiceTitle,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colorScheme.error,
                  ),
                  onPressed: isBusy
                      ? null
                      : () => _confirmRemoveService(service),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 88),
      ],
    );
  }

  Widget _buildDocumentsTab({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required DogmeColors dogmeColors,
    required AppStrings strings,
  }) {
    final items = widget.viewModel.documentItems;

    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            strings.providerManageNoDocuments,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: dogmeColors.inkMuted,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...items.map((item) {
          final isUploading = _uploadingDocumentTypeId == item.documentTypeId;
          final doc = item.uploadedDocument;

          final (statusLabel, badgeBg, badgeFg) = item.isRejected
              ? (
                  strings.providerDocStatusRejected,
                  colorScheme.errorContainer,
                  colorScheme.onErrorContainer,
                )
              : item.isApproved
              ? (
                  strings.providerDocStatusApproved,
                  colorScheme.primaryContainer,
                  colorScheme.primary,
                )
              : item.isPending
              ? (
                  strings.providerDocStatusPending,
                  colorScheme.secondaryContainer,
                  colorScheme.onSecondaryContainer,
                )
              : (
                  strings.providerDocStatusMissing,
                  colorScheme.surfaceContainerHighest,
                  dogmeColors.inkMuted,
                );

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              key: ValueKey('provider_manage_doc_${item.documentTypeId}'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
                side: BorderSide(
                  color: item.isRejected
                      ? colorScheme.error
                      : colorScheme.outlineVariant,
                  width: item.isRejected ? 1.5 : 1,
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
                            item.code,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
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
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            statusLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: badgeFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (item.isRequired)
                          Text(
                            strings.providerDocumentRequiredBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: dogmeColors.inkMuted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(item.name, style: theme.textTheme.titleSmall),

                    if (item.isRejected &&
                        doc?.notes != null &&
                        doc!.notes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.65,
                          ),
                          borderRadius: BorderRadius.circular(Dimens.radiusSm),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.providerManageRejectionReasonLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              doc.notes!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (doc != null || (!item.isApproved && item.documentTypeId.isNotEmpty)) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (doc != null)
                            OutlinedButton.icon(
                              key: ValueKey(
                                'provider_manage_view_doc_${item.documentTypeId}',
                              ),
                              onPressed: _viewingDocumentId == doc.id
                                  ? null
                                  : () => _openDocumentPreview(item),
                              icon: _viewingDocumentId == doc.id
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.visibility_outlined),
                              label: Text(
                                strings.providerManageViewDocumentAction,
                              ),
                            ),
                          if (!item.isApproved && item.documentTypeId.isNotEmpty)
                            item.isRejected
                                ? FilledButton.icon(
                                    key: ValueKey(
                                      'provider_manage_upload_doc_${item.documentTypeId}',
                                    ),
                                    onPressed: isUploading
                                        ? null
                                        : () => _openDocumentUploadSheet(item),
                                    icon: isUploading
                                        ? SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: colorScheme.onPrimary,
                                            ),
                                          )
                                        : const Icon(Icons.upload_file_rounded),
                                    label: Text(
                                      strings.providerManageReuploadAction,
                                    ),
                                  )
                                : OutlinedButton.icon(
                                    key: ValueKey(
                                      'provider_manage_upload_doc_${item.documentTypeId}',
                                    ),
                                    onPressed: isUploading
                                        ? null
                                        : () => _openDocumentUploadSheet(item),
                                    icon: isUploading
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.upload_file_rounded),
                                    label: Text(
                                      item.isMissing
                                          ? strings.providerDocumentUploadAction
                                          : strings
                                                .providerManageReuploadAction,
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
        }),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _ProviderStatusCard extends StatelessWidget {
  const _ProviderStatusCard({
    required this.provider,
    required this.statusLabel,
  });

  final ProviderModel provider;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;

    final isDanger =
        provider.status == 'refused' ||
        provider.status == 'suspended' ||
        provider.status == 'blocked';
    final isActive = provider.status == 'active';

    final badgeBg = isDanger
        ? colorScheme.errorContainer
        : isActive
        ? colorScheme.primaryContainer
        : colorScheme.secondaryContainer;
    final badgeFg = isDanger
        ? colorScheme.onErrorContainer
        : isActive
        ? colorScheme.primary
        : colorScheme.onSecondaryContainer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(Dimens.radiusMd),
              ),
              child: Icon(
                Icons.storefront_rounded,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.businessName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    provider.businessDocument,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: dogmeColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                statusLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: badgeFg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderDocumentPreviewScreen extends StatelessWidget {
  const _ProviderDocumentPreviewScreen({
    required this.title,
    required this.file,
  });

  final String title;
  final ProviderDocumentFile file;

  bool get _isImage => file.mimeType.startsWith('image/');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: _isImage
            ? InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.memory(
                    file.bytes,
                    key: const ValueKey('provider_doc_preview_image'),
                    fit: BoxFit.contain,
                  ),
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.picture_as_pdf_outlined,
                        size: 56,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        file.filename,
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.providerManagePdfPreviewHint,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
