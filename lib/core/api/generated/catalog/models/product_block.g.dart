// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_block.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductBlock _$ProductBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['products'],
    disallowNullValues: const ['products'],
  );
  return ProductBlock(
    title: json['title'] as String?,
    url: json['url'] as String?,
    code: json['code'] as String?,
    products: (json['products'] as List<dynamic>)
        .map((e) => LinkedProducts.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductBlock._readExtras(
            ProductBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductBlockToJson(ProductBlock instance) =>
    <String, dynamic>{
      'title': ?instance.title,
      'url': ?instance.url,
      'code': ?instance.code,
      'products': instance.products.map((e) => e.toJson()).toList(),
    };
