import 'package:dogme_app/data/repositories/auth/auth_repository.dart';
import 'package:dogme_app/data/repositories/notifications/notification_repository.dart';
import 'package:dogme_app/data/repositories/pets/pet_repository.dart';
import 'package:dogme_app/data/services/api/model/auth_models.dart';
import 'package:dogme_app/data/services/api/model/pet_models.dart';
import 'package:dogme_app/main.dart';
import 'package:dogme_app/ui/core/localization/locale_controller.dart';
import 'package:dogme_app/ui/core/role/user_role_mode_controller.dart';
import 'package:dogme_app/ui/core/themes/theme_controller.dart';
import 'package:dogme_app/utils/result.dart';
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

Widget _buildTestApp({required FakePetRepository petRepository}) {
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
    'navega pelo card do pet, valida e-mail, envia convite e lista convites enviados',
    (tester) async {
      final petRepository = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-1',
            name: 'Luna',
            breedId: 'br-golden',
            petSize: PetSize.large,
            sex: PetSex.female,
          ),
        ],
      );

      await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
      await tester.pumpAndSettle();

      // Abre a aba Meus Pets e toca no botão de convidar do card
      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pet_invite_button_pet-1')));
      await tester.pumpAndSettle();

      expect(find.text('Convidar para o pet'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);

      // Tenta enviar vazio -> validação obrigatória
      await tester.tap(find.byKey(const ValueKey('pet_invite_send_button')));
      await tester.pumpAndSettle();
      expect(find.text('Informe seu e-mail.'), findsOneWidget);

      // Tenta enviar e-mail inválido -> validação de formato
      await tester.enterText(
        find.byKey(const ValueKey('pet_invite_email_field')),
        'invalido',
      );
      await tester.tap(find.byKey(const ValueKey('pet_invite_send_button')));
      await tester.pumpAndSettle();
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(petRepository.lastInvitedEmail, isNull);

      // Envia e-mail válido -> chama repositório e exibe na lista de convites enviados
      await tester.enterText(
        find.byKey(const ValueKey('pet_invite_email_field')),
        'carlos@dogme.pet',
      );
      await tester.tap(find.byKey(const ValueKey('pet_invite_send_button')));
      await tester.pumpAndSettle();

      expect(petRepository.lastInvitedPetId, 'pet-1');
      expect(petRepository.lastInvitedEmail, 'carlos@dogme.pet');
      expect(
        find.byKey(const ValueKey('pet_sent_invitation_inv-1')),
        findsOneWidget,
      );
      expect(find.text('carlos@dogme.pet'), findsOneWidget);
      expect(find.text('Pendente'), findsOneWidget);
    },
  );

  testWidgets('exibe banner de erro quando a API rejeita o convite do pet', (
    tester,
  ) async {
    final petRepository = FakePetRepository(
      initialPets: const [
        PetModel(
          id: 'pet-2',
          name: 'Thor',
          breedId: 'br-poodle',
          petSize: PetSize.small,
          sex: PetSex.male,
        ),
      ],
      inviteError: 'Apenas o tutor principal pode convidar contas.',
    );

    await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pet_invite_button_pet-2')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('pet_invite_email_field')),
      'maria@dogme.pet',
    );
    await tester.tap(find.byKey(const ValueKey('pet_invite_send_button')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('pet_invite_error_banner')),
      findsOneWidget,
    );
    expect(
      find.text('Apenas o tutor principal pode convidar contas.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'owner visualiza contas convidadas e remove um usuário após confirmação',
    (tester) async {
      final petRepository = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-1',
            name: 'Luna',
            breedId: 'br-golden',
            petSize: PetSize.large,
            sex: PetSex.female,
            isOwner: true,
          ),
        ],
        guestsByPet: const {
          'pet-1': [
            PetGuestModel(
              id: 'guest-1',
              name: 'Bruno Cuidador',
              email: 'bruno@dogme.pet',
            ),
            PetGuestModel(
              id: 'guest-2',
              name: 'Clara Família',
              email: 'clara@dogme.pet',
            ),
          ],
        },
      );

      await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('pet_invite_button_pet-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('pet_guest_tile_guest-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('pet_guest_tile_guest-2')), findsOneWidget);

      // Toca em remover no guest-1 -> abre diálogo de confirmação
      final removeButton = find.byKey(
        const ValueKey('pet_guest_remove_button_guest-1'),
      );
      await tester.ensureVisible(removeButton);
      await tester.tap(removeButton);
      await tester.pumpAndSettle();

      expect(find.text('Remover conta convidada'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('pet_guest_remove_confirm_button')),
      );
      await tester.pumpAndSettle();

      expect(petRepository.lastRemovedGuestPetId, 'pet-1');
      expect(petRepository.lastRemovedGuestUserId, 'guest-1');
      expect(find.byKey(const ValueKey('pet_guest_tile_guest-1')), findsNothing);
      expect(find.byKey(const ValueKey('pet_guest_tile_guest-2')), findsOneWidget);
    },
  );

  testWidgets(
    'usuário convidado vê badge Convidado e não vê ações de owner na lista de pets',
    (tester) async {
      final petRepository = FakePetRepository(
        initialPets: const [
          PetModel(
            id: 'pet-shared',
            name: 'Bolt',
            breedId: 'br-poodle',
            petSize: PetSize.medium,
            sex: PetSex.male,
            isOwner: false,
          ),
        ],
      );

      await tester.pumpWidget(_buildTestApp(petRepository: petRepository));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('nav_tab_pets')));
      await tester.pumpAndSettle();

      expect(find.text('Bolt'), findsOneWidget);
      expect(find.text('Convidado'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pet_invite_button_pet-shared')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('pet_edit_button_pet-shared')),
        findsNothing,
      );
    },
  );
}
