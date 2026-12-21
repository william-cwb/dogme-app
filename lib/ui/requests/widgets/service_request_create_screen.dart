import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/api/model/service_request_models.dart';
import '../../../utils/result.dart';
import '../../core/localization/app_strings.dart';
import '../../core/themes/colors.dart';
import '../../core/themes/dimens.dart';
import '../view_models/service_request_create_viewmodel.dart';

/// Tela de criação de solicitação de serviço (busca direta, publicação e urgência).
class ServiceRequestCreateScreen extends StatefulWidget {
  const ServiceRequestCreateScreen({super.key, required this.viewModel});

  final ServiceRequestCreateViewModel viewModel;

  @override
  State<ServiceRequestCreateScreen> createState() =>
      _ServiceRequestCreateScreenState();
}

class _ServiceRequestCreateScreenState
    extends State<ServiceRequestCreateScreen> {
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(widget.viewModel.loadInitial.execute);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    widget.viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final current = widget.viewModel.scheduledAt ?? now.add(const Duration(days: 1));
    final initial = current.isBefore(now) ? now : current;

    if (Platform.isIOS) {
      var temp = initial;
      await showCupertinoModalPopup<void>(
        context: context,
        builder: (context) => Container(
          height: 280,
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CupertinoButton(
                    onPressed: () {
                      widget.viewModel.setScheduledAt(
                        DateTime(
                          temp.year,
                          temp.month,
                          temp.day,
                          initial.hour,
                          initial.minute,
                        ),
                      );
                      Navigator.of(context).pop();
                    },
                    child: Text(AppStrings.of(context).confirmButton),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  minimumDate: DateTime(now.year, now.month, now.day),
                  maximumDate: now.add(const Duration(days: 180)),
                  initialDateTime: initial,
                  onDateTimeChanged: (dt) => temp = dt,
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 180)),
      initialDate: initial,
    );
    if (picked != null && mounted) {
      widget.viewModel.setScheduledAt(
        DateTime(
          picked.year,
          picked.month,
          picked.day,
          initial.hour,
          initial.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final current =
        widget.viewModel.scheduledAt ??
        DateTime.now().add(const Duration(days: 1));

    if (Platform.isIOS) {
      var temp = current;
      await showCupertinoModalPopup<void>(
        context: context,
        builder: (context) => Container(
          height: 280,
          color: Theme.of(context).colorScheme.surface,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(AppStrings.of(context).cancelButton),
                    ),
                    CupertinoButton(
                      key: const ValueKey('request_ios_time_confirm_button'),
                      onPressed: () {
                        widget.viewModel.setScheduledAt(
                          DateTime(
                            current.year,
                            current.month,
                            current.day,
                            temp.hour,
                            temp.minute,
                          ),
                        );
                        Navigator.of(context).pop();
                      },
                      child: Text(AppStrings.of(context).confirmButton),
                    ),
                  ],
                ),
                Expanded(
                  child: CupertinoDatePicker(
                    key: const ValueKey('request_ios_time_picker'),
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    initialDateTime: current,
                    onDateTimeChanged: (dt) => temp = dt,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked != null && mounted) {
      widget.viewModel.setScheduledAt(
        DateTime(
          current.year,
          current.month,
          current.day,
          picked.hour,
          picked.minute,
        ),
      );
    }
  }

  Future<void> _openNewAddressSheet() async {
    final created = await showModalBottomSheet<CreateUserAddressRequest>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _AddAddressSheet(),
    );
    if (created == null || !mounted) return;

    await widget.viewModel.addAddress.execute(created);
    if (!mounted) return;
    final res = widget.viewModel.addAddress.result;
    widget.viewModel.addAddress.clearResult();
    if (res case Error(:final error)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  Future<void> _handleSubmit() async {
    await widget.viewModel.submit.execute();
    if (!mounted) return;
    final res = widget.viewModel.submit.result;
    widget.viewModel.submit.clearResult();
    switch (res) {
      case Ok():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.of(context).serviceRequestCreatedMessage),
          ),
        );
        if (context.canPop()) {
          context.pop();
        }
      case Error(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      case null:
        break;
    }
  }

  String _modalityLabel(AppStrings strings, ServiceRequestModality modality) {
    return switch (modality) {
      ServiceRequestModality.atHome => strings.providerModalityAtHome,
      ServiceRequestModality.onSite => strings.providerModalityOnSite,
      ServiceRequestModality.remote => strings.providerModalityRemote,
      ServiceRequestModality.either => strings.serviceRequestModalityEither,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);
    final vm = widget.viewModel;

    return Scaffold(
      appBar: AppBar(title: Text(strings.serviceRequestCreateTitle)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            vm,
            vm.loadInitial,
            vm.submit,
            vm.addAddress,
          ]),
          builder: (context, _) {
            if (vm.loadInitial.running) {
              return const Center(child: CircularProgressIndicator());
            }

            final scheduledAt = vm.scheduledAt;
            final formattedDate = scheduledAt != null
                ? '${scheduledAt.day.toString().padLeft(2, '0')}/${scheduledAt.month.toString().padLeft(2, '0')}/${scheduledAt.year}'
                : strings.serviceRequestDateLabel;
            final formattedTime = scheduledAt != null
                ? '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}'
                : strings.serviceRequestTimeLabel;

            return SingleChildScrollView(
              padding: dimens.edgeInsetsScreenSymmetric,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Dimens.maxFormWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cabeçalho do fornecedor na busca direta
                      if (vm.isDirect && vm.provider != null) ...[
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: colorScheme.primaryContainer,
                              child: Icon(
                                Icons.storefront_rounded,
                                color: colorScheme.primary,
                              ),
                            ),
                            title: Text(vm.provider!.publicDisplayName),
                            subtitle: Text(strings.serviceRequestModeDirect),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Interruptor de urgência ("Preciso para hoje")
                      Card(
                        child: SwitchListTile(
                          key: const ValueKey('request_urgent_switch'),
                          secondary: Icon(
                            Icons.bolt_rounded,
                            color: vm.isUrgent
                                ? colorScheme.error
                                : dogmeColors.inkMuted,
                          ),
                          title: Text(strings.serviceRequestUrgentSwitchTitle),
                          subtitle: Text(
                            vm.isUrgent
                                ? strings.serviceRequestUrgentSwitchSubtitle
                                : strings.serviceRequestScheduledSwitchSubtitle,
                          ),
                          value: vm.isUrgent,
                          onChanged: vm.setUrgent,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Seleção de 1 único pet
                      Text(
                        strings.serviceRequestPetSection,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.serviceRequestSinglePetHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: dogmeColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (vm.pets.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              strings.serviceRequestNoPetsHint,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final pet in vm.pets)
                              ChoiceChip(
                                key: ValueKey('request_pet_chip_${pet.id}'),
                                avatar: const Icon(Icons.pets_rounded, size: 16),
                                label: Text(pet.name),
                                selected: vm.selectedPetId == pet.id,
                                onSelected: (_) => vm.selectPet(pet.id),
                              ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      // Seleção de serviço
                      Text(
                        strings.serviceRequestServiceSection,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      if (vm.isDirect)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final opt in vm.directServiceOptions)
                              ChoiceChip(
                                key: ValueKey(
                                  'request_service_chip_${opt.catalogServiceId}',
                                ),
                                label: Text(opt.name),
                                selected:
                                    vm.selectedCatalogServiceId ==
                                    opt.catalogServiceId,
                                onSelected: (_) => vm.selectCatalogService(
                                  opt.catalogServiceId,
                                ),
                              ),
                          ],
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final srv in vm.availableCatalogServices)
                              ChoiceChip(
                                key: ValueKey(
                                  'request_service_chip_${srv.id}',
                                ),
                                label: Text(srv.name),
                                selected: vm.selectedCatalogServiceId == srv.id,
                                onSelected: (_) =>
                                    vm.selectCatalogService(srv.id),
                              ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      // Modalidade:
                      // - Em publicação e urgência: em domicílio, no local ou qualquer uma das duas
                      // - Na busca direta: somente quando o serviço tiver mais de uma modalidade
                      if (!vm.isDirect) ...[
                        Text(
                          strings.serviceRequestModalitySection,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final mod in const [
                              ServiceRequestModality.atHome,
                              ServiceRequestModality.onSite,
                              ServiceRequestModality.either,
                            ])
                              ChoiceChip(
                                key: ValueKey(
                                  'request_modality_chip_${mod.apiValue}',
                                ),
                                label: Text(_modalityLabel(strings, mod)),
                                selected: vm.selectedModality == mod,
                                onSelected: (_) => vm.selectModality(mod),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ] else if (vm.showDirectModalityChoice) ...[
                        Text(
                          strings.serviceRequestModalitySection,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final mod
                                in vm.directModalitiesForSelectedService)
                              ChoiceChip(
                                key: ValueKey(
                                  'request_modality_chip_${mod.apiValue}',
                                ),
                                label: Text(
                                  _modalityLabel(
                                    strings,
                                    ServiceRequestModality.fromServiceModality(
                                      mod,
                                    ),
                                  ),
                                ),
                                selected:
                                    vm.selectedModality ==
                                    ServiceRequestModality.fromServiceModality(
                                      mod,
                                    ),
                                onSelected: (_) => vm.selectModality(
                                  ServiceRequestModality.fromServiceModality(
                                    mod,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Dia e hora (oculto na urgência)
                      if (vm.requiresSchedule) ...[
                        Text(
                          strings.serviceRequestDateTimeSection,
                          key: const ValueKey('request_schedule_section'),
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('request_date_button'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 46),
                                ),
                                onPressed: _pickDate,
                                icon: const Icon(Icons.calendar_today_rounded),
                                label: Text(formattedDate),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('request_time_button'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 46),
                                ),
                                onPressed: _pickTime,
                                icon: const Icon(Icons.access_time_rounded),
                                label: Text(formattedTime),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        Container(
                          key: const ValueKey('request_urgent_no_schedule_hint'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(
                              Dimens.radiusMd,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                size: 18,
                                color: colorScheme.error,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  strings.serviceRequestUrgentNoScheduleHint,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Endereço (quando a modalidade incluir atendimento em domicílio)
                      if (vm.requiresAddress) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                strings.serviceRequestAddressSection,
                                key: const ValueKey('request_address_section'),
                                style: theme.textTheme.labelLarge,
                              ),
                            ),
                            TextButton.icon(
                              key: const ValueKey('request_add_address_button'),
                              onPressed: vm.addAddress.running
                                  ? null
                                  : _openNewAddressSheet,
                              icon: const Icon(Icons.add_location_alt_outlined),
                              label: Text(
                                strings.serviceRequestAddAddressButton,
                              ),
                            ),
                          ],
                        ),
                        if (vm.addresses.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Text(
                                strings.serviceRequestNoAddressesHint,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: dogmeColors.inkMuted,
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              for (final addr in vm.addresses)
                                Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    key: ValueKey(
                                      'request_address_tile_${addr.id}',
                                    ),
                                    leading: Icon(
                                      vm.selectedAddressId == addr.id
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      color: vm.selectedAddressId == addr.id
                                          ? colorScheme.primary
                                          : dogmeColors.inkMuted,
                                    ),
                                    title: Text(addr.name),
                                    subtitle: Text(addr.formattedLine),
                                    onTap: () => vm.selectAddress(addr.id),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 16),
                      ],

                      // Descrição redigida pelo dono
                      Text(
                        strings.serviceRequestDescriptionSection,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        key: const ValueKey('request_description_field'),
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 2000,
                        onChanged: vm.setDescription,
                        decoration: InputDecoration(
                          hintText: strings.serviceRequestDescriptionHint,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botão Enviar
                      FilledButton(
                        key: const ValueKey('request_submit_button'),
                        onPressed: vm.canSubmit && !vm.submit.running
                            ? _handleSubmit
                            : null,
                        child: vm.submit.running
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(strings.serviceRequestSubmitButton),
                      ),
                      const SizedBox(height: 24),
                    ],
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

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _neighborhoodCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'BR');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _streetCtrl.dispose();
    _numberCtrl.dispose();
    _neighborhoodCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _postalCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      CreateUserAddressRequest(
        name: _nameCtrl.text,
        street: _streetCtrl.text,
        number: _numberCtrl.text,
        neighborhood: _neighborhoodCtrl.text,
        city: _cityCtrl.text,
        state: _stateCtrl.text,
        postalCode: _postalCtrl.text,
        country: _countryCtrl.text,
        isDefault: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.serviceRequestAddAddressButton,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('addr_name_field'),
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: strings.providerLocationNameLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? strings.fieldRequired
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  key: const ValueKey('addr_street_field'),
                  controller: _streetCtrl,
                  decoration: InputDecoration(
                    labelText: strings.providerLocationStreetLabel,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? strings.fieldRequired
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('addr_number_field'),
                        controller: _numberCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationNumberLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: const ValueKey('addr_neighborhood_field'),
                        controller: _neighborhoodCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationNeighborhoodLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        key: const ValueKey('addr_city_field'),
                        controller: _cityCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationCityLabel,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? strings.fieldRequired
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('addr_state_field'),
                        controller: _stateCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationStateLabel,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? strings.fieldRequired
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('addr_postal_field'),
                        controller: _postalCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationPostalCodeLabel,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? strings.fieldRequired
                            : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        key: const ValueKey('addr_country_field'),
                        controller: _countryCtrl,
                        decoration: InputDecoration(
                          labelText: strings.providerLocationCountryLabel,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? strings.fieldRequired
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  key: const ValueKey('addr_save_button'),
                  onPressed: _save,
                  child: Text(strings.saveButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
