// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_dto3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileDTO3 _$ProfileDTO3FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'properties'],
    disallowNullValues: const ['name', 'properties'],
  );
  return ProfileDTO3(
    id: ProfileDTO3._read_id(json['id']),
    name: json['name'] as String,
    properties: (json['properties'] as List<dynamic>)
        .map((e) => ProfilePropertyDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProfileDTO3._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfileDTO3._readExtras(
            ProfileDTO3._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfileDTO3ToJson(ProfileDTO3 instance) =>
    <String, dynamic>{
      'id': ?ProfileDTO3._write_id(instance.id),
      'name': instance.name,
      'properties': instance.properties.map((e) => e.toJson()).toList(),
    };
