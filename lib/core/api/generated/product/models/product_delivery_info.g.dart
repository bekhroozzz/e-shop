// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_delivery_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDeliveryInfo _$ProductDeliveryInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'dateFrom', 'dateTo'],
    disallowNullValues: const [
      'name',
      'dateFrom',
      'dateTo',
      'priceFrom',
      'priceTo',
    ],
  );
  return ProductDeliveryInfo(
    name: json['name'] as String,
    dateFrom: ProductDeliveryInfo._read_dateFrom(json['dateFrom']),
    dateTo: ProductDeliveryInfo._read_dateTo(json['dateTo']),
    priceFrom: json['priceFrom'] as num?,
    priceTo: json['priceTo'] as num?,
    code: json['code'] as String?,
    icon: json['icon'] as String?,
    type: json['type'] as String?,
    additionalProperties:
        ProductDeliveryInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : ProductDeliveryInfo._readExtras(
            ProductDeliveryInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ProductDeliveryInfoToJson(
  ProductDeliveryInfo instance,
) => <String, dynamic>{
  'name': instance.name,
  'dateFrom': ?ProductDeliveryInfo._write_dateFrom(instance.dateFrom),
  'dateTo': ?ProductDeliveryInfo._write_dateTo(instance.dateTo),
  'priceFrom': ?instance.priceFrom,
  'priceTo': ?instance.priceTo,
  'code': ?instance.code,
  'icon': ?instance.icon,
  'type': ?instance.type,
};
