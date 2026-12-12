import 'package:flutter/foundation.dart';

import '../../../../data/repositories/pets/pet_repository.dart';
import '../../../../data/services/api/model/pet_models.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';

/// ViewModel do fluxo de convidar e gerenciar contas convidadas de um pet (padrão Compass App).
class PetInviteViewModel extends ChangeNotifier {
  PetInviteViewModel({
    required this._petRepository,
    required this.petId,
  }) {
    loadPet = Command0<PetModel>(_loadPet);
    loadGuests = Command0<List<PetGuestModel>>(_loadGuests);
    sendInvitation = Command1<PetInvitationModel, String>(_sendInvitation);
    removeGuest = Command1<void, String>(_removeGuest);
    _pet = _petRepository.findPetById(petId);
  }

  final PetRepository _petRepository;
  final String petId;

  late final Command0<PetModel> loadPet;
  late final Command0<List<PetGuestModel>> loadGuests;
  late final Command1<PetInvitationModel, String> sendInvitation;
  late final Command1<void, String> removeGuest;

  PetModel? _pet;
  List<PetGuestModel> _guests = const [];
  final List<PetInvitationModel> _sentInvitations = [];
  String? _removingGuestId;

  PetModel? get pet => _pet;
  bool get isOwner => _pet?.isOwner ?? false;
  List<PetGuestModel> get guests => List.unmodifiable(_guests);
  List<PetInvitationModel> get sentInvitations =>
      List.unmodifiable(_sentInvitations);
  String? get removingGuestId => _removingGuestId;

  Future<Result<PetModel>> _loadPet() async {
    final cached = _petRepository.findPetById(petId);
    if (cached != null) {
      _pet = cached;
      notifyListeners();
      return Result.ok(cached);
    }

    final result = await _petRepository.loadPet(petId);
    switch (result) {
      case Ok<PetModel>(:final value):
        _pet = value;
        notifyListeners();
        return Result.ok(value);
      case Error<PetModel>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<List<PetGuestModel>>> _loadGuests() async {
    final result = await _petRepository.loadPetGuests(petId);
    switch (result) {
      case Ok<List<PetGuestModel>>(:final value):
        _guests = value;
        notifyListeners();
        return Result.ok(guests);
      case Error<List<PetGuestModel>>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<PetInvitationModel>> _sendInvitation(String email) async {
    final result = await _petRepository.inviteToPet(
      petId: petId,
      email: email.trim(),
    );

    switch (result) {
      case Ok<PetInvitationModel>(:final value):
        _sentInvitations.removeWhere(
          (item) =>
              item.id == value.id ||
              item.email.toLowerCase() == value.email.toLowerCase(),
        );
        _sentInvitations.insert(0, value);
        notifyListeners();
        return Result.ok(value);
      case Error<PetInvitationModel>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<void>> _removeGuest(String userId) async {
    _removingGuestId = userId;
    notifyListeners();

    try {
      final result = await _petRepository.removePetGuest(
        petId: petId,
        userId: userId,
      );

      switch (result) {
        case Ok<void>():
          _guests = _guests.where((guest) => guest.id != userId).toList();
          notifyListeners();
          return const Result.ok(null);
        case Error<void>(:final error):
          return Result.error(error);
      }
    } finally {
      _removingGuestId = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    loadPet.dispose();
    loadGuests.dispose();
    sendInvitation.dispose();
    removeGuest.dispose();
    super.dispose();
  }
}
