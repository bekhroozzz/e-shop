// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Shop _$ShopFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'workTime', 'address', 'isOpen'],
    disallowNullValues: const [
      'id',
      'name',
      'workTime',
      'address',
      'xmlId',
      'lat',
      'lon',
      'open',
      'additionalInfo',
      'isOpen',
    ],
  );
  return Shop(
    id: Shop._read_id(json['id']),
    name: json['name'] as String,
    workTime: (json['workTime'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    phone: json['phone'] as String?,
    description: json['description'] as String?,
    address: json['address'] as String,
    xmlId: json['xmlId'] as String?,
    lat: json['lat'] as num?,
    lon: json['lon'] as num?,
    city: !json.containsKey('city') ? null : Shop._read_city(json['city']),
    open: json['open'] as bool?,
    metro: json['metro'] as String?,
    status: Shop._read_status(json['status']),
    email: json['email'] as String?,
    code: json['code'] as String?,
    name1c: json['name1c'] as String?,
    additionalInfo: Shop._read_additionalInfo(json['additionalInfo']),
    isOpen: json['isOpen'] as bool,
    additionalProperties: Shop._extras(json, 'additionalProperties') == null
        ? const {}
        : Shop._readExtras(Shop._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ShopToJson(Shop instance) => <String, dynamic>{
  'id': ?Shop._write_id(instance.id),
  'name': instance.name,
  'workTime': instance.workTime,
  'phone': ?instance.phone,
  'description': ?instance.description,
  'address': instance.address,
  'xmlId': ?instance.xmlId,
  'lat': ?instance.lat,
  'lon': ?instance.lon,
  if (instance.city case final $value?) 'city': Shop._write_city($value),
  'open': ?instance.open,
  'metro': ?instance.metro,
  'status': ?Shop._write_status(instance.status),
  'email': ?instance.email,
  'code': ?instance.code,
  'name1c': ?instance.name1c,
  'additionalInfo': ?Shop._write_additionalInfo(instance.additionalInfo),
  'isOpen': instance.isOpen,
};
