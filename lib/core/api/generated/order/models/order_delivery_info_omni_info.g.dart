// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_delivery_info_omni_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OmniInfo _$OmniInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'address', 'workTime'],
    disallowNullValues: const ['name', 'address', 'workTime'],
  );
  return OmniInfo(
    name: json['name'] as String,
    metro: json['metro'] as String?,
    metroColor: json['metroColor'] as String?,
    address: json['address'] as String,
    workTime: json['workTime'] as String,
    storeDays: json['storeDays'] as String?,
    latitude: json['latitude'] as num?,
    longitude: json['longitude'] as num?,
    phone: json['phone'] as String?,
    image: json['image'] as String?,
    description: json['description'] as String?,
    paymentMethods: json['paymentMethods'] as String?,
    additionalProperties: OmniInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : OmniInfo._readExtras(OmniInfo._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$OmniInfoToJson(OmniInfo instance) => <String, dynamic>{
  'name': instance.name,
  'metro': ?instance.metro,
  'metroColor': ?instance.metroColor,
  'address': instance.address,
  'workTime': instance.workTime,
  'storeDays': ?instance.storeDays,
  'latitude': ?instance.latitude,
  'longitude': ?instance.longitude,
  'phone': ?instance.phone,
  'image': ?instance.image,
  'description': ?instance.description,
  'paymentMethods': ?instance.paymentMethods,
};
