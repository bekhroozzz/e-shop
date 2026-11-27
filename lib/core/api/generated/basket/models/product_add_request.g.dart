// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_add_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductAddRequest _$ProductAddRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['productId', 'quantity'],
    disallowNullValues: const ['productId', 'quantity'],
  );
  return ProductAddRequest(
    productId: ProductAddRequest._read_productId(json['productId']),
    quantity: ProductAddRequest._read_quantity(json['quantity']),
    additionalProperties:
        ProductAddRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductAddRequest._readExtras(
            ProductAddRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductAddRequestToJson(ProductAddRequest instance) =>
    <String, dynamic>{
      'productId': ?ProductAddRequest._write_productId(instance.productId),
      'quantity': ?ProductAddRequest._write_quantity(instance.quantity),
    };
