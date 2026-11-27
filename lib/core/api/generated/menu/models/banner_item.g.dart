// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerItem _$BannerItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['desktopImage', 'mobileImage', 'type', 'url'],
    disallowNullValues: const ['desktopImage', 'mobileImage', 'type', 'url'],
  );
  return BannerItem(
    desktopImage: json['desktopImage'] as String,
    mobileImage: json['mobileImage'] as String,
    type: json['type'] as String,
    url: json['url'] as String,
    additionalProperties:
        BannerItem._extras(json, 'additionalProperties') == null
        ? const {}
        : BannerItem._readExtras(
            BannerItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BannerItemToJson(BannerItem instance) =>
    <String, dynamic>{
      'desktopImage': instance.desktopImage,
      'mobileImage': instance.mobileImage,
      'type': instance.type,
      'url': instance.url,
    };
