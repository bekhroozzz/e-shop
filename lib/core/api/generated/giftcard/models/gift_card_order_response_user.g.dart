// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_response_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDTO2 _$UserDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id'],
    disallowNullValues: const ['id', 'fields'],
  );
  return UserDTO2(
    id: UserDTO2._read_id(json['id']),
    name: json['name'] as String?,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    gender: json['gender'] as String?,
    phone: json['phone'] as String?,
    birthday: json['birthday'] as String?,
    fields: UserDTO2._read_fields(json['fields']),
    additionalProperties: UserDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : UserDTO2._readExtras(UserDTO2._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$UserDTO2ToJson(UserDTO2 instance) => <String, dynamic>{
  'id': ?UserDTO2._write_id(instance.id),
  'name': ?instance.name,
  'lastName': ?instance.lastName,
  'email': ?instance.email,
  'gender': ?instance.gender,
  'phone': ?instance.phone,
  'birthday': ?instance.birthday,
  'fields': ?UserDTO2._write_fields(instance.fields),
};
