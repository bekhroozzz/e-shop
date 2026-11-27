// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Page2 _$Page2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['id', 'name'],
  );
  return Page2(
    id: Page2._read_id(json['id']),
    name: json['name'] as String,
    content: json['content'] as String?,
    code: json['code'] as String?,
    pageSeo: !json.containsKey('pageSeo')
        ? null
        : Page2._read_pageSeo(json['pageSeo']),
    additionalProperties: Page2._extras(json, 'additionalProperties') == null
        ? const {}
        : Page2._readExtras(Page2._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$Page2ToJson(Page2 instance) => <String, dynamic>{
  'id': ?Page2._write_id(instance.id),
  'name': instance.name,
  'content': ?instance.content,
  'code': ?instance.code,
  if (instance.pageSeo case final $value?)
    'pageSeo': Page2._write_pageSeo($value),
};
