// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Section _$SectionFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'sort', 'depthLevel', 'sectionPageUrl'],
    disallowNullValues: const [
      'id',
      'name',
      'sort',
      'depthLevel',
      'sectionPageUrl',
    ],
  );
  return Section(
    id: Section._read_id(json['id']),
    name: json['name'] as String,
    sort: Section._read_sort(json['sort']),
    depthLevel: Section._read_depthLevel(json['depthLevel']),
    sectionPageUrl: json['sectionPageUrl'] as String,
    additionalProperties: Section._extras(json, 'additionalProperties') == null
        ? const {}
        : Section._readExtras(Section._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$SectionToJson(Section instance) => <String, dynamic>{
  'id': ?Section._write_id(instance.id),
  'name': instance.name,
  'sort': ?Section._write_sort(instance.sort),
  'depthLevel': ?Section._write_depthLevel(instance.depthLevel),
  'sectionPageUrl': instance.sectionPageUrl,
};
