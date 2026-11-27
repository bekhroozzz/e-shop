// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_image_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogImageSet _$CatalogImageSetFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const ['medium', 'small', 'large', 'desktop'],
  );
  return CatalogImageSet(
    medium: (json['medium'] as List<dynamic>?)
        ?.map((e) => CatalogImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    small: (json['small'] as List<dynamic>?)
        ?.map((e) => CatalogImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    large: (json['large'] as List<dynamic>?)
        ?.map((e) => CatalogImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    desktop: (json['desktop'] as List<dynamic>?)
        ?.map((e) => CatalogImage.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        CatalogImageSet._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogImageSet._readExtras(
            CatalogImageSet._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogImageSetToJson(CatalogImageSet instance) =>
    <String, dynamic>{
      'medium': ?instance.medium?.map((e) => e.toJson()).toList(),
      'small': ?instance.small?.map((e) => e.toJson()).toList(),
      'large': ?instance.large?.map((e) => e.toJson()).toList(),
      'desktop': ?instance.desktop?.map((e) => e.toJson()).toList(),
    };
