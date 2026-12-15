import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../../utils/result.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/dimens.dart';
import '../view_models/provider_manage_viewmodel.dart';

/// Tela dedicada para editar os dados comerciais (cadastro) do fornecedor.
class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({
    super.key,
    required this.viewModel,
  });

  final ProviderManageViewModel viewModel;

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> {
  final _profileFormKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _businessDocumentController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hydrateProfileFields();
  }

  void _hydrateProfileFields() {
    final provider = widget.viewModel.provider;
    if (provider == null) return;
    _businessNameController.text = provider.businessName;
    _businessDocumentController.text = provider.businessDocument;
    _descriptionController.text = provider.description ?? '';
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessDocumentController.dispose();
    _descriptionController.dispose();
    super.dispose();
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
      _hydrateProfileFields();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.viewModel.updateProfile,
      ]),
      builder: (context, _) {
        final isSaving = widget.viewModel.updateProfile.running;
        final isOrganization =
            widget.viewModel.draftType == ProviderType.organization;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.providerManageTabProfile),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: dimens.edgeInsetsScreenSymmetric,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Dimens.maxFormWidth,
                  ),
                  child: Form(
                    key: _profileFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          strings.providerTypeLabel,
                          style: theme.textTheme.titleSmall,
                        ),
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
                                    widget.viewModel.setDraftType(
                                      selection.first,
                                    );
                                  }
                                },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          key: const ValueKey(
                            'provider_manage_business_name_field',
                          ),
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
                          key: const ValueKey(
                            'provider_manage_business_document_field',
                          ),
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
                          key: const ValueKey(
                            'provider_manage_description_field',
                          ),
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
                          key: const ValueKey(
                            'provider_manage_save_profile_button',
                          ),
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
