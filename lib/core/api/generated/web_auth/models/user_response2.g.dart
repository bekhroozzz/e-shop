// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserResponse2 _$UserResponse2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'displayName'],
    disallowNullValues: const ['id', 'name', 'displayName'],
  );
  return UserResponse2(
    id: json['id'] as String,
    name: json['name'] as String,
    displayName: json['displayName'] as String,
    additionalProperties:
        UserResponse2._extras(json, 'additionalProperties') == null
        ? const {}
        : UserResponse2._readExtras(
            UserResponse2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserResponse2ToJson(UserResponse2 instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'displayName': instance.displayName,
    };
