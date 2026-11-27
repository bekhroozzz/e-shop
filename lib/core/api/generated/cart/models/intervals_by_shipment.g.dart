// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervals_by_shipment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntervalsByShipment _$IntervalsByShipmentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deliveryCode', 'intervals'],
    disallowNullValues: const ['deliveryCode', 'intervals'],
  );
  return IntervalsByShipment(
    deliveryCode: json['deliveryCode'] as String,
    intervals: (json['intervals'] as List<dynamic>)
        .map((e) => Interval.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        IntervalsByShipment._extras(json, 'additionalProperties') == null
        ? const {}
        : IntervalsByShipment._readExtras(
            IntervalsByShipment._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$IntervalsByShipmentToJson(
  IntervalsByShipment instance,
) => <String, dynamic>{
  'deliveryCode': instance.deliveryCode,
  'intervals': instance.intervals.map((e) => e.toJson()).toList(),
};
