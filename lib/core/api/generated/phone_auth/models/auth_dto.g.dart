// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AuthDTO _$AuthDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['phone'],
    disallowNullValues: const ['phone', 'duplicateByEmail', 'token'],
  );
  return AuthDTO(
    phone: json['phone'] as String,
    duplicateByEmail: json['duplicateByEmail'] as bool?,
    token: json['token'] as String?,
    additionalProperties: AuthDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : AuthDTO._readExtras(AuthDTO._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$AuthDTOToJson(AuthDTO instance) => <String, dynamic>{
  'phone': instance.phone,
  'duplicateByEmail': ?instance.duplicateByEmail,
  'token': ?instance.token,
};
