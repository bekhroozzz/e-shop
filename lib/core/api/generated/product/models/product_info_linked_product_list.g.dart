// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_info_linked_product_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductInfoLinkedProductList _$ProductInfoLinkedProductListFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'code'],
    disallowNullValues: const ['title', 'code'],
  );
  return ProductInfoLinkedProductList(
    title: json['title'] as String,
    code: json['code'] as String,
    products: (json['products'] as List<dynamic>?)
        ?.map((e) => LinkedProducts.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductInfoLinkedProductList._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ProductInfoLinkedProductList._readExtras(
            ProductInfoLinkedProductList._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductInfoLinkedProductListToJson(
  ProductInfoLinkedProductList instance,
) => <String, dynamic>{
  'title': instance.title,
  'code': instance.code,
  'products': ?instance.products?.map((e) => e.toJson()).toList(),
};
