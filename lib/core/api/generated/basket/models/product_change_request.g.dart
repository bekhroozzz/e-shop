// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_change_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductChangeRequest _$ProductChangeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['basketId', 'quantity'],
    disallowNullValues: const ['basketId', 'quantity'],
  );
  return ProductChangeRequest(
    basketId: ProductChangeRequest._read_basketId(json['basketId']),
    quantity: ProductChangeRequest._read_quantity(json['quantity']),
    additionalProperties:
        ProductChangeRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductChangeRequest._readExtras(
            ProductChangeRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductChangeRequestToJson(
  ProductChangeRequest instance,
) => <String, dynamic>{
  'basketId': ?ProductChangeRequest._write_basketId(instance.basketId),
  'quantity': ?ProductChangeRequest._write_quantity(instance.quantity),
};
