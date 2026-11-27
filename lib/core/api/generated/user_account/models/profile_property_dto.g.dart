// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_property_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilePropertyDTO _$ProfilePropertyDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code'],
    disallowNullValues: const ['code', 'required'],
  );
  return ProfilePropertyDTO(
    name: json['name'] as String?,
    code: json['code'] as String,
    required2: json['required'] as bool?,
    additionalProperties:
        ProfilePropertyDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfilePropertyDTO._readExtras(
            ProfilePropertyDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfilePropertyDTOToJson(ProfilePropertyDTO instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'code': instance.code,
      'required': ?instance.required2,
    };
