// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interval_shipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntervalShipment _$IntervalShipmentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deliveryCode'],
    disallowNullValues: const ['deliveryCode', 'service'],
  );
  return IntervalShipment(
    id: !json.containsKey('id') ? null : IntervalShipment._read_id(json['id']),
    deliveryCode: json['deliveryCode'] as String,
    tariffId: json['tariffId'] as String?,
    carrierId: json['carrierId'] as String?,
    dispatchWarehouse: json['dispatchWarehouse'] as String?,
    dispatchDate: json['dispatchDate'] as String?,
    from: json['from'] as String?,
    to: json['to'] as String?,
    service: (json['service'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties:
        IntervalShipment._extras(json, 'additionalProperties') == null
        ? const {}
        : IntervalShipment._readExtras(
            IntervalShipment._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$IntervalShipmentToJson(
  IntervalShipment instance,
) => <String, dynamic>{
  if (instance.id case final $value?) 'id': IntervalShipment._write_id($value),
  'deliveryCode': instance.deliveryCode,
  'tariffId': ?instance.tariffId,
  'carrierId': ?instance.carrierId,
  'dispatchWarehouse': ?instance.dispatchWarehouse,
  'dispatchDate': ?instance.dispatchDate,
  'from': ?instance.from,
  'to': ?instance.to,
  'service': ?instance.service,
};
