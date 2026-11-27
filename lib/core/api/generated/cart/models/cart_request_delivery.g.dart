// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_request_delivery.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Delivery _$DeliveryFromJson(Map<String, dynamic> json) => Delivery(
  deliveryCode: json['deliveryCode'] as String?,
  shipments: (json['shipments'] as List<dynamic>?)
      ?.map((e) => Shipment.fromJson(e as Map<String, dynamic>))
      .toList(),
  additionalProperties: Delivery._extras(json, 'additionalProperties') == null
      ? const {}
      : Delivery._readExtras(Delivery._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$DeliveryToJson(Delivery instance) => <String, dynamic>{
  'deliveryCode': ?instance.deliveryCode,
  'shipments': ?instance.shipments?.map((e) => e.toJson()).toList(),
};
