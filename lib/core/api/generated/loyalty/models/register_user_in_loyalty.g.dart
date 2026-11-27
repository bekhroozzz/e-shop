// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'register_user_in_loyalty.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisterUserInLoyalty _$RegisterUserInLoyaltyFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'lastName', 'email'],
    disallowNullValues: const ['name', 'lastName', 'email'],
  );
  return RegisterUserInLoyalty(
    name: json['name'] as String,
    lastName: json['lastName'] as String,
    email: json['email'] as String,
    birthday: json['birthday'] as String?,
    additionalProperties:
        RegisterUserInLoyalty._extras(json, 'additionalProperties') == null
        ? const {}
        : RegisterUserInLoyalty._readExtras(
            RegisterUserInLoyalty._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RegisterUserInLoyaltyToJson(
  RegisterUserInLoyalty instance,
) => <String, dynamic>{
  'name': instance.name,
  'lastName': instance.lastName,
  'email': instance.email,
  'birthday': ?instance.birthday,
};
