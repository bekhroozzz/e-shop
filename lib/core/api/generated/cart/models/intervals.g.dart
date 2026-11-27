// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intervals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Intervals _$IntervalsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['byShipments', 'combined'],
    disallowNullValues: const ['byShipments', 'combined'],
  );
  return Intervals(
    byShipments: (json['byShipments'] as List<dynamic>)
        .map((e) => IntervalsByShipment.fromJson(e as Map<String, dynamic>))
        .toList(),
    combined: (json['combined'] as List<dynamic>)
        .map((e) => Interval.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        Intervals._extras(json, 'additionalProperties') == null
        ? const {}
        : Intervals._readExtras(
            Intervals._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$IntervalsToJson(Intervals instance) => <String, dynamic>{
  'byShipments': instance.byShipments.map((e) => e.toJson()).toList(),
  'combined': instance.combined.map((e) => e.toJson()).toList(),
};
