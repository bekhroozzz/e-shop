// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_fields_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderFieldsResponse _$OrderFieldsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['cityName', 'basket', 'deliveries', 'payments'],
    disallowNullValues: const [
      'cityName',
      'basket',
      'deliveries',
      'payments',
      'deliveryPrice',
      'totalBasePrice',
      'totalPrice',
      'totalDiscount',
      'totalProducts',
      'isByEmployee',
    ],
  );
  return OrderFieldsResponse(
    cityName: json['cityName'] as String,
    cityKladr: json['cityKladr'] as String?,
    regionKladr: json['regionKladr'] as String?,
    basket: FullBasketDTO.fromJson(json['basket'] as Map<String, dynamic>),
    userData: !json.containsKey('userData')
        ? null
        : OrderFieldsResponse._read_userData(json['userData']),
    deliveries: (json['deliveries'] as List<dynamic>)
        .map((e) => Delivery2.fromJson(e as Map<String, dynamic>))
        .toList(),
    payments: (json['payments'] as List<dynamic>)
        .map((e) => Payment2.fromJson(e as Map<String, dynamic>))
        .toList(),
    deliveryPrice: OrderFieldsResponse._read_deliveryPrice(
      json['deliveryPrice'],
    ),
    totalBasePrice: OrderFieldsResponse._read_totalBasePrice(
      json['totalBasePrice'],
    ),
    totalPrice: OrderFieldsResponse._read_totalPrice(json['totalPrice']),
    totalDiscount: OrderFieldsResponse._read_totalDiscount(
      json['totalDiscount'],
    ),
    totalProducts: OrderFieldsResponse._read_totalProducts(
      json['totalProducts'],
    ),
    isByEmployee: json['isByEmployee'] as bool?,
    giftCardApplyResult: !json.containsKey('giftCardApplyResult')
        ? null
        : OrderFieldsResponse._read_giftCardApplyResult(
            json['giftCardApplyResult'],
          ),
    additionalProperties:
        OrderFieldsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderFieldsResponse._readExtras(
            OrderFieldsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderFieldsResponseToJson(
  OrderFieldsResponse instance,
) => <String, dynamic>{
  'cityName': instance.cityName,
  'cityKladr': ?instance.cityKladr,
  'regionKladr': ?instance.regionKladr,
  'basket': instance.basket.toJson(),
  if (instance.userData case final $value?)
    'userData': OrderFieldsResponse._write_userData($value),
  'deliveries': instance.deliveries.map((e) => e.toJson()).toList(),
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'deliveryPrice': ?OrderFieldsResponse._write_deliveryPrice(
    instance.deliveryPrice,
  ),
  'totalBasePrice': ?OrderFieldsResponse._write_totalBasePrice(
    instance.totalBasePrice,
  ),
  'totalPrice': ?OrderFieldsResponse._write_totalPrice(instance.totalPrice),
  'totalDiscount': ?OrderFieldsResponse._write_totalDiscount(
    instance.totalDiscount,
  ),
  'totalProducts': ?OrderFieldsResponse._write_totalProducts(
    instance.totalProducts,
  ),
  'isByEmployee': ?instance.isByEmployee,
  if (instance.giftCardApplyResult case final $value?)
    'giftCardApplyResult': OrderFieldsResponse._write_giftCardApplyResult(
      $value,
    ),
};
