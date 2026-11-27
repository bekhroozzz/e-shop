// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_add_bulk_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductAddBulkRequest _$ProductAddBulkRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['products'],
    disallowNullValues: const ['products'],
  );
  return ProductAddBulkRequest(
    products: (json['products'] as List<dynamic>)
        .map((e) => ProductAddRequest.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ProductAddBulkRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductAddBulkRequest._readExtras(
            ProductAddBulkRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductAddBulkRequestToJson(
  ProductAddBulkRequest instance,
) => <String, dynamic>{
  'products': instance.products.map((e) => e.toJson()).toList(),
};
