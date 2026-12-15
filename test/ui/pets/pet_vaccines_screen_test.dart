import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/pets/vaccines/view_models/pet_vaccines_viewmodel.dart';
import 'package:dogme_app/ui/pets/vaccines/widgets/pet_vaccine_picker_screen.dart';
import 'package:dogme_app/ui/pets/vaccines/widgets/pet_vaccines_screen.dart';
import 'package:dogme_app/utils/result.dart';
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

  testWidgets(
    'PetVaccinePickerScreen exibe descrição, badge obrigatória, selecionado, vazio e limpa busca',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: const PetVaccinePickerScreen(
            selectedVaccineId: 'vac-1',
            catalogVaccines: [
              CatalogVaccineModel(
                id: 'vac-1',
                speciesId: 'sp-dog',
                code: 'RAB',
                name: 'Antirrábica',
                description: 'Proteção anual contra raiva.',
                validityDays: 365,
                isMandatoryDefault: true,
              ),
              CatalogVaccineModel(
                id: 'vac-2',
                speciesId: 'sp-dog',
                name: 'Gripe Canina',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Proteção anual contra raiva.'), findsOneWidget);
      expect(find.text('Obrigatória'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Busca sem resultados
      await tester.enterText(
        find.byKey(const ValueKey('pet_vaccine_picker_search_field')),
        'inexistente',
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);

      // Limpa a busca pelo botão X
      await tester.tap(
        find.byKey(const ValueKey('pet_vaccine_picker_clear_search')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Antirrábica'), findsOneWidget);
      expect(find.text('Gripe Canina'), findsOneWidget);
    },
  );

  testWidgets(
    'PetVaccinesScreen exibe estado de erro com retry e valida vacina obrigatória no formulário',
    (tester) async {
      final repo = _FailingVaccinesPetRepository();
      final viewModel = PetVaccinesViewModel(
        petRepository: repo,
        petId: 'pet-1',
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: PetVaccinesScreen(viewModel: viewModel),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Erro ao carregar vacinas.'), findsOneWidget);

      // Retry com sucesso
      repo.failVaccines = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      // Abre formulário e tenta salvar sem selecionar vacina
      await tester.tap(find.byKey(const ValueKey('pet_vaccines_add_fab')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(const ValueKey('pet_vaccine_save_button')),
      );
      await tester.tap(find.byKey(const ValueKey('pet_vaccine_save_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('pet_vaccine_save_button')), findsOneWidget);
    },
  );
}

class _FailingVaccinesPetRepository extends FakePetRepository {
  _FailingVaccinesPetRepository()
    : super(
        initialPets: const [
          PetModel(
            id: 'pet-1',
            name: 'Thor',
            breedId: 'br-golden',
            petSize: PetSize.large,
            sex: PetSex.male,
            isOwner: true,
          ),
        ],
      );

  bool failVaccines = true;

  @override
  Future<Result<List<PetVaccineModel>>> loadPetVaccines(String petId) async {
    if (failVaccines) {
      return const Result.error('Erro ao carregar vacinas.');
    }
    return super.loadPetVaccines(petId);
  }
}
