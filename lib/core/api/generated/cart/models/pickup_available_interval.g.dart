// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_available_interval.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupAvailableInterval _$PickupAvailableIntervalFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['start', 'end', 'id'],
    disallowNullValues: const ['start', 'end', 'id'],
  );
  return PickupAvailableInterval(
    start: json['start'] as String,
    end: json['end'] as String,
    id: PickupAvailableInterval._read_id(json['id']),
    additionalProperties:
        PickupAvailableInterval._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupAvailableInterval._readExtras(
            PickupAvailableInterval._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupAvailableIntervalToJson(
  PickupAvailableInterval instance,
) => <String, dynamic>{
  'start': instance.start,
  'end': instance.end,
  'id': ?PickupAvailableInterval._write_id(instance.id),
};
