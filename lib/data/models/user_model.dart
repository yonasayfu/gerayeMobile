import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/module_access.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

class UserModel extends User {
  @JsonKey(fromJson: _staffFromJson, toJson: _staffToJson)
  final StaffModel? staffModel;

  const UserModel({
    required int id,
    required String name,
    required String email,
    String? profilePhotoPath,
    String? profilePhotoUrl,
    DateTime? emailVerifiedAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.staffModel,
    List<String> roles = const [],
    List<String> permissions = const [],
    List<ModuleAccess> modules = const [],
  }) : super(
          id: id,
          name: name,
          email: email,
          profilePhotoPath: profilePhotoPath,
          profilePhotoUrl: profilePhotoUrl,
          emailVerifiedAt: emailVerifiedAt,
          createdAt: createdAt,
          updatedAt: updatedAt,
          staff: staffModel,
          roles: roles,
          permissions: permissions,
          modules: modules,
        );

  static StaffModel? _staffFromJson(Map<String, dynamic>? json) {
    return json != null ? StaffModel.fromJson(json) : null;
  }

  static Map<String, dynamic>? _staffToJson(StaffModel? staff) {
    return staff?.toJson();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final emailVerifiedAt = json['email_verified_at'] ?? json['emailVerifiedAt'];
    final createdAt = json['created_at'] ?? json['createdAt'];
    final updatedAt = json['updated_at'] ?? json['updatedAt'];
    final modules = _parseModules(json['modules']);

    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profilePhotoPath: json['profile_photo_path'] as String?
          ?? json['profilePhotoPath'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?
          ?? json['profilePhotoUrl'] as String?,
      emailVerifiedAt: _nullableDateTime(emailVerifiedAt),
      createdAt: _requiredDateTime(createdAt),
      updatedAt: _requiredDateTime(updatedAt),
      staffModel: _staffFromJson(json['staff'] as Map<String, dynamic>?
          ?? json['staffModel'] as Map<String, dynamic>?),
      roles: _stringList(json['roles']),
      permissions: _stringList(json['permissions']),
      modules: modules,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profile_photo_path': profilePhotoPath,
      'profile_photo_url': profilePhotoUrl,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'roles': roles,
      'permissions': permissions,
      'modules': modules
          .map((module) => {
                'key': module.key,
                'label': module.label,
                'description': module.description,
                'access_level': module.accessLevel,
                'actions': module.actions,
              })
          .toList(),
      'staff': _staffToJson(staffModel),
    };
  }

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      profilePhotoPath: user.profilePhotoPath,
      profilePhotoUrl: user.profilePhotoUrl,
      emailVerifiedAt: user.emailVerifiedAt,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      staffModel: user.staff != null ? StaffModel.fromEntity(user.staff!) : null,
      roles: user.roles,
      permissions: user.permissions,
      modules: user.modules,
    );
  }

  static DateTime _requiredDateTime(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    if (value is DateTime) {
      return value;
    }
    return DateTime.now();
  }

  static DateTime? _nullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }

  static List<ModuleAccess> _parseModules(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map<String, dynamic>>()
          .map((module) => ModuleAccess(
                key: module['key']?.toString() ?? '',
                label: module['label']?.toString() ?? '',
                description: module['description']?.toString() ?? '',
                accessLevel: module['access_level']?.toString() ?? 'view',
                actions: module['actions'] is Map<String, dynamic>
                    ? (module['actions'] as Map<String, dynamic>).map<String, List<String>>(
                        (key, value) => MapEntry(
                          key,
                          value is List
                              ? value.map((item) => item.toString()).toList()
                              : [value.toString()],
                        ),
                      )
                    : const {},
              ))
          .toList();
    }
    return const [];
  }
}

@JsonSerializable()
class StaffModel extends Staff {
  const StaffModel({
    required super.id,
    required super.userId,
    super.position,
    super.department,
    super.hiredAt,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) => _$StaffModelFromJson(json);
  Map<String, dynamic> toJson() => _$StaffModelToJson(this);

  factory StaffModel.fromEntity(Staff staff) {
    return StaffModel(
      id: staff.id,
      userId: staff.userId,
      position: staff.position,
      department: staff.department,
      hiredAt: staff.hiredAt,
      isActive: staff.isActive,
      createdAt: staff.createdAt,
      updatedAt: staff.updatedAt,
    );
  }
}

class AuthResponse {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;
  final String tokenType;
  final int? expiresIn;
  final List<String> abilities;
  final List<ModuleAccess> modules;

  const AuthResponse({
    required this.accessToken,
    this.refreshToken,
    required this.user,
    this.tokenType = 'Bearer',
    this.expiresIn,
    this.abilities = const [],
    this.modules = const [],
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final modules = UserModel._parseModules(json['modules']);
    final abilities = UserModel._stringList(json['abilities']);
    final userMap = Map<String, dynamic>.from(
      (json['user'] as Map<String, dynamic>? ?? const {}),
    );
    if (modules.isNotEmpty) {
      userMap['modules'] = modules
          .map((module) => {
                'key': module.key,
                'label': module.label,
                'description': module.description,
                'access_level': module.accessLevel,
                'actions': module.actions,
              })
          .toList();
    }

    return AuthResponse(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String?,
      user: UserModel.fromJson(userMap),
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresIn: (json['expires_in'] as num?)?.toInt(),
      abilities: abilities,
      modules: modules,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'user': user.toJson(),
      'token_type': tokenType,
      'expires_in': expiresIn,
      'abilities': abilities,
      'modules': modules
          .map((module) => {
                'key': module.key,
                'label': module.label,
                'description': module.description,
                'access_level': module.accessLevel,
                'actions': module.actions,
              })
          .toList(),
    };
  }
}

@JsonSerializable()
class LoginRequest {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

@JsonSerializable()
class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;

  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) => _$RegisterRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}

@JsonSerializable()
class ForgotPasswordRequest {
  final String email;

  const ForgotPasswordRequest({required this.email});

  factory ForgotPasswordRequest.fromJson(Map<String, dynamic> json) => _$ForgotPasswordRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ForgotPasswordRequestToJson(this);
}

@JsonSerializable()
class ResetPasswordRequest {
  final String email;
  final String token;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequest({
    required this.email,
    required this.token,
    required this.password,
    required this.passwordConfirmation,
  });

  factory ResetPasswordRequest.fromJson(Map<String, dynamic> json) => _$ResetPasswordRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ResetPasswordRequestToJson(this);
}
