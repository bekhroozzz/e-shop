// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDTO _$UserDTOFromJson(Map<String, dynamic> json) => UserDTO(
  userId: json['userId'] as String?,
  additionalProperties: UserDTO._extras(json, 'additionalProperties') == null
      ? const {}
      : UserDTO._readExtras(UserDTO._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$UserDTOToJson(UserDTO instance) => <String, dynamic>{
  'userId': ?instance.userId,
};
