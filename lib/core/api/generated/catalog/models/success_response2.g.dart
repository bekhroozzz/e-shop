// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'success_response2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SuccessResponse2 _$SuccessResponse2FromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['success']);
  return SuccessResponse2(
    success: json['success'] as bool?,
    additionalProperties:
        SuccessResponse2._extras(json, 'additionalProperties') == null
        ? const {}
        : SuccessResponse2._readExtras(
            SuccessResponse2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SuccessResponse2ToJson(SuccessResponse2 instance) =>
    <String, dynamic>{'success': ?instance.success};
