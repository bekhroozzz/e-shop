// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckResponse _$CheckResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['success'],
    disallowNullValues: const ['success'],
  );
  return CheckResponse(
    success: json['success'] as bool,
    credentialId: json['credentialId'] as String?,
    error: json['error'] as String?,
    additionalProperties:
        CheckResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CheckResponse._readExtras(
            CheckResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CheckResponseToJson(CheckResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'credentialId': ?instance.credentialId,
      'error': ?instance.error,
    };
