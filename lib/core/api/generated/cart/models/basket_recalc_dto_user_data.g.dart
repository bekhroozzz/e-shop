// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basket_recalc_dto_user_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserData _$UserDataFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'email',
      'phone',
      'addresses',
      'showMailingCheckbox',
    ],
    disallowNullValues: const [
      'name',
      'email',
      'phone',
      'addresses',
      'showMailingCheckbox',
    ],
  );
  return UserData(
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    addresses: (json['addresses'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    showMailingCheckbox: json['showMailingCheckbox'] as bool,
    additionalProperties: UserData._extras(json, 'additionalProperties') == null
        ? const {}
        : UserData._readExtras(UserData._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$UserDataToJson(UserData instance) => <String, dynamic>{
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'addresses': instance.addresses,
  'showMailingCheckbox': instance.showMailingCheckbox,
};
