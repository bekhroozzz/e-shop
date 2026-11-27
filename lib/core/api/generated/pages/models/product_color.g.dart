// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_color.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductColor _$ProductColorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'hex', 'sort'],
    disallowNullValues: const ['id', 'name', 'hex', 'sort'],
  );
  return ProductColor(
    id: ProductColor._read_id(json['id']),
    name: json['name'] as String,
    hex: json['hex'] as String,
    sort: ProductColor._read_sort(json['sort']),
    image: json['image'] as String?,
    additionalProperties:
        ProductColor._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductColor._readExtras(
            ProductColor._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductColorToJson(ProductColor instance) =>
    <String, dynamic>{
      'id': ?ProductColor._write_id(instance.id),
      'name': instance.name,
      'hex': instance.hex,
      'sort': ?ProductColor._write_sort(instance.sort),
      'image': ?instance.image,
    };
