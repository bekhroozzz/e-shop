// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'code_send_success_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CodeSendSuccessResponse _$CodeSendSuccessResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['success', 'timer'],
    disallowNullValues: const ['success', 'timer'],
  );
  return CodeSendSuccessResponse(
    success: json['success'] as bool,
    timer: CodeSendSuccessResponse._read_timer(json['timer']),
    email: json['email'] as String?,
    additionalProperties:
        CodeSendSuccessResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CodeSendSuccessResponse._readExtras(
            CodeSendSuccessResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CodeSendSuccessResponseToJson(
  CodeSendSuccessResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'timer': ?CodeSendSuccessResponse._write_timer(instance.timer),
  'email': ?instance.email,
};
