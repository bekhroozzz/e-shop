// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_response_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckResponseData _$CheckResponseDataFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['rawId', 'clientDataJSON', 'attestationObject'],
    disallowNullValues: const [
      'rawId',
      'clientDataJSON',
      'attestationObject',
      'transports',
    ],
  );
  return CheckResponseData(
    rawId: json['rawId'] as String,
    clientDataJSON: json['clientDataJSON'] as String,
    attestationObject: json['attestationObject'] as String,
    transports: (json['transports'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties:
        CheckResponseData._extras(json, 'additionalProperties') == null
        ? const {}
        : CheckResponseData._readExtras(
            CheckResponseData._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CheckResponseDataToJson(CheckResponseData instance) =>
    <String, dynamic>{
      'rawId': instance.rawId,
      'clientDataJSON': instance.clientDataJSON,
      'attestationObject': instance.attestationObject,
      'transports': ?instance.transports,
    };
