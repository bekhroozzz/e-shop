// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckRequest _$CheckRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['challenge', 'response'],
    disallowNullValues: const ['challenge', 'response', 'platform'],
  );
  return CheckRequest(
    challenge: json['challenge'] as String,
    response: CheckResponseData.fromJson(
      json['response'] as Map<String, dynamic>,
    ),
    platform: json['platform'] as String?,
    additionalProperties:
        CheckRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : CheckRequest._readExtras(
            CheckRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CheckRequestToJson(CheckRequest instance) =>
    <String, dynamic>{
      'challenge': instance.challenge,
      'response': instance.response.toJson(),
      'platform': ?instance.platform,
    };
