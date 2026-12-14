import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/pets/vaccines/view_models/pet_vaccines_viewmodel.dart';
import 'package:dogme_app/ui/pets/vaccines/widgets/pet_vaccines_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_pet_repository.dart';

void main() {
  testWidgets(
    'navega para tela de seleção de vacina, filtra, seleciona data no iOS sem erro de constraints, salva e remove',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        final pet = PetModel(
          id: 'pet-1',
          name: 'Thor',
          breedId: 'br-golden',
          petSize: PetSize.large,
          sex: PetSex.male,
          isOwner: true,
        );
        final repo = FakePetRepository(initialPets: [pet]);
        final viewModel = PetVaccinesViewModel(
          petRepository: repo,
          petId: pet.id,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            home: PetVaccinesScreen(viewModel: viewModel),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('pet_vaccines_empty_state')),
          findsOneWidget,
        );

        // Abre a tela de registro de vacina
        await tester.tap(find.byKey(const ValueKey('pet_vaccines_add_fab')));
        await tester.pumpAndSettle();

        // Toca no seletor de vacina -> navega para PetVaccinePickerScreen
        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_selector_field')),
        );
        await tester.pumpAndSettle();

        // Filtra na tela de seleção e escolhe Polivalente V10
        await tester.enterText(
          find.byKey(const ValueKey('pet_vaccine_picker_search_field')),
          'V10',
        );
        await tester.pumpAndSettle();
        expect(find.text('Antirrábica'), findsNothing);
        expect(find.text('Polivalente V10'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_option_vac-v10')),
        );
        await tester.pumpAndSettle();

        // De volta à tela anterior com a vacina selecionada
        expect(find.text('Polivalente V10'), findsOneWidget);

        // Abre o seletor de data no iOS (CupertinoDatePicker) e confirma sem erro de layout
        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_applied_date_field')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('pet_vaccine_ios_date_picker_sheet')),
          findsOneWidget,
        );
        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_ios_date_picker_done')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('pet_vaccine_batch_field')),
          'LOTE-99',
        );
        await tester.enterText(
          find.byKey(const ValueKey('pet_vaccine_applied_by_field')),
          'Dra. Clara',
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('pet_vaccine_save_button')),
        );
        await tester.tap(find.byKey(const ValueKey('pet_vaccine_save_button')));
        await tester.pumpAndSettle();

        // Voltou para a carteira de vacinas com o item criado
        expect(find.text('Polivalente V10'), findsOneWidget);
        expect(find.text('LOTE-99'), findsOneWidget);
        expect(find.text('Dra. Clara'), findsOneWidget);

        // Remove a vacina com confirmação
        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_delete_pv-1')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('pet_vaccine_confirm_delete_button')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('pet_vaccines_empty_state')),
          findsOneWidget,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
}
