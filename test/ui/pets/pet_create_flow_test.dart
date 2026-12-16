import 'dart:convert';
import 'dart:typed_data';

import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/ui/pets/create/view_models/pet_create_viewmodel.dart';
import 'package:dogme_app/ui/pets/create/widgets/pet_create_screen.dart';
import 'package:dogme_app/utils/result.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_notification_repository.dart';
import '../../fakes/fake_pet_repository.dart';

class _FakeAuthRepository extends AuthRepository {
  @override
  bool get isAuthenticated => true;

  @override
  bool get isInitialized => true;

  @override
  UserModel? get currentUser => const UserModel(
    id: 'u1',
    name: 'Ana Pet',
    email: 'ana@dogme.pet',
    lang: 'pt_BR',
  );

  @override
  TenantModel? get currentTenant => const TenantModel(
    id: 't1',
    code: 'dogme',
    name: 'Dogme',
    isMain: true,
  );

  @override
  Future<void> loadSession() async {}

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) async => const Result.ok(null);

  @override
  Future<Result<void>> logout() async => const Result.ok(null);
}

Widget _buildTestApp({
  required FakePetRepository petRepository,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeController>(create: (_) => ThemeController()),
      ChangeNotifierProvider<LocaleController>(
        create: (_) => LocaleController(
          initialLocale: AppLocale.ptBr,
          readPreference: (_) async => '',
          writePreference: (_, _) {},
        ),
      ),
      ChangeNotifierProvider<UserRoleModeController>(
        create: (_) => UserRoleModeController(
          readPreference: (_) async => '',
          writePreference: (_, _) {},
        ),
      ),
      ChangeNotifierProvider<AuthRepository>(
        create: (_) => _FakeAuthRepository(),
      ),
      ChangeNotifierProvider<NotificationRepository>(
        create: (_) => FakeNotificationRepository(),
      ),
      ChangeNotifierProvider<PetRepository>.value(value: petRepository),
    ],
    child: const DogmeApp(),
  );
}

