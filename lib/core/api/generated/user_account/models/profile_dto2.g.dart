// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_dto2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileDTO2 _$ProfileDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'properties'],
    disallowNullValues: const ['name', 'properties'],
  );
  return ProfileDTO2(
    id: ProfileDTO2._read_id(json['id']),
    name: json['name'] as String,
    properties: (json['properties'] as List<dynamic>)
        .map((e) => ProfilePropertyDTO2.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProfileDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : ProfileDTO2._readExtras(
            ProfileDTO2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProfileDTO2ToJson(ProfileDTO2 instance) =>
    <String, dynamic>{
      'id': ?ProfileDTO2._write_id(instance.id),
      'name': instance.name,
      'properties': instance.properties.map((e) => e.toJson()).toList(),
    };
