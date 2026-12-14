import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/provider_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';

/// Tela dedicada para o fornecedor buscar e selecionar novos serviços do catálogo.
class ProviderAddServiceScreen extends StatefulWidget {
  const ProviderAddServiceScreen({
    super.key,
    required this.availableServices,
  });

  final List<CatalogServiceOption> availableServices;

  @override
  State<ProviderAddServiceScreen> createState() =>
      _ProviderAddServiceScreenState();
}

class _ProviderAddServiceScreenState extends State<ProviderAddServiceScreen> {
  final _searchController = TextEditingController();
  final Map<String, ServiceModality> _selected = {};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _modalityLabel(AppStrings strings, ServiceModality modality) {
    return switch (modality) {
      ServiceModality.atHome => strings.providerModalityAtHome,
      ServiceModality.onSite => strings.providerModalityOnSite,
      ServiceModality.remote => strings.providerModalityRemote,
    };
  }

  void _toggleService(String serviceId) {
    setState(() {
      if (_selected.containsKey(serviceId)) {
        _selected.remove(serviceId);
      } else {
        _selected[serviceId] = ServiceModality.atHome;
      }
    });
  }

  void _confirmSelection() {
    if (_selected.isEmpty) return;
    final requests = _selected.entries
        .map(
          (entry) => CreateProviderServiceRequest(
            catalogServiceId: entry.key,
            modality: entry.value,
          ),
        )
        .toList();
    Navigator.of(context).pop(requests);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dogmeColors = theme.extension<DogmeColors>() ?? DogmeColors.light;
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? widget.availableServices
        : widget.availableServices.where((service) {
            final nameMatch = service.name.toLowerCase().contains(query);
            final descMatch =
                service.description?.toLowerCase().contains(query) ?? false;
            return nameMatch || descMatch;
          }).toList();

    final selectedCount = _selected.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.providerManageAddServiceButton),
      ),
      floatingActionButton: selectedCount > 0
          ? FloatingActionButton.extended(
              key: const ValueKey('confirm_add_service_button'),
              onPressed: _confirmSelection,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                '${strings.providerManageAddServiceButton} ($selectedCount)',
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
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
                      TextField(
                        key: const ValueKey('add_service_search_field'),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: strings.providerServicesSearchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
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
                              strings.providerServicesSelectedCount(
                                selectedCount,
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: dimens.edgeInsetsScreenSymmetric,
                        child: Text(
                          strings.providerServicesSearchEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: dogmeColors.inkMuted,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        dimens.paddingScreenHorizontal,
                        4,
                        dimens.paddingScreenHorizontal,
                        96,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final service = filtered[index];
                        final isSelected = _selected.containsKey(service.id);
                        final modality =
                            _selected[service.id] ?? ServiceModality.atHome;
                        final requiredDocsCount = service.documentTypes
                            .where((d) => d.isRequired)
                            .length;

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: Dimens.maxFormWidth,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    Dimens.radiusMd,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.outlineVariant,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    CheckboxListTile(
                                      key: ValueKey(
                                        'add_service_option_${service.id}',
                                      ),
                                      value: isSelected,
                                      onChanged: (_) =>
                                          _toggleService(service.id),
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      title: Text(
                                        service.name,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (service.description != null) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              service.description!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: dogmeColors.inkMuted,
                                                  ),
                                            ),
                                          ],
                                          if (requiredDocsCount > 0) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              strings
                                                  .providerServiceDocsRequiredCount(
                                                    requiredDocsCount,
                                                  ),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: colorScheme.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          0,
                                          16,
                                          12,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              strings
                                                  .providerServiceModalityLabel,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: dogmeColors.inkMuted,
                                                  ),
                                            ),
                                            const SizedBox(height: 6),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              children: ServiceModality.values
                                                  .map((m) {
                                                    return ChoiceChip(
                                                      label: Text(
                                                        _modalityLabel(
                                                          strings,
                                                          m,
                                                        ),
                                                      ),
                                                      selected: modality == m,
                                                      onSelected: (_) =>
                                                          setState(() {
                                                            _selected[service
                                                                    .id] =
                                                                m;
                                                          }),
                                                    );
                                                  })
                                                  .toList(),
                                            ),
                                          ],
                                        ),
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
          ],
        ),
      ),
    );
  }
}
