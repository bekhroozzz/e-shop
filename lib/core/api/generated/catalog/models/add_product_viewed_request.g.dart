// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_product_viewed_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddProductViewedRequest _$AddProductViewedRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['productId'],
    disallowNullValues: const ['productId'],
  );
  return AddProductViewedRequest(
    productId: AddProductViewedRequest._read_productId(json['productId']),
    additionalProperties:
        AddProductViewedRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : AddProductViewedRequest._readExtras(
            AddProductViewedRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AddProductViewedRequestToJson(
  AddProductViewedRequest instance,
) => <String, dynamic>{
  'productId': ?AddProductViewedRequest._write_productId(instance.productId),
};
