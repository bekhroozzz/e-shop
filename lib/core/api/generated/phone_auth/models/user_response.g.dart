// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserResponse _$UserResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'mailing'],
    disallowNullValues: const ['id', 'mailing', 'fields'],
  );
  return UserResponse(
    id: UserResponse._read_id(json['id']),
    name: json['name'] as String?,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    gender: json['gender'] as String?,
    phone: json['phone'] as String?,
    birthday: json['birthday'] as String?,
    replyNew: json['replyNew'] as String?,
    mailing: json['mailing'] as bool,
    fields: UserResponse._read_fields(json['fields']),
    additionalProperties:
        UserResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : UserResponse._readExtras(
            UserResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserResponseToJson(UserResponse instance) =>
    <String, dynamic>{
      'id': ?UserResponse._write_id(instance.id),
      'name': ?instance.name,
      'lastName': ?instance.lastName,
      'email': ?instance.email,
      'gender': ?instance.gender,
      'phone': ?instance.phone,
      'birthday': ?instance.birthday,
      'replyNew': ?instance.replyNew,
      'mailing': instance.mailing,
      'fields': ?UserResponse._write_fields(instance.fields),
    };
