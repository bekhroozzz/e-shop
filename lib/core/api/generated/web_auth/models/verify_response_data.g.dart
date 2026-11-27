// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_response_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyResponseData _$VerifyResponseDataFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'rawId',
      'clientDataJSON',
      'authenticatorData',
      'signature',
    ],
    disallowNullValues: const [
      'rawId',
      'clientDataJSON',
      'authenticatorData',
      'signature',
    ],
  );
  return VerifyResponseData(
    rawId: json['rawId'] as String,
    clientDataJSON: json['clientDataJSON'] as String,
    authenticatorData: json['authenticatorData'] as String,
    signature: json['signature'] as String,
    userHandle: json['userHandle'] as String?,
    additionalProperties:
        VerifyResponseData._extras(json, 'additionalProperties') == null
        ? const {}
        : VerifyResponseData._readExtras(
            VerifyResponseData._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$VerifyResponseDataToJson(VerifyResponseData instance) =>
    <String, dynamic>{
      'rawId': instance.rawId,
      'clientDataJSON': instance.clientDataJSON,
      'authenticatorData': instance.authenticatorData,
      'signature': instance.signature,
      'userHandle': ?instance.userHandle,
    };
