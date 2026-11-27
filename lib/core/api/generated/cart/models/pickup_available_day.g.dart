// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_available_day.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupAvailableDay _$PickupAvailableDayFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['date', 'availableIntervals'],
    disallowNullValues: const ['date', 'availableIntervals'],
  );
  return PickupAvailableDay(
    date: json['date'] as String,
    availableIntervals: (json['availableIntervals'] as List<dynamic>)
        .map((e) => PickupAvailableInterval.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PickupAvailableDay._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupAvailableDay._readExtras(
            PickupAvailableDay._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupAvailableDayToJson(PickupAvailableDay instance) =>
    <String, dynamic>{
      'date': instance.date,
      'availableIntervals': instance.availableIntervals
          .map((e) => e.toJson())
          .toList(),
    };
