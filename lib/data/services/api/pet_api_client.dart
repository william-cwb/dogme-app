import '../../../utils/result.dart';
import 'base_api_client.dart';
import 'model/pet_models.dart';

/// Cliente HTTP de pets, espécies e raças conectado aos endpoints da API Dogme.
class PetApiClient extends BaseApiClient {
  PetApiClient({
    super.baseUrl,
    super.clientFactory,
    super.localeProvider,
  });

  Future<Result<List<PetModel>>> fetchUserPets(String token, String userId) {
    return requestJson<List<PetModel>>(
      method: 'GET',
      path: '/users/$userId/pets',
      token: token,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list.whereType<Map<String, dynamic>>().map(PetModel.fromJson).toList(),
        );
      },
    );
  }

  Future<Result<List<SpeciesModel>>> fetchSpecies({String? token}) {
    return requestJson<List<SpeciesModel>>(
      method: 'GET',
      path: '/species',
      token: token,
      queryParameters: {'locale': currentLocale},
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(SpeciesModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<List<BreedModel>>> fetchBreeds({
    required String speciesId,
    String? search,
    String? token,
  }) {
    final params = <String, String>{
      'species_id': speciesId,
      'locale': currentLocale,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    return requestJson<List<BreedModel>>(
      method: 'GET',
      path: '/breeds',
      token: token,
      queryParameters: params,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(BreedModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<BreedModel>> fetchBreedById(String breedId, {String? token}) {
    return requestJson<BreedModel>(
      method: 'GET',
      path: '/breeds/$breedId',
      token: token,
      queryParameters: {'locale': currentLocale},
      onSuccess: (body, _) {
        final payload = unwrapResourceMap(body);
        if (payload == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(BreedModel.fromJson(payload));
      },
    );
  }

  Future<Result<PetModel>> fetchPet(String token, String petId) {
    return requestJson<PetModel>(
      method: 'GET',
      path: '/pets/$petId',
      token: token,
      onSuccess: (body, _) {
        final payload = unwrapResourceMap(body);
        if (payload == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(PetModel.fromJson(payload));
      },
    );
  }

  Future<Result<PetModel>> createPet(String token, CreatePetRequest payload) {
    return requestJson<PetModel>(
      method: 'POST',
      path: '/pets',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(PetModel.fromJson(data));
      },
    );
  }

  Future<Result<PetModel>> updatePet(
    String token,
    String petId,
    UpdatePetRequest payload,
  ) {
    return requestJson<PetModel>(
      method: 'PATCH',
      path: '/pets/$petId',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(PetModel.fromJson(data));
      },
    );
  }

  Future<Result<PetModel>> uploadPetPhoto(
    String token,
    String petId,
    PetPhotoFile photo,
  ) {
    return postMultipartFile<PetModel>(
      path: '/pets/$petId/upload-photo',
      fieldName: 'photo',
      bytes: photo.bytes,
      filename: photo.filename,
      mimeType: photo.mimeType,
      token: token,
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(PetModel.fromJson(data));
      },
    );
  }

  Future<Result<PetInvitationModel>> inviteToPet(
    String token, {
    required String petId,
    required String email,
  }) {
    return requestJson<PetInvitationModel>(
      method: 'POST',
      path: '/pets/$petId/invitations',
      token: token,
      body: {'email': email.trim()},
      onSuccess: (body, _) {
        final decoded = tryDecodeMap(body);
        final rawInvitation = decoded?['invitation'];
        if (rawInvitation is Map<String, dynamic>) {
          return Result.ok(PetInvitationModel.fromJson(rawInvitation));
        }
        if (decoded != null && decoded.containsKey('email')) {
          return Result.ok(PetInvitationModel.fromJson(decoded));
        }
        return const Result.error('Respuesta inválida del servidor.');
      },
    );
  }

  Future<Result<List<PetGuestModel>>> fetchPetGuests(
    String token,
    String petId,
  ) {
    return requestJson<List<PetGuestModel>>(
      method: 'GET',
      path: '/pets/$petId/guests',
      token: token,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(PetGuestModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<void>> removePetGuest(
    String token, {
    required String petId,
    required String userId,
  }) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/pets/$petId/guests/$userId',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }

  Future<Result<List<CatalogVaccineModel>>> fetchCatalogVaccines(
    String token, {
    String? speciesId,
  }) {
    final params = <String, String>{
      'paginate': 'false',
      'filter[is_active]': '1',
      'locale': currentLocale,
      if (speciesId != null && speciesId.isNotEmpty)
        'filter[species_id]': speciesId,
    };

    return requestJson<List<CatalogVaccineModel>>(
      method: 'GET',
      path: '/catalog-vaccines',
      token: token,
      queryParameters: params,
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(CatalogVaccineModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<List<PetVaccineModel>>> fetchPetVaccines(
    String token,
    String petId,
  ) {
    return requestJson<List<PetVaccineModel>>(
      method: 'GET',
      path: '/pets/$petId/vaccines',
      token: token,
      queryParameters: const {
        'paginate': 'false',
        'sort': '-applied_date',
      },
      onSuccess: (body, _) {
        final list = tryDecodeList(body);
        if (list == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(
          list
              .whereType<Map<String, dynamic>>()
              .map(PetVaccineModel.fromJson)
              .toList(),
        );
      },
    );
  }

  Future<Result<PetVaccineModel>> createPetVaccine(
    String token,
    CreatePetVaccineRequest payload,
  ) {
    return requestJson<PetVaccineModel>(
      method: 'POST',
      path: '/pets/vaccines',
      token: token,
      body: payload.toJson(),
      onSuccess: (body, _) {
        final data = unwrapResourceMap(body);
        if (data == null) {
          return const Result.error('Respuesta inválida del servidor.');
        }
        return Result.ok(PetVaccineModel.fromJson(data));
      },
    );
  }

  Future<Result<void>> deletePetVaccine(String token, String vaccineId) {
    return requestJson<void>(
      method: 'DELETE',
      path: '/pets/vaccines/$vaccineId',
      token: token,
      onSuccess: (_, _) => const Result.ok(null),
    );
  }
}
