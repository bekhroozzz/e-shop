// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_response2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseResponse2 _$BaseResponse2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['success', 'message'],
    disallowNullValues: const ['success', 'message'],
  );
  return BaseResponse2(
    success: json['success'] as bool,
    message: json['message'] as String,
    additionalProperties:
        BaseResponse2._extras(json, 'additionalProperties') == null
        ? const {}
        : BaseResponse2._readExtras(
            BaseResponse2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BaseResponse2ToJson(BaseResponse2 instance) =>
    <String, dynamic>{'success': instance.success, 'message': instance.message};
