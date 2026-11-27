// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Shipment _$ShipmentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['shipmentCode'],
    disallowNullValues: const ['shipmentCode'],
  );
  return Shipment(
    shipmentCode: json['shipmentCode'] as String,
    pickupPointId: json['pickupPointId'] as String?,
    dispatchWarehouse: json['dispatchWarehouse'] as String?,
    additionalProperties: Shipment._extras(json, 'additionalProperties') == null
        ? const {}
        : Shipment._readExtras(Shipment._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ShipmentToJson(Shipment instance) => <String, dynamic>{
  'shipmentCode': instance.shipmentCode,
  'pickupPointId': ?instance.pickupPointId,
  'dispatchWarehouse': ?instance.dispatchWarehouse,
};
