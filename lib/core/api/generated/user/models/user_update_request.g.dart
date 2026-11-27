// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserUpdateRequest _$UserUpdateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'updateShoesProcessedAt',
      'updateClothingProcessedAt',
    ],
  );
  return UserUpdateRequest(
    name: json['name'] as String?,
    lastName: json['lastName'] as String?,
    email: json['email'] as String?,
    password: json['password'] as String?,
    birthday: json['birthday'] as String?,
    gender: json['gender'] as String?,
    clothingSize: json['clothingSize'] as String?,
    shoeSize: json['shoeSize'] as String?,
    updateShoesProcessedAt: json['updateShoesProcessedAt'] as bool?,
    updateClothingProcessedAt: json['updateClothingProcessedAt'] as bool?,
    mailing: json['mailing'] as bool?,
    additionalProperties:
        UserUpdateRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : UserUpdateRequest._readExtras(
            UserUpdateRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserUpdateRequestToJson(UserUpdateRequest instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'lastName': ?instance.lastName,
      'email': ?instance.email,
      'password': ?instance.password,
      'birthday': ?instance.birthday,
      'gender': ?instance.gender,
      'clothingSize': ?instance.clothingSize,
      'shoeSize': ?instance.shoeSize,
      'updateShoesProcessedAt': ?instance.updateShoesProcessedAt,
      'updateClothingProcessedAt': ?instance.updateClothingProcessedAt,
      'mailing': ?instance.mailing,
    };
