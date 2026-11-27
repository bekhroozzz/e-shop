// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_subscribe_data_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSubscribeDataRequest _$ProductSubscribeDataRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['email', 'fullFilled'],
    disallowNullValues: const ['fullFilled'],
  );
  return ProductSubscribeDataRequest(
    name: json['name'] as String?,
    phone: json['phone'] as String?,
    email: json['email'] as String?,
    fullFilled: json['fullFilled'] as bool,
    additionalProperties:
        ProductSubscribeDataRequest._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ProductSubscribeDataRequest._readExtras(
            ProductSubscribeDataRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductSubscribeDataRequestToJson(
  ProductSubscribeDataRequest instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'phone': ?instance.phone,
  'email': instance.email,
  'fullFilled': instance.fullFilled,
};
