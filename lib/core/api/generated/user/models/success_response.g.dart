// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'success_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SuccessResponse _$SuccessResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['success']);
  return SuccessResponse(
    success: json['success'] as bool?,
    additionalProperties:
        SuccessResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SuccessResponse._readExtras(
            SuccessResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SuccessResponseToJson(SuccessResponse instance) =>
    <String, dynamic>{'success': ?instance.success};
