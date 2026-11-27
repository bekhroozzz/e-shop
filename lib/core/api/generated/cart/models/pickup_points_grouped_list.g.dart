// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_points_grouped_list.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupPointsGroupedList _$PickupPointsGroupedListFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['tkName', 'services', 'pickupPoints'],
    disallowNullValues: const ['tkName', 'services', 'pickupPoints'],
  );
  return PickupPointsGroupedList(
    tkName: json['tkName'] as String,
    services: (json['services'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    pickupPoints: (json['pickupPoints'] as List<dynamic>)
        .map((e) => PickupPoint.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PickupPointsGroupedList._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupPointsGroupedList._readExtras(
            PickupPointsGroupedList._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupPointsGroupedListToJson(
  PickupPointsGroupedList instance,
) => <String, dynamic>{
  'tkName': instance.tkName,
  'services': instance.services,
  'pickupPoints': instance.pickupPoints.map((e) => e.toJson()).toList(),
};
