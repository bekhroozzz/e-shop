// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuItem _$MenuItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'detailPageUrl', 'depthLevel'],
    disallowNullValues: const ['title', 'detailPageUrl', 'depthLevel'],
  );
  return MenuItem(
    title: json['title'] as String,
    code: json['code'] as String?,
    detailPageUrl: json['detailPageUrl'] as String,
    depthLevel: MenuItem._read_depthLevel(json['depthLevel']),
    params: json['params'] as Map<String, dynamic>?,
    menuItems: (json['menuItems'] as List<dynamic>?)
        ?.map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    userFields: (json['userFields'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String),
    ),
    additionalLinks: (json['additionalLinks'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties: MenuItem._extras(json, 'additionalProperties') == null
        ? const {}
        : MenuItem._readExtras(MenuItem._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MenuItemToJson(MenuItem instance) => <String, dynamic>{
  'title': instance.title,
  'code': ?instance.code,
  'detailPageUrl': instance.detailPageUrl,
  'depthLevel': ?MenuItem._write_depthLevel(instance.depthLevel),
  'params': ?instance.params,
  'menuItems': ?instance.menuItems?.map((e) => e.toJson()).toList(),
  'userFields': ?instance.userFields,
  'additionalLinks': ?instance.additionalLinks,
};
