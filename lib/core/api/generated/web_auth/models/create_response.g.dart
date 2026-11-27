// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateResponse _$CreateResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['publicKey'],
    disallowNullValues: const ['publicKey'],
  );
  return CreateResponse(
    publicKey: PublicKeyResponse.fromJson(
      json['publicKey'] as Map<String, dynamic>,
    ),
    additionalProperties:
        CreateResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CreateResponse._readExtras(
            CreateResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CreateResponseToJson(CreateResponse instance) =>
    <String, dynamic>{'publicKey': instance.publicKey.toJson()};
