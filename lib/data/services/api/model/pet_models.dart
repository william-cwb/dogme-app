import 'dart:typed_data';

/// Portes suportados pela API (`StorePetRequest::rules()['pet_size']`).
enum PetSize {
  verySmall('very_small'),
  small('small'),
  medium('medium'),
  large('large'),
  veryLarge('very_large');

  const PetSize(this.apiValue);

  final String apiValue;

  static PetSize? fromApi(String? value) {
    return switch (value) {
      'very_small' => PetSize.verySmall,
      'small' => PetSize.small,
      'medium' => PetSize.medium,
      'large' => PetSize.large,
      'very_large' => PetSize.veryLarge,
      _ => null,
    };
  }
}

/// Sexo suportado pela API (`StorePetRequest::rules()['sex']`).
enum PetSex {
  male('male'),
  female('female');

  const PetSex(this.apiValue);

  final String apiValue;

  static PetSex? fromApi(String? value) {
    return switch (value) {
      'male' => PetSex.male,
      'female' => PetSex.female,
      _ => null,
    };
  }
}

/// Espécie retornada por `GET /api/species`.
class SpeciesModel {
  const SpeciesModel({
    required this.id,
    required this.name,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final int sortOrder;

  factory SpeciesModel.fromJson(Map<String, dynamic> json) {
    return SpeciesModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Raça retornada por `GET /api/breeds`.
class BreedModel {
  const BreedModel({
    required this.id,
    required this.speciesId,
    required this.name,
    this.isPotentiallyDangerous = false,
  });

  final String id;
  final String speciesId;
  final String name;
  final bool isPotentiallyDangerous;

  factory BreedModel.fromJson(Map<String, dynamic> json) {
    return BreedModel(
      id: (json['id'] ?? '').toString(),
      speciesId: (json['species_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      isPotentiallyDangerous: json['is_potentially_dangerous'] == true,
    );
  }
}

/// Pet retornado por `PetResource`.
class PetModel {
  const PetModel({
    required this.id,
    required this.name,
    required this.breedId,
    required this.petSize,
    required this.sex,
    this.birthDate,
    this.isNeutered = false,
    this.weightKg,
    this.photoUrl,
    this.thumbnailUrl,
    this.allergies,
    this.medicalConditions,
    this.notes,
    this.isOwner = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String breedId;
  final PetSize petSize;
  final PetSex sex;
  final DateTime? birthDate;
  final bool isNeutered;
  final String? weightKg;
  final String? photoUrl;
  final String? thumbnailUrl;
  final String? allergies;
  final String? medicalConditions;
  final String? notes;
  final bool isOwner;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// URL preferencial para miniaturas/avatares, com cache-busting via `updatedAt`.
  String? get displayPhotoUrl => _withCacheBust(thumbnailUrl ?? photoUrl);

  /// URL em alta resolução, com cache-busting via `updatedAt`.
  String? get fullPhotoUrl => _withCacheBust(photoUrl ?? thumbnailUrl);

  String? _withCacheBust(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;
    final stamp = updatedAt?.millisecondsSinceEpoch;
    if (stamp == null) return rawUrl;
    final separator = rawUrl.contains('?') ? '&' : '?';
    return '$rawUrl${separator}v=$stamp';
  }

  factory PetModel.fromJson(Map<String, dynamic> json) {
    DateTime? tryParseDate(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      return null;
    }

    String? nullableString(dynamic raw) {
      if (raw == null) return null;
      final value = raw.toString().trim();
      return value.isEmpty ? null : value;
    }

    return PetModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      breedId: (json['breed_id'] ?? '').toString(),
      petSize: PetSize.fromApi(json['pet_size'] as String?) ?? PetSize.medium,
      sex: PetSex.fromApi(json['sex'] as String?) ?? PetSex.male,
      birthDate: tryParseDate(json['birth_date']),
      isNeutered: json['is_neutered'] == true,
      weightKg: nullableString(json['weight_kg']),
      photoUrl: nullableString(json['photo_url']),
      thumbnailUrl: nullableString(json['thumbnail_url']),
      allergies: nullableString(json['allergies']),
      medicalConditions: nullableString(json['medical_conditions']),
      notes: nullableString(json['notes']),
      isOwner: json['is_owner'] is bool ? json['is_owner'] as bool : true,
      createdAt: tryParseDate(json['created_at']),
      updatedAt: tryParseDate(json['updated_at']),
    );
  }
}

/// Payload enviado para `POST /api/pets`.
class CreatePetRequest {
  const CreatePetRequest({
    required this.name,
    required this.breedId,
    required this.petSize,
    required this.sex,
    this.birthDate,
    this.isNeutered = false,
    this.weightKg,
    this.allergies,
    this.medicalConditions,
    this.notes,
  });

  final String name;
  final String breedId;
  final PetSize petSize;
  final PetSex sex;
  final DateTime? birthDate;
  final bool isNeutered;
  final String? weightKg;
  final String? allergies;
  final String? medicalConditions;
  final String? notes;

  Map<String, dynamic> toJson() {
    String? formatIsoDate(DateTime? date) {
      if (date == null) return null;
      final year = date.year.toString().padLeft(4, '0');
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '$year-$month-$day';
    }

    String? clean(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return {
      'name': name.trim(),
      'breed_id': breedId,
      'pet_size': petSize.apiValue,
      'sex': sex.apiValue,
      'is_neutered': isNeutered,
      if (birthDate != null) 'birth_date': formatIsoDate(birthDate),
      if (clean(weightKg) != null) 'weight_kg': clean(weightKg),
      if (clean(allergies) != null) 'allergies': clean(allergies),
      if (clean(medicalConditions) != null)
        'medical_conditions': clean(medicalConditions),
      if (clean(notes) != null) 'notes': clean(notes),
    };
  }
}

/// Payload enviado para `PATCH /api/pets/{pet}`.
/// Campos opcionais vazios são enviados como `null` para permitir limpá-los.
class UpdatePetRequest {
  const UpdatePetRequest({
    required this.name,
    required this.breedId,
    required this.petSize,
    required this.sex,
    this.birthDate,
    this.isNeutered = false,
    this.weightKg,
    this.allergies,
    this.medicalConditions,
    this.notes,
  });

  final String name;
  final String breedId;
  final PetSize petSize;
  final PetSex sex;
  final DateTime? birthDate;
  final bool isNeutered;
  final String? weightKg;
  final String? allergies;
  final String? medicalConditions;
  final String? notes;

  Map<String, dynamic> toJson() {
    String? formatIsoDate(DateTime? date) {
      if (date == null) return null;
      final year = date.year.toString().padLeft(4, '0');
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '$year-$month-$day';
    }

    String? clean(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return {
      'name': name.trim(),
      'breed_id': breedId,
      'pet_size': petSize.apiValue,
      'sex': sex.apiValue,
      'is_neutered': isNeutered,
      'birth_date': formatIsoDate(birthDate),
      'weight_kg': clean(weightKg),
      'allergies': clean(allergies),
      'medical_conditions': clean(medicalConditions),
      'notes': clean(notes),
    };
  }
}

/// Arquivo de imagem selecionado para envio em `POST /api/pets/{pet}/upload-photo`.
class PetPhotoFile {
  const PetPhotoFile({
    required this.bytes,
    required this.filename,
    this.mimeType = 'image/jpeg',
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

/// Convite retornado por `POST /api/pets/{pet}/invitations` (`UserInvitationResource`).
class PetInvitationModel {
  const PetInvitationModel({
    required this.id,
    required this.email,
    required this.type,
    required this.accountType,
    required this.status,
    this.expiresAt,
    this.isExpired = false,
    this.isRevoked = false,
  });

  final String id;
  final String email;
  final String type;
  final String accountType;
  final String status;
  final DateTime? expiresAt;
  final bool isExpired;
  final bool isRevoked;

  factory PetInvitationModel.fromJson(Map<String, dynamic> json) {
    DateTime? tryParseDate(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      return null;
    }

    return PetInvitationModel(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      type: (json['type'] ?? 'pet').toString(),
      accountType: (json['account_type'] ?? 'guest').toString(),
      status: (json['status'] ?? 'pending').toString(),
      expiresAt: tryParseDate(json['expires_at']),
      isExpired: json['is_expired'] == true,
      isRevoked: json['is_revoked'] == true,
    );
  }
}

/// Usuário convidado vinculado ao pet (`GET /api/pets/{pet}/guests`).
class PetGuestModel {
  const PetGuestModel({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String email;
  final String? avatarUrl;

  factory PetGuestModel.fromJson(Map<String, dynamic> json) {
    final rawAvatar = json['avatar_url'];
    final avatar = rawAvatar is String && rawAvatar.trim().isNotEmpty
        ? rawAvatar.trim()
        : null;

    return PetGuestModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      avatarUrl: avatar,
    );
  }
}

/// Vacina do catálogo retornada por `GET /api/catalog-vaccines`.
class CatalogVaccineModel {
  const CatalogVaccineModel({
    required this.id,
    required this.name,
    this.speciesId,
    this.code,
    this.description,
    this.isMandatoryDefault = false,
    this.validityDays,
  });

  final String id;
  final String name;
  final String? speciesId;
  final String? code;
  final String? description;
  final bool isMandatoryDefault;
  final int? validityDays;

  factory CatalogVaccineModel.fromJson(Map<String, dynamic> json) {
    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    return CatalogVaccineModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      speciesId: clean(json['species_id']),
      code: clean(json['code']),
      description: clean(json['description']),
      isMandatoryDefault: json['is_mandatory_default'] == true,
      validityDays: (json['validity_days'] as num?)?.toInt(),
    );
  }
}

/// Registro de vacina aplicada ao pet (`PetVaccineResource`).
class PetVaccineModel {
  const PetVaccineModel({
    required this.id,
    required this.petId,
    required this.catalogVaccineId,
    this.appliedDate,
    this.nextDoseDate,
    this.batchNumber,
    this.notes,
    this.appliedByProviderName,
    this.appliedByName,
    this.catalogVaccine,
  });

  final String id;
  final String petId;
  final String catalogVaccineId;
  final DateTime? appliedDate;
  final DateTime? nextDoseDate;
  final String? batchNumber;
  final String? notes;
  final String? appliedByProviderName;
  final String? appliedByName;
  final CatalogVaccineModel? catalogVaccine;

  String get displayName => catalogVaccine?.name ?? catalogVaccineId;

  factory PetVaccineModel.fromJson(Map<String, dynamic> json) {
    DateTime? tryParseDate(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) {
        return DateTime.tryParse(raw.trim());
      }
      return null;
    }

    String? clean(dynamic raw) {
      if (raw is String && raw.trim().isNotEmpty) return raw.trim();
      return null;
    }

    final rawCatalog = json['catalog_vaccine'];

    return PetVaccineModel(
      id: (json['id'] ?? '').toString(),
      petId: (json['pet_id'] ?? '').toString(),
      catalogVaccineId: (json['catalog_vaccine_id'] ?? '').toString(),
      appliedDate: tryParseDate(json['applied_date']),
      nextDoseDate: tryParseDate(json['next_dose_date']),
      batchNumber: clean(json['batch_number']),
      notes: clean(json['notes']),
      appliedByProviderName: clean(json['applied_by_provider_name']),
      appliedByName: clean(json['applied_by_name']),
      catalogVaccine: rawCatalog is Map<String, dynamic>
          ? CatalogVaccineModel.fromJson(rawCatalog)
          : null,
    );
  }
}

/// Payload para criação de vacina do pet (`POST /api/pets/vaccines`).
class CreatePetVaccineRequest {
  const CreatePetVaccineRequest({
    required this.petId,
    required this.catalogVaccineId,
    this.appliedDate,
    this.nextDoseDate,
    this.batchNumber,
    this.notes,
    this.appliedByName,
  });

  final String petId;
  final String catalogVaccineId;
  final DateTime? appliedDate;
  final DateTime? nextDoseDate;
  final String? batchNumber;
  final String? notes;
  final String? appliedByName;

  Map<String, dynamic> toJson() {
    String? formatIsoDate(DateTime? date) {
      if (date == null) return null;
      final year = date.year.toString().padLeft(4, '0');
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');
      return '$year-$month-$day';
    }

    String? clean(String? value) {
      if (value == null) return null;
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return {
      'pet_id': petId,
      'catalog_vaccine_id': catalogVaccineId,
      'applied_date': formatIsoDate(appliedDate),
      'next_dose_date': formatIsoDate(nextDoseDate),
      'batch_number': clean(batchNumber),
      'notes': clean(notes),
      'applied_by_name': clean(appliedByName),
    };
  }
}
