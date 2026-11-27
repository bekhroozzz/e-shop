// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthResponse _$AuthResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['isNewUser', 'refreshTokenExpire', 'token', 'user'],
    disallowNullValues: const [
      'isNewUser',
      'refreshTokenExpire',
      'token',
      'user',
      'success',
    ],
  );
  return AuthResponse(
    isNewUser: json['isNewUser'] as bool,
    refreshTokenExpire: AuthResponse._read_refreshTokenExpire(
      json['refreshTokenExpire'],
    ),
    token: json['token'] as String,
    user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
    success: json['success'] as bool?,
    additionalProperties:
        AuthResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthResponse._readExtras(
            AuthResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AuthResponseToJson(AuthResponse instance) =>
    <String, dynamic>{
      'isNewUser': instance.isNewUser,
      'refreshTokenExpire': ?AuthResponse._write_refreshTokenExpire(
        instance.refreshTokenExpire,
      ),
      'token': instance.token,
      'user': instance.user.toJson(),
      'success': ?instance.success,
    };
