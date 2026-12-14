import 'package:material_ui/material_ui.dart';

import '../../../../data/services/api/model/pet_models.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/themes/colors.dart';
import '../../../core/themes/dimens.dart';

/// Tela dedicada para buscar e selecionar uma vacina do catálogo e retornar à tela anterior.
class PetVaccinePickerScreen extends StatefulWidget {
  const PetVaccinePickerScreen({
    super.key,
    required this.catalogVaccines,
    this.selectedVaccineId,
  });

  final List<CatalogVaccineModel> catalogVaccines;
  final String? selectedVaccineId;

  @override
  State<PetVaccinePickerScreen> createState() => _PetVaccinePickerScreenState();
}

class _PetVaccinePickerScreenState extends State<PetVaccinePickerScreen> {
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
    final dimens = Dimens.of(context);
    final strings = AppStrings.of(context);

    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? widget.catalogVaccines
        : widget.catalogVaccines.where((vaccine) {
            final nameMatch = vaccine.name.toLowerCase().contains(
              normalizedQuery,
            );
            final codeMatch =
                vaccine.code?.toLowerCase().contains(normalizedQuery) ?? false;
            final descMatch =
                vaccine.description?.toLowerCase().contains(normalizedQuery) ??
                false;
            return nameMatch || codeMatch || descMatch;
          }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.petVaccinePickerTitle),
      ),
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
                  child: TextField(
                    key: const ValueKey('pet_vaccine_picker_search_field'),
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: strings.petVaccineSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              key: const ValueKey(
                                'pet_vaccine_picker_clear_search',
                              ),
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: dimens.edgeInsetsScreenSymmetric,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: dogmeColors.inkMuted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              strings.petVaccineSearchEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: dogmeColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: dimens.paddingScreenHorizontal,
                        vertical: 8,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final vaccine = filtered[index];
                        final isSelected =
                            vaccine.id == widget.selectedVaccineId;

                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: Dimens.maxFormWidth,
                            ),
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Dimens.radiusLg,
                                ),
                                side: BorderSide(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : dogmeColors.lineSubtle,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: InkWell(
                                key: ValueKey(
                                  'pet_vaccine_option_${vaccine.id}',
                                ),
                                onTap: () => Navigator.of(context).pop(vaccine),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? colorScheme.primary
                                              : colorScheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            Dimens.radiusMd,
                                          ),
                                        ),
                                        child: Icon(
                                          isSelected
                                              ? Icons.check_rounded
                                              : Icons.vaccines_outlined,
                                          size: 20,
                                          color: isSelected
                                              ? colorScheme.onPrimary
                                              : colorScheme.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              vaccine.name,
                                              style: theme.textTheme.titleSmall,
                                            ),
                                            if (vaccine.description != null &&
                                                vaccine
                                                    .description!
                                                    .isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                vaccine.description!,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color:
                                                          dogmeColors.inkMuted,
                                                    ),
                                              ),
                                            ],
                                            if (vaccine.isMandatoryDefault ||
                                                (vaccine.validityDays != null &&
                                                    vaccine.validityDays! >
                                                        0)) ...[
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 6,
                                                children: [
                                                  if (vaccine
                                                      .isMandatoryDefault)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: colorScheme
                                                            .primaryContainer,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              999,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        strings
                                                            .petVaccineMandatoryBadge,
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: colorScheme
                                                                  .primary,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                      ),
                                                    ),
                                                  if (vaccine.validityDays !=
                                                          null &&
                                                      vaccine.validityDays! > 0)
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: dogmeColors
                                                            .surfaceSubtle,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              999,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        strings
                                                            .petVaccineValidityLabel(
                                                              vaccine
                                                                  .validityDays!,
                                                            ),
                                                        style: theme
                                                            .textTheme
                                                            .labelSmall
                                                            ?.copyWith(
                                                              color: dogmeColors
                                                                  .inkMuted,
                                                            ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        color: dogmeColors.inkMuted,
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
            ),
          ],
        ),
      ),
    );
  }
}
