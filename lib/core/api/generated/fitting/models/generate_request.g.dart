// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generate_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GenerateRequest _$GenerateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['profileId', 'productCode'],
    disallowNullValues: const ['profileId', 'productCode'],
  );
  return GenerateRequest(
    profileId: json['profileId'] as String,
    productCode: json['productCode'] as String,
    additionalProperties:
        GenerateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : GenerateRequest._readExtras(
            GenerateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GenerateRequestToJson(GenerateRequest instance) =>
    <String, dynamic>{
      'profileId': instance.profileId,
      'productCode': instance.productCode,
    };
