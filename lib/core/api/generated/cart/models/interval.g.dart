// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Interval _$IntervalFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['from', 'to', 'date', 'shipments'],
    disallowNullValues: const ['from', 'to', 'date', 'shipments', 'service'],
  );
  return Interval(
    from: json['from'] as String,
    to: json['to'] as String,
    date: json['date'] as String,
    shipments: (json['shipments'] as List<dynamic>)
        .map((e) => IntervalShipment.fromJson(e as Map<String, dynamic>))
        .toList(),
    service: (json['service'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties: Interval._extras(json, 'additionalProperties') == null
        ? const {}
        : Interval._readExtras(Interval._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$IntervalToJson(Interval instance) => <String, dynamic>{
  'from': instance.from,
  'to': instance.to,
  'date': instance.date,
  'shipments': instance.shipments.map((e) => e.toJson()).toList(),
  'service': ?instance.service,
};
