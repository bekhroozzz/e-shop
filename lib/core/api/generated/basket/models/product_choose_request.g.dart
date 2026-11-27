// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_choose_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductChooseRequest _$ProductChooseRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['basketIds'],
    disallowNullValues: const ['basketIds'],
  );
  return ProductChooseRequest(
    basketIds: ProductChooseRequest._read_basketIds(json['basketIds']),
    additionalProperties:
        ProductChooseRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductChooseRequest._readExtras(
            ProductChooseRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductChooseRequestToJson(
  ProductChooseRequest instance,
) => <String, dynamic>{
  'basketIds': ?ProductChooseRequest._write_basketIds(instance.basketIds),
};
