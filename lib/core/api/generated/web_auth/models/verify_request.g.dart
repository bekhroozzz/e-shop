// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyRequest _$VerifyRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['challenge', 'response'],
    disallowNullValues: const ['challenge', 'response'],
  );
  return VerifyRequest(
    challenge: json['challenge'] as String,
    response: VerifyResponseData.fromJson(
      json['response'] as Map<String, dynamic>,
    ),
    additionalProperties:
        VerifyRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : VerifyRequest._readExtras(
            VerifyRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$VerifyRequestToJson(VerifyRequest instance) =>
    <String, dynamic>{
      'challenge': instance.challenge,
      'response': instance.response.toJson(),
    };
