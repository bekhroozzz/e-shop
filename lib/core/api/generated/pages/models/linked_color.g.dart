// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linked_color.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkedColor _$LinkedColorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'name', 'hex', 'selected'],
    disallowNullValues: const ['productId', 'name', 'hex', 'selected'],
  );
  return LinkedColor(
    productId: LinkedColor._read_productId(json['productId']),
    name: json['name'] as String,
    hex: json['hex'] as String,
    image: json['image'] as String?,
    selected: json['selected'] as bool,
    additionalProperties:
        LinkedColor._extras(json, 'additionalProperties') == null
        ? const {}
        : LinkedColor._readExtras(
            LinkedColor._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LinkedColorToJson(LinkedColor instance) =>
    <String, dynamic>{
      'productId': ?LinkedColor._write_productId(instance.productId),
      'name': instance.name,
      'hex': instance.hex,
      'image': ?instance.image,
      'selected': instance.selected,
    };
