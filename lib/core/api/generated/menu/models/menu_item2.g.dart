// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuItem2 _$MenuItem2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'detailPageUrl', 'depthLevel'],
    disallowNullValues: const ['title', 'detailPageUrl', 'depthLevel'],
  );
  return MenuItem2(
    title: json['title'] as String,
    code: json['code'] as String?,
    detailPageUrl: json['detailPageUrl'] as String,
    depthLevel: MenuItem2._read_depthLevel(json['depthLevel']),
    menuItems: (json['menuItems'] as List<dynamic>?)
        ?.map((e) => MenuItem2.fromJson(e as Map<String, dynamic>))
        .toList(),
    label: json['label'] == null
        ? null
        : MenuItem2Label.fromJson(json['label'] as Map<String, dynamic>),
    section: MenuItem2._read_section(json['section']),
    banners: (json['banners'] as List<dynamic>?)
        ?.map((e) => BannerItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        MenuItem2._extras(json, 'additionalProperties') == null
        ? const {}
        : MenuItem2._readExtras(
            MenuItem2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MenuItem2ToJson(MenuItem2 instance) => <String, dynamic>{
  'title': instance.title,
  'code': ?instance.code,
  'detailPageUrl': instance.detailPageUrl,
  'depthLevel': ?MenuItem2._write_depthLevel(instance.depthLevel),
  'menuItems': ?instance.menuItems?.map((e) => e.toJson()).toList(),
  'label': ?instance.label?.toJson(),
  'section': ?MenuItem2._write_section(instance.section),
  'banners': ?instance.banners?.map((e) => e.toJson()).toList(),
};
