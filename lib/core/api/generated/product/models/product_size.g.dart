// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_size.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSize _$ProductSizeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'available', 'availableText'],
    disallowNullValues: const [
      'id',
      'name',
      'available',
      'intSizeName',
      'availableText',
    ],
  );
  return ProductSize(
    id: ProductSize._read_id(json['id']),
    name: json['name'] as String,
    available: json['available'] as bool,
    intSizeName: json['intSizeName'] as String?,
    availableText: json['availableText'] as String,
    additionalProperties:
        ProductSize._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductSize._readExtras(
            ProductSize._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSizeToJson(ProductSize instance) =>
    <String, dynamic>{
      'id': ?ProductSize._write_id(instance.id),
      'name': instance.name,
      'available': instance.available,
      'intSizeName': ?instance.intSizeName,
      'availableText': instance.availableText,
    };
