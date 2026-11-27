// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_delivery_info_pickup_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupInfo _$PickupInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'address',
      'workTime',
      'deliveryDate',
      'deliveryDayOfWeek',
      'conditions',
    ],
    disallowNullValues: const [
      'name',
      'address',
      'workTime',
      'deliveryDate',
      'deliveryDayOfWeek',
      'conditions',
    ],
  );
  return PickupInfo(
    name: json['name'] as String,
    metro: json['metro'] as String?,
    address: json['address'] as String,
    workTime: json['workTime'] as String,
    deliveryDate: json['deliveryDate'] as String,
    deliveryDayOfWeek: json['deliveryDayOfWeek'] as String,
    conditions: json['conditions'] as String,
    storeDays: json['storeDays'] as String?,
    latitude: json['latitude'] as num?,
    longitude: json['longitude'] as num?,
    phones: (json['phones'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    routeDescription: json['routeDescription'] as String?,
    additionalProperties:
        PickupInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupInfo._readExtras(
            PickupInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupInfoToJson(PickupInfo instance) =>
    <String, dynamic>{
      'name': instance.name,
      'metro': ?instance.metro,
      'address': instance.address,
      'workTime': instance.workTime,
      'deliveryDate': instance.deliveryDate,
      'deliveryDayOfWeek': instance.deliveryDayOfWeek,
      'conditions': instance.conditions,
      'storeDays': ?instance.storeDays,
      'latitude': ?instance.latitude,
      'longitude': ?instance.longitude,
      'phones': ?instance.phones,
      'photos': ?instance.photos,
      'routeDescription': ?instance.routeDescription,
    };