void main() {
  testWidgets(
    'fluxo completo de cadastro de pet valida etapa 1, envia payload e atualiza lista',
    (tester) async {
      final petRepository = FakePetRepository();

      await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
      await tester.pumpAndSettle();

      // Abre a aba Meus Pets (estado vazio)
      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('pets_empty_state')), findsOneWidget);

      // Inicia o fluxo de cadastro pelo CTA do estado vazio
      await tester.tap(find.byKey(const ValueKey('pets_empty_add_button')));
      await tester.pumpAndSettle();

      expect(find.text('Novo pet'), findsOneWidget);
      expect(find.text('Etapa 1 de 2'), findsOneWidget);

      // Tenta continuar sem preencher -> permanece na etapa 1 exibindo validações
      final continueButton = find.byKey(
        const ValueKey('pet_create_continue_button'),
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.text('Informe o nome do seu pet.'), findsOneWidget);
      expect(find.text('Selecione uma espécie.'), findsOneWidget);
      expect(find.text('Selecione uma raça.'), findsOneWidget);
      expect(find.text('Selecione o sexo.'), findsOneWidget);
      expect(find.text('Selecione o porte.'), findsOneWidget);

      // Preenche etapa 1: nome, espécie, raça (via bottom sheet), sexo e porte
      await tester.ensureVisible(find.byKey(const ValueKey('pet_name_field')));
      await tester.enterText(
        find.byKey(const ValueKey('pet_name_field')),
        'Luna',
      );
      await tester.ensureVisible(find.byKey(const ValueKey('pet_species_sp-dog')));
      await tester.tap(find.byKey(const ValueKey('pet_species_sp-dog')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('pet_breed_selector')));
      await tester.tap(find.byKey(const ValueKey('pet_breed_selector')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('pet_breed_search_field')),
        'Golden',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pet_breed_option_br-golden')));
      await tester.pumpAndSettle();

      expect(find.text('Golden Retriever'), findsOneWidget);

      await tester.ensureVisible(find.text('Fêmea'));
      await tester.tap(find.text('Fêmea'));
      await tester.pumpAndSettle();

      final sizeChip = find.byKey(const ValueKey('pet_size_large'));
      await tester.ensureVisible(sizeChip);
      await tester.tap(sizeChip);
      await tester.pumpAndSettle();

      // Avança para etapa 2
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.text('Etapa 2 de 2'), findsOneWidget);

      // Preenche dados opcionais de saúde
      await tester.tap(find.byKey(const ValueKey('pet_neutered_switch')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('pet_weight_field')),
        '24,5',
      );
      await tester.enterText(
        find.byKey(const ValueKey('pet_allergies_field')),
        'Frango',
      );

      // Submete o cadastro
      final submitButton = find.byKey(
        const ValueKey('pet_create_submit_button'),
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verifica payload enviado ao repositório
      final req = petRepository.lastCreateRequest;
      expect(req, isNotNull);
      expect(req!.name, 'Luna');
      expect(req.breedId, 'br-golden');
      expect(req.sex, PetSex.female);
      expect(req.petSize, PetSize.large);
      expect(req.isNeutered, isTrue);
      expect(req.weightKg, '24.5');
      expect(req.allergies, 'Frango');

      // Retornou para Meus Pets exibindo o novo card
      expect(find.byKey(const ValueKey('pet_card_pet-1')), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('24.5 kg'), findsOneWidget);
    },
  );

  testWidgets('exibe banner de erro quando a API falha ao cadastrar o pet', (
    tester,
  ) async {
    final petRepository = FakePetRepository(
      createError: 'Não foi possível salvar o pet.',
    );

    await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pets_empty_add_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('pet_name_field')),
      'Thor',
    );
    final dogChip = find.byKey(const ValueKey('pet_species_sp-dog'));
    await tester.ensureVisible(dogChip);
    await tester.tap(dogChip);
    await tester.pumpAndSettle();

    final breedSelector = find.byKey(const ValueKey('pet_breed_selector'));
    await tester.ensureVisible(breedSelector);
    await tester.tap(breedSelector);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('pet_breed_option_br-poodle')));
    await tester.pumpAndSettle();

    final maleOption = find.text('Macho');
    await tester.ensureVisible(maleOption);
    await tester.tap(maleOption);
    await tester.pumpAndSettle();

    final sizeChip = find.byKey(const ValueKey('pet_size_small'));
    await tester.ensureVisible(sizeChip);
    await tester.tap(sizeChip);
    await tester.pumpAndSettle();

    final continueButton = find.byKey(
      const ValueKey('pet_create_continue_button'),
    );
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    final submitButton = find.byKey(
      const ValueKey('pet_create_submit_button'),
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('pet_create_error_banner')),
      findsOneWidget,
    );
    expect(find.text('Não foi possível salvar o pet.'), findsOneWidget);
    expect(petRepository.pets, isEmpty);
  });

  testWidgets(
    'permite editar pet existente a partir da lista e salva alterações',
    (tester) async {
      final petRepository = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-existing',
            name: 'Max',
            breedId: 'br-poodle',
            petSize: PetSize.small,
            sex: PetSex.male,
            isNeutered: false,
            weightKg: '6.2',
            allergies: 'Pólen',
          ),
        ],
      );

      await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('pet_card_pet-existing')), findsOneWidget);
      expect(find.byKey(const ValueKey('pets_add_fab')), findsOneWidget);

      // Abre edição pelo botão de editar do card
      await tester.tap(
        find.byKey(const ValueKey('pet_edit_button_pet-existing')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Editar pet'), findsOneWidget);
      expect(find.text('Poodle'), findsOneWidget);

      // Altera nome e porte
      await tester.enterText(
        find.byKey(const ValueKey('pet_name_field')),
        'Maximus',
      );
      final mediumChip = find.byKey(const ValueKey('pet_size_medium'));
      await tester.ensureVisible(mediumChip);
      await tester.tap(mediumChip);
      await tester.pumpAndSettle();

      final continueButton = find.byKey(
        const ValueKey('pet_create_continue_button'),
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      // Marca como castrado e atualiza peso
      await tester.tap(find.byKey(const ValueKey('pet_neutered_switch')));
      await tester.enterText(
        find.byKey(const ValueKey('pet_weight_field')),
        '7.0',
      );

      final submitButton = find.byKey(
        const ValueKey('pet_create_submit_button'),
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(petRepository.lastUpdatedPetId, 'pet-existing');
      expect(petRepository.lastUpdateRequest?.name, 'Maximus');
      expect(petRepository.lastUpdateRequest?.petSize, PetSize.medium);
      expect(petRepository.lastUpdateRequest?.isNeutered, isTrue);
      expect(petRepository.lastUpdateRequest?.weightKg, '7.0');

      // Retornou para a lista com dados atualizados
      expect(find.text('Maximus'), findsOneWidget);
      expect(find.text('7.0 kg'), findsOneWidget);
    },
  );

  testWidgets('permite selecionar foto do pet e realiza upload ao salvar', (
    tester,
  ) async {
    // PNG válido 1x1 transparente para renderização segura no Image.memory
    final samplePngBytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
    final petRepository = FakePetRepository(
      initialPets: const [
        PetModel(
          id: 'pet-photo-1',
          name: 'Bela',
          breedId: 'br-golden',
          petSize: PetSize.large,
          sex: PetSex.female,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pt', 'BR'),
        theme: AppTheme.lightTheme(),
        home: PetCreateScreen(
          viewModel: PetCreateViewModel(
            petRepository: petRepository,
            petId: 'pet-photo-1',
          ),
          photoPicker: (_) async => PetPhotoFile(
            bytes: samplePngBytes,
            filename: 'bela.png',
            mimeType: 'image/png',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Abre sheet de origem da foto e escolhe galeria
    await tester.tap(find.byKey(const ValueKey('pet_photo_picker_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('pet_photo_gallery_option')));
    await tester.pumpAndSettle();

    // Preview local exibido
    expect(
      find.byKey(const ValueKey('pet_photo_local_preview')),
      findsOneWidget,
    );

    // Avança para etapa 2 e salva
    final continueButton = find.byKey(
      const ValueKey('pet_create_continue_button'),
    );
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    final submitButton = find.byKey(
      const ValueKey('pet_create_submit_button'),
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(petRepository.lastUpdatedPetId, 'pet-photo-1');
    expect(petRepository.lastUploadedPhotoPetId, 'pet-photo-1');
    expect(petRepository.lastUploadedPhoto?.filename, 'bela.png');
    expect(petRepository.lastUploadedPhoto?.mimeType, 'image/png');
  });

  testWidgets('usa CupertinoDatePicker no iOS e DatePickerDialog no Android', (
    tester,
  ) async {
    Future<void> pumpForPlatform(TargetPlatform platform) async {
      final repo = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-date',
            name: 'Bob',
            breedId: 'br-poodle',
            petSize: PetSize.small,
            sex: PetSex.male,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(platform),
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme().copyWith(platform: platform),
          home: PetCreateScreen(
            viewModel: PetCreateViewModel(
              petRepository: repo,
              petId: 'pet-date',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final continueButton = find.byKey(
        const ValueKey('pet_create_continue_button'),
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pet_birth_date_field')));
      await tester.pumpAndSettle();
    }

    // iOS -> CupertinoDatePicker em modal popup
    await pumpForPlatform(TargetPlatform.iOS);
    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    expect(find.byType(DatePickerDialog), findsNothing);

    await tester.tap(find.byKey(const ValueKey('pet_ios_date_picker_done')));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoDatePicker), findsNothing);

    // Android -> DatePickerDialog Material
    await pumpForPlatform(TargetPlatform.android);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.byType(CupertinoDatePicker), findsNothing);
  });

  testWidgets(
    'PetCreateScreen trata erro de inicialização em edição, erro de espécies, foto grande/exceção/limpar e voltar etapa',
    (tester) async {
      // 1) Erro de inicialização em modo edição (pet inexistente)
      final emptyRepo = FakePetRepository();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: PetCreateScreen(
            viewModel: PetCreateViewModel(
              petRepository: emptyRepo,
              petId: 'nao-existe',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pet não encontrado.'), findsOneWidget);
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      // 2) Erro ao carregar espécies (_InlineErrorCard) + foto > 5MB + exceção + câmera + limpar + voltar etapa
      final failingSpeciesRepo = _FailingSpeciesPetRepository();
      var photoMode = 'too_large';
      final samplePngBytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
      );

      final createViewModel = PetCreateViewModel(
        petRepository: failingSpeciesRepo,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme(),
          home: PetCreateScreen(
            viewModel: createViewModel,
            photoPicker: (_) async {
              if (photoMode == 'too_large') {
                return PetPhotoFile(
                  bytes: Uint8List(6 * 1024 * 1024),
                  filename: 'grande.jpg',
                  mimeType: 'image/jpeg',
                );
              }
              if (photoMode == 'throw') {
                throw Exception('falha camera');
              }
              return PetPhotoFile(
                bytes: Uint8List.fromList(samplePngBytes),
                filename: 'ok.png',
                mimeType: 'image/png',
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dispara loadSpecies para exibir _InlineErrorCard -> retry
      await createViewModel.loadSpecies.execute();
      await tester.pumpAndSettle();
      expect(find.text('Erro ao carregar espécies.'), findsOneWidget);
      failingSpeciesRepo.failSpecies = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      // Foto grande demais
      await tester.tap(find.byKey(const ValueKey('pet_photo_action_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_photo_camera_option')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pet_photo_error_text')), findsOneWidget);

      // Exceção ao escolher foto
      photoMode = 'throw';
      await tester.tap(find.byKey(const ValueKey('pet_photo_action_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_photo_gallery_option')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pet_photo_error_text')), findsOneWidget);

      // Seleciona foto válida e depois limpa seleção
      photoMode = 'ok';
      await tester.tap(find.byKey(const ValueKey('pet_photo_action_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_photo_gallery_option')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pet_photo_action_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_photo_clear_option')));
      await tester.pumpAndSettle();

      // Preenche etapa 1, avança para etapa 2 e volta para etapa 1
      await tester.enterText(find.byKey(const ValueKey('pet_name_field')), 'Rex');
      await tester.ensureVisible(find.byKey(const ValueKey('pet_species_sp-dog')));
      await tester.tap(find.byKey(const ValueKey('pet_species_sp-dog')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('pet_breed_selector')));
      await tester.tap(find.byKey(const ValueKey('pet_breed_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_breed_option_br-golden')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Macho'));
      await tester.tap(find.text('Macho'));
      await tester.ensureVisible(find.byKey(const ValueKey('pet_size_large')));
      await tester.tap(find.byKey(const ValueKey('pet_size_large')));
      await tester.ensureVisible(
        find.byKey(const ValueKey('pet_create_continue_button')),
      );
      await tester.tap(find.byKey(const ValueKey('pet_create_continue_button')));
      await tester.pumpAndSettle();

      // Volta para etapa 1
      await tester.ensureVisible(
        find.byKey(const ValueKey('pet_create_back_button')),
      );
      await tester.tap(find.byKey(const ValueKey('pet_create_back_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pet_name_field')), findsOneWidget);
    },
  );
}

class _FailingSpeciesPetRepository extends FakePetRepository {
  bool failSpecies = true;

  @override
  List<SpeciesModel> get species => failSpecies ? const [] : super.species;

  @override
  Future<Result<List<SpeciesModel>>> loadSpecies({
    bool forceRefresh = false,
  }) async {
    if (failSpecies) return const Result.error('Erro ao carregar espécies.');
    return super.loadSpecies(forceRefresh: forceRefresh);
  }
}
