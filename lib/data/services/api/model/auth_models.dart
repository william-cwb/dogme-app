import 'dart:typed_data';

import '../../../../ui/core/themes/theme.dart';
import 'provider_models.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.thumbnailUrl,
    this.lang,
    this.role = 'user',
    this.provider,
    this.emailVerifiedAt,
    this.isEmailVerified = true,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? thumbnailUrl;
  final String? lang;
  final String role;
  final ProviderModel? provider;
  final DateTime? emailVerifiedAt;
  final bool isEmailVerified;

  bool get isMaster => role == 'master';
  bool get isStandardUser => role == 'user';
  bool get canBecomeProvider => isStandardUser && provider == null;
  bool get canUseProviderMode => provider != null;

  /// Somente o dono (`provider.userId == user.id`) pode gerenciar cadastro, serviços, documentos, locais e equipe.
  bool get canManageProvider => provider != null && provider!.userId == id;

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    String? thumbnailUrl,
    String? lang,
    String? role,
    ProviderModel? provider,
    DateTime? emailVerifiedAt,
    bool? isEmailVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      lang: lang ?? this.lang,
      role: role ?? this.role,
      provider: provider ?? this.provider,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawProvider = json['provider'];
    final provider = rawProvider is Map<String, dynamic>
        ? ProviderModel.fromJson(rawProvider)
        : null;
    final hasEmailVerifiedKey = json.containsKey('email_verified_at');
    final rawEmailVerifiedAt = json['email_verified_at'] as String?;
    final emailVerifiedAt =
        rawEmailVerifiedAt != null && rawEmailVerifiedAt.isNotEmpty
        ? DateTime.tryParse(rawEmailVerifiedAt)
        : null;

    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      lang: json['lang'] as String?,
      role: (json['role'] as String?)?.trim().isNotEmpty == true
          ? (json['role'] as String).trim()
          : 'user',
      provider: provider,
      emailVerifiedAt: emailVerifiedAt,
      isEmailVerified: hasEmailVerifiedKey ? emailVerifiedAt != null : true,
    );
  }
}

class TenantModel {
  const TenantModel({
    required this.id,
    required this.code,
    required this.name,
    required this.isMain,
    this.networkMode,
    this.sharedScope,
    this.colors,
  });

  final String id;
  final String code;
  final String name;
  final bool isMain;
  final String? networkMode;
  final String? sharedScope;
  final TenantColorOverrides? colors;

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    final rawColors = json['colors'];
    return TenantModel(
      id: json['id'] as String? ?? '',
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isMain: json['is_main'] as bool? ?? false,
      networkMode: json['network_mode'] as String?,
      sharedScope: json['shared_scope'] as String?,
      colors: rawColors is Map<String, dynamic>
          ? TenantColorOverrides.fromJson(rawColors)
          : null,
    );
  }
}

class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.tenantId,
  });

  final String email;
  final String password;
  final String? tenantId;

  Map<String, dynamic> toJson() {
    return {
      'email': email.trim().toLowerCase(),
      'password': password,
      if (tenantId != null && tenantId!.isNotEmpty) 'tenant_id': tenantId,
    };
  }
}

class LoginResponse {
  const LoginResponse({required this.token, required this.user, this.tenant});

  final String token;
  final UserModel user;
  final TenantModel? tenant;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final rawUser = json['data'];
    final rawTenant = json['tenant'];
    return LoginResponse(
      token: json['token'] as String? ?? '',
      user: UserModel.fromJson(
        rawUser is Map<String, dynamic> ? rawUser : const {},
      ),
      tenant: rawTenant is Map<String, dynamic>
          ? TenantModel.fromJson(rawTenant)
          : null,
    );
  }
}

class MeResponse {
  const MeResponse({required this.user, this.tenant});

  final UserModel user;
  final TenantModel? tenant;

  factory MeResponse.fromJson(Map<String, dynamic> json) {
    final rawUser = json['data'];
    final rawTenant = json['tenant'];
    return MeResponse(
      user: UserModel.fromJson(
        rawUser is Map<String, dynamic> ? rawUser : const {},
      ),
      tenant: rawTenant is Map<String, dynamic>
          ? TenantModel.fromJson(rawTenant)
          : null,
    );
  }
}

class RegisterRequest {
  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.phone,
    this.tenantCode,
    this.tenantId,
  });

  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String? phone;
  final String? tenantCode;
  final String? tenantId;

  Map<String, dynamic> toJson() {
    final trimmedPhone = phone?.trim() ?? '';
    final trimmedTenantCode = tenantCode?.trim() ?? '';

    return {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      if (trimmedPhone.isNotEmpty) 'phone': trimmedPhone,
      if (trimmedTenantCode.isNotEmpty) 'tenant_code': trimmedTenantCode,
      if (tenantId != null && tenantId!.isNotEmpty) 'tenant_id': tenantId,
    };
  }
}

class UpdateProfileRequest {
  const UpdateProfileRequest({
    required this.name,
    this.phone,
    this.avatarBytes,
    this.avatarFilename,
    this.avatarMimeType,
    this.removeAvatar = false,
  });

  final String name;
  final String? phone;
  final Uint8List? avatarBytes;
  final String? avatarFilename;
  final String? avatarMimeType;
  final bool removeAvatar;

  bool get hasAvatarFile =>
      avatarBytes != null &&
      avatarBytes!.isNotEmpty &&
      avatarFilename != null &&
      avatarFilename!.isNotEmpty;
}
