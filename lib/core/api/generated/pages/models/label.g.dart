// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'label.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Label _$LabelFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'url'],
    disallowNullValues: const ['id', 'name', 'url'],
  );
  return Label(
    id: Label._read_id(json['id']),
    name: json['name'] as String,
    url: json['url'] as String,
    additionalProperties: Label._extras(json, 'additionalProperties') == null
        ? const {}
        : Label._readExtras(Label._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$LabelToJson(Label instance) => <String, dynamic>{
  'id': ?Label._write_id(instance.id),
  'name': instance.name,
  'url': instance.url,
};
