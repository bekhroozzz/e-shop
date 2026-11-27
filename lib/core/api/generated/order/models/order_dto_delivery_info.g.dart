// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto_delivery_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDeliveryInfo _$OrderDeliveryInfoFromJson(
  Map<String, dynamic> json,
) => OrderDeliveryInfo(
  name: json['name'] as String?,
  deliveryTypeName: json['deliveryTypeName'] as String?,
  address: json['address'] as String?,
  deliveryDate: json['deliveryDate'] as String?,
  estimatedDeliveryDate: json['estimatedDeliveryDate'] as String?,
  deliveryDayOfWeek: json['deliveryDayOfWeek'] as String?,
  deliveryTime: json['deliveryTime'] as String?,
  deliveryNote: json['deliveryNote'] as String?,
  metro: json['metro'] as String?,
  workTime: json['workTime'] as String?,
  conditions: json['conditions'] as String?,
  storeDays: json['storeDays'] as String?,
  latitude: json['latitude'] as num?,
  longitude: json['longitude'] as num?,
  phones: (json['phones'] as List<dynamic>?)?.map((e) => e as String).toList(),
  photos: (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList(),
  routeDescription: json['routeDescription'] as String?,
  metroColor: json['metroColor'] as String?,
  phone: json['phone'] as String?,
  image: json['image'] as String?,
  description: json['description'] as String?,
  paymentMethods: json['paymentMethods'] as String?,
  withFitting: json['withFitting'] as bool?,
  courierInfo: !json.containsKey('courierInfo')
      ? null
      : OrderDeliveryInfo._read_courierInfo(json['courierInfo']),
  pickupInfo: !json.containsKey('pickupInfo')
      ? null
      : OrderDeliveryInfo._read_pickupInfo(json['pickupInfo']),
  omniInfo: !json.containsKey('omniInfo')
      ? null
      : OrderDeliveryInfo._read_omniInfo(json['omniInfo']),
  additionalProperties:
      OrderDeliveryInfo._extras(json, 'additionalProperties') == null
      ? const {}
      : OrderDeliveryInfo._readExtras(
          OrderDeliveryInfo._extras(json, 'additionalProperties'),
        ),
);

Map<String, dynamic> _$OrderDeliveryInfoToJson(OrderDeliveryInfo instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'deliveryTypeName': ?instance.deliveryTypeName,
      'address': ?instance.address,
      'deliveryDate': ?instance.deliveryDate,
      'estimatedDeliveryDate': ?instance.estimatedDeliveryDate,
      'deliveryDayOfWeek': ?instance.deliveryDayOfWeek,
      'deliveryTime': ?instance.deliveryTime,
      'deliveryNote': ?instance.deliveryNote,
      'metro': ?instance.metro,
      'workTime': ?instance.workTime,
      'conditions': ?instance.conditions,
      'storeDays': ?instance.storeDays,
      'latitude': ?instance.latitude,
      'longitude': ?instance.longitude,
      'phones': ?instance.phones,
      'photos': ?instance.photos,
      'routeDescription': ?instance.routeDescription,
      'metroColor': ?instance.metroColor,
      'phone': ?instance.phone,
      'image': ?instance.image,
      'description': ?instance.description,
      'paymentMethods': ?instance.paymentMethods,
      'withFitting': ?instance.withFitting,
      if (instance.courierInfo case final $value?)
        'courierInfo': OrderDeliveryInfo._write_courierInfo($value),
      if (instance.pickupInfo case final $value?)
        'pickupInfo': OrderDeliveryInfo._write_pickupInfo($value),
      if (instance.omniInfo case final $value?)
        'omniInfo': OrderDeliveryInfo._write_omniInfo($value),
    };
