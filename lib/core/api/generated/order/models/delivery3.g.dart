// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Delivery3 _$Delivery3FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'code', 'shipments'],
    disallowNullValues: const ['id', 'code', 'shipments'],
  );
  return Delivery3(
    id: Delivery3._read_id(json['id']),
    code: json['code'] as String,
    shipments: (json['shipments'] as List<dynamic>)
        .map((e) => Shipment2.fromJson(e as Map<String, dynamic>))
        .toList(),
    address: !json.containsKey('address')
        ? null
        : Delivery3._read_address(json['address']),
    comment: json['comment'] as String?,
    additionalProperties:
        Delivery3._extras(json, 'additionalProperties') == null
        ? const {}
        : Delivery3._readExtras(
            Delivery3._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Delivery3ToJson(Delivery3 instance) => <String, dynamic>{
  'id': ?Delivery3._write_id(instance.id),
  'code': instance.code,
  'shipments': instance.shipments.map((e) => e.toJson()).toList(),
  if (instance.address case final $value?)
    'address': Delivery3._write_address($value),
  'comment': ?instance.comment,
};
