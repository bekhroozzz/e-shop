// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_menu_type.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PageMenuType _$PageMenuTypeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'items'],
    disallowNullValues: const ['title', 'code', 'id', 'items'],
  );
  return PageMenuType(
    title: json['title'] as String?,
    code: json['code'] as String?,
    id: PageMenuType._read_id(json['id']),
    items: (json['items'] as List<dynamic>)
        .map((e) => PageMenuItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PageMenuType._extras(json, 'additionalProperties') == null
        ? const {}
        : PageMenuType._readExtras(
            PageMenuType._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PageMenuTypeToJson(PageMenuType instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'code': ?instance.code,
      'id': ?PageMenuType._write_id(instance.id),
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
