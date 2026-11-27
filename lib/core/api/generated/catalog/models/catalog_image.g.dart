// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_image.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatalogImage _$CatalogImageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'src',
      'srcX2',
      'srcX4',
      'webp',
      'webpX2',
      'webpX4',
    ],
  );
  return CatalogImage(
    src: json['src'] as String?,
    srcX2: json['srcX2'] as String?,
    srcX4: json['srcX4'] as String?,
    webp: json['webp'] as String?,
    webpX2: json['webpX2'] as String?,
    webpX4: json['webpX4'] as String?,
    additionalProperties:
        CatalogImage._extras(json, 'additionalProperties') == null
        ? const {}
        : CatalogImage._readExtras(
            CatalogImage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CatalogImageToJson(CatalogImage instance) =>
    <String, dynamic>{
      'src': ?instance.src,
      'srcX2': ?instance.srcX2,
      'srcX4': ?instance.srcX4,
      'webp': ?instance.webp,
      'webpX2': ?instance.webpX2,
      'webpX4': ?instance.webpX4,
    };
