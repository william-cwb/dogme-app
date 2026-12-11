import '../../../../ui/core/themes/theme.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatarUrl,
    this.lang,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String? lang;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      lang: json['lang'] as String?,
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
  const LoginResponse({
    required this.token,
    required this.user,
    this.tenant,
  });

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
  const MeResponse({
    required this.user,
    this.tenant,
  });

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
