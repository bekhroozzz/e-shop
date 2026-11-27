// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credential_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CredentialResponse _$CredentialResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'platform', 'credentialId', 'createdAt'],
    disallowNullValues: const ['id', 'platform', 'credentialId', 'createdAt'],
  );
  return CredentialResponse(
    id: CredentialResponse._read_id(json['id']),
    platform: json['platform'] as String,
    credentialId: json['credentialId'] as String,
    createdAt: CredentialResponse._read_createdAt(json['createdAt']),
    lastUsedAt: CredentialResponse._read_lastUsedAt(json['lastUsedAt']),
    additionalProperties:
        CredentialResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CredentialResponse._readExtras(
            CredentialResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CredentialResponseToJson(CredentialResponse instance) =>
    <String, dynamic>{
      'id': ?CredentialResponse._write_id(instance.id),
      'platform': instance.platform,
      'credentialId': instance.credentialId,
      'createdAt': ?CredentialResponse._write_createdAt(instance.createdAt),
      'lastUsedAt': ?CredentialResponse._write_lastUsedAt(instance.lastUsedAt),
    };
