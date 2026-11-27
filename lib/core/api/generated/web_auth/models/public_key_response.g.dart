// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_key_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicKeyResponse _$PublicKeyResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'rp',
      'user',
      'authenticatorSelection',
      'pubKeyCredParams',
      'challenge',
      'attestation',
      'extensions',
      'timeout',
      'excludeCredentials',
    ],
    disallowNullValues: const [
      'rp',
      'user',
      'authenticatorSelection',
      'pubKeyCredParams',
      'challenge',
      'attestation',
      'extensions',
      'timeout',
      'excludeCredentials',
    ],
  );
  return PublicKeyResponse(
    rp: RpResponse.fromJson(json['rp'] as Map<String, dynamic>),
    user: UserResponse2.fromJson(json['user'] as Map<String, dynamic>),
    authenticatorSelection: AuthenticatorSelectionResponse.fromJson(
      json['authenticatorSelection'] as Map<String, dynamic>,
    ),
    pubKeyCredParams: (json['pubKeyCredParams'] as List<dynamic>)
        .map((e) => PubKeyCredParamResponse.fromJson(e as Map<String, dynamic>))
        .toList(),
    challenge: json['challenge'] as String,
    attestation: json['attestation'] as String,
    extensions: ExtensionsResponse.fromJson(
      json['extensions'] as Map<String, dynamic>,
    ),
    timeout: PublicKeyResponse._read_timeout(json['timeout']),
    excludeCredentials: (json['excludeCredentials'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        PublicKeyResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PublicKeyResponse._readExtras(
            PublicKeyResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PublicKeyResponseToJson(
  PublicKeyResponse instance,
) => <String, dynamic>{
  'rp': instance.rp.toJson(),
  'user': instance.user.toJson(),
  'authenticatorSelection': instance.authenticatorSelection.toJson(),
  'pubKeyCredParams': instance.pubKeyCredParams.map((e) => e.toJson()).toList(),
  'challenge': instance.challenge,
  'attestation': instance.attestation,
  'extensions': instance.extensions.toJson(),
  'timeout': ?PublicKeyResponse._write_timeout(instance.timeout),
  'excludeCredentials': instance.excludeCredentials,
};
