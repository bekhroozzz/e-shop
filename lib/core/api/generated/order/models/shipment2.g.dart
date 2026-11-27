// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipment2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Shipment2 _$Shipment2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deliveryCode'],
    disallowNullValues: const ['deliveryCode'],
  );
  return Shipment2(
    deliveryCode: json['deliveryCode'] as String,
    dateDelivery: json['dateDelivery'] as String?,
    intervalId: json['intervalId'] as String?,
    pickupPointId: json['pickupPointId'] as String?,
    dispatchWarehouse: json['dispatchWarehouse'] as String?,
    tariffId: json['tariffId'] as String?,
    dispatchDate: json['dispatchDate'] as String?,
    additionalProperties:
        Shipment2._extras(json, 'additionalProperties') == null
        ? const {}
        : Shipment2._readExtras(
            Shipment2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Shipment2ToJson(Shipment2 instance) => <String, dynamic>{
  'deliveryCode': instance.deliveryCode,
  'dateDelivery': ?instance.dateDelivery,
  'intervalId': ?instance.intervalId,
  'pickupPointId': ?instance.pickupPointId,
  'dispatchWarehouse': ?instance.dispatchWarehouse,
  'tariffId': ?instance.tariffId,
  'dispatchDate': ?instance.dispatchDate,
};
