// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscribe_block_image_mob_variant1_value.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Image _$ImageFromJson(Map<String, dynamic> json) => Image(
  src: json['src'] as String?,
  srcX2: json['srcX2'] as String?,
  srcX4: json['srcX4'] as String?,
  webp: json['webp'] as String?,
  webpX2: json['webpX2'] as String?,
  webpX4: json['webpX4'] as String?,
  additionalProperties: Image._extras(json, 'additionalProperties') == null
      ? const {}
      : Image._readExtras(Image._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$ImageToJson(Image instance) => <String, dynamic>{
  'src': ?instance.src,
  'srcX2': ?instance.srcX2,
  'srcX4': ?instance.srcX4,
  'webp': ?instance.webp,
  'webpX2': ?instance.webpX2,
  'webpX4': ?instance.webpX4,
};
