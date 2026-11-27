// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'success_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SuccessUserResponse _$SuccessUserResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user'],
    disallowNullValues: const ['success', 'user'],
  );
  return SuccessUserResponse(
    success: json['success'] as bool?,
    user: UserResponse.fromJson(json['user'] as Map<String, dynamic>),
    additionalProperties:
        SuccessUserResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SuccessUserResponse._readExtras(
            SuccessUserResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SuccessUserResponseToJson(
  SuccessUserResponse instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'user': instance.user.toJson(),
};
