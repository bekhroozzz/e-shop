// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Banner _$BannerFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'code'],
    disallowNullValues: const ['id', 'name', 'code'],
  );
  return Banner(
    id: Banner._read_id(json['id']),
    name: json['name'] as String,
    code: json['code'] as String,
    desktopImage: json['desktopImage'] as String?,
    mobileImage: json['mobileImage'] as String?,
    desktopVideo: json['desktopVideo'] as String?,
    mobileVideo: json['mobileVideo'] as String?,
    directoryCategories: (json['directoryCategories'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    type: json['type'] as String?,
    inverse: json['inverse'] as bool?,
    additionalProperties: Banner._extras(json, 'additionalProperties') == null
        ? const {}
        : Banner._readExtras(Banner._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$BannerToJson(Banner instance) => <String, dynamic>{
  'id': ?Banner._write_id(instance.id),
  'name': instance.name,
  'code': instance.code,
  'desktopImage': ?instance.desktopImage,
  'mobileImage': ?instance.mobileImage,
  'desktopVideo': ?instance.desktopVideo,
  'mobileVideo': ?instance.mobileVideo,
  'directoryCategories': ?instance.directoryCategories,
  'type': ?instance.type,
  'inverse': ?instance.inverse,
};
