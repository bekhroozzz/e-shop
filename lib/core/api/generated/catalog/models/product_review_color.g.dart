// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_review_color.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Color _$ColorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'hex'],
    disallowNullValues: const ['name', 'hex'],
  );
  return Color(
    name: json['name'] as String,
    hex: json['hex'] as String,
    additionalProperties: Color._extras(json, 'additionalProperties') == null
        ? const {}
        : Color._readExtras(Color._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ColorToJson(Color instance) => <String, dynamic>{
  'name': instance.name,
  'hex': instance.hex,
};
