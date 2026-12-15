import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/dimens.dart';

/// Tela dedicada para criar ou editar um local de atendimento do fornecedor.
class ProviderLocationFormScreen extends StatefulWidget {
  const ProviderLocationFormScreen({
    super.key,
    this.initialLocation,
  });

  final ProviderLocationModel? initialLocation;

  @override
  State<ProviderLocationFormScreen> createState() =>
      _ProviderLocationFormScreenState();
}

class _ProviderLocationFormScreenState
    extends State<ProviderLocationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _streetController;
  late final TextEditingController _numberController;
  late final TextEditingController _complementController;
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryController;

  late bool _isDefault;
  late bool _serviceAllDays;
  late bool _isActive;

  bool get _isEditing => widget.initialLocation != null;

  @override
  void initState() {
    super.initState();
    final loc = widget.initialLocation;
    _nameController = TextEditingController(text: loc?.name ?? '');
    _phoneController = TextEditingController(text: loc?.phone ?? '');
    _streetController = TextEditingController(text: loc?.street ?? '');
    _numberController = TextEditingController(text: loc?.number ?? '');
    _complementController = TextEditingController(text: loc?.complement ?? '');
    _neighborhoodController = TextEditingController(
      text: loc?.neighborhood ?? '',
    );
    _cityController = TextEditingController(text: loc?.city ?? '');
    _stateController = TextEditingController(text: loc?.state ?? '');
    _postalCodeController = TextEditingController(text: loc?.postalCode ?? '');
    _countryController = TextEditingController(text: loc?.country ?? 'MX');
    _isDefault = loc?.isDefault ?? false;
    _serviceAllDays = loc?.serviceAllDays ?? false;
    _isActive = loc?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _numberController.dispose();
    _complementController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    Navigator.of(context).pop(
      SaveProviderLocationRequest(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        status: _isActive ? 'active' : 'inactive',
        isDefault: _isDefault,
        serviceAllDays: _serviceAllDays,
        street: _streetController.text.trim(),
        number: _numberController.text.trim(),
        complement: _complementController.text.trim(),
        neighborhood: _neighborhoodController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        country: _countryController.text.trim(),
      ),
    );
  }

  String? _requiredValidator(String? value, AppStrings strings) {
    if (value == null || value.trim().isEmpty) {
      return strings.requiredFieldError;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? strings.providerLocationEditTitle
              : strings.providerLocationAddButton,
        ),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const ValueKey('location_name_field'),
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: strings.providerLocationNameLabel,
                            prefixIcon: const Icon(Icons.location_on_outlined),
                          ),
                          validator: (v) => _requiredValidator(v, strings),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const ValueKey('location_phone_field'),
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: strings.profilePhoneLabel,
                            hintText: strings.profilePhoneHint,
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const ValueKey('location_street_field'),
                          controller: _streetController,
                          decoration: InputDecoration(
                            labelText: strings.providerLocationStreetLabel,
                          ),
                          validator: (v) => _requiredValidator(v, strings),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                key: const ValueKey('location_number_field'),
                                controller: _numberController,
                                decoration: InputDecoration(
                                  labelText:
                                      strings.providerLocationNumberLabel,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                key: const ValueKey(
                                  'location_complement_field',
                                ),
                                controller: _complementController,
                                decoration: InputDecoration(
                                  labelText:
                                      strings.providerLocationComplementLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: const ValueKey('location_neighborhood_field'),
                          controller: _neighborhoodController,
                          decoration: InputDecoration(
                            labelText:
                                strings.providerLocationNeighborhoodLabel,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                key: const ValueKey('location_city_field'),
                                controller: _cityController,
                                decoration: InputDecoration(
                                  labelText: strings.providerLocationCityLabel,
                                ),
                                validator: (v) =>
                                    _requiredValidator(v, strings),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                key: const ValueKey('location_state_field'),
                                controller: _stateController,
                                decoration: InputDecoration(
                                  labelText: strings.providerLocationStateLabel,
                                ),
                                validator: (v) =>
                                    _requiredValidator(v, strings),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                key: const ValueKey(
                                  'location_postal_code_field',
                                ),
                                controller: _postalCodeController,
                                decoration: InputDecoration(
                                  labelText:
                                      strings.providerLocationPostalCodeLabel,
                                ),
                                validator: (v) =>
                                    _requiredValidator(v, strings),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                key: const ValueKey('location_country_field'),
                                controller: _countryController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: InputDecoration(
                                  labelText:
                                      strings.providerLocationCountryLabel,
                                ),
                                validator: (v) =>
                                    _requiredValidator(v, strings),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          key: const ValueKey('location_is_default_switch'),
                          contentPadding: EdgeInsets.zero,
                          value: _isDefault,
                          onChanged: (v) => setState(() => _isDefault = v),
                          title: Text(strings.providerLocationIsDefaultLabel),
                        ),
                        SwitchListTile.adaptive(
                          key: const ValueKey('location_all_days_switch'),
                          contentPadding: EdgeInsets.zero,
                          value: _serviceAllDays,
                          onChanged: (v) => setState(() => _serviceAllDays = v),
                          title: Text(strings.providerLocationAllDaysLabel),
                        ),
                        if (_isEditing)
                          SwitchListTile.adaptive(
                            key: const ValueKey('location_active_switch'),
                            contentPadding: EdgeInsets.zero,
                            value: _isActive,
                            onChanged: (v) => setState(() => _isActive = v),
                            title: Text(strings.providerMemberStatusActive),
                          ),
                        const SizedBox(height: 16),
                        FilledButton(
                          key: const ValueKey('location_save_button'),
                          onPressed: _submit,
                          child: Text(strings.profileSaveButton),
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
