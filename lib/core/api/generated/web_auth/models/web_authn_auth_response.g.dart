// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'web_authn_auth_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WebAuthnAuthResponse _$WebAuthnAuthResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'credentialId',
      'isNewUser',
      'refreshTokenExpire',
      'token',
      'user',
    ],
    disallowNullValues: const [
      'credentialId',
      'isNewUser',
      'refreshTokenExpire',
      'token',
      'user',
      'success',
    ],
  );
  return WebAuthnAuthResponse(
    credentialId: json['credentialId'] as String,
    isNewUser: json['isNewUser'] as bool,
    refreshTokenExpire: WebAuthnAuthResponse._read_refreshTokenExpire(
      json['refreshTokenExpire'],
    ),
    token: json['token'] as String,
    user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
    success: json['success'] as bool?,
    additionalProperties:
        WebAuthnAuthResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : WebAuthnAuthResponse._readExtras(
            WebAuthnAuthResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$WebAuthnAuthResponseToJson(
  WebAuthnAuthResponse instance,
) => <String, dynamic>{
  'credentialId': instance.credentialId,
  'isNewUser': instance.isNewUser,
  'refreshTokenExpire': ?WebAuthnAuthResponse._write_refreshTokenExpire(
    instance.refreshTokenExpire,
  ),
  'token': instance.token,
  'user': instance.user.toJson(),
  'success': ?instance.success,
};
