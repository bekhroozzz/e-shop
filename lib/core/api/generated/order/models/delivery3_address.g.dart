// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery3_address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'zipcode',
      'addressText',
      'region',
      'city',
      'street',
      'house',
    ],
    disallowNullValues: const [
      'zipcode',
      'addressText',
      'region',
      'city',
      'house',
    ],
  );
  return Address(
    zipcode: json['zipcode'] as String,
    addressText: json['addressText'] as String,
    region: json['region'] as String,
    city: json['city'] as String,
    street: json['street'] as String?,
    house: json['house'] as String,
    cityId: json['cityId'] as String?,
    streetId: json['streetId'] as String?,
    houseId: json['houseId'] as String?,
    kladr: json['kladr'] as String?,
    porch: json['porch'] as String?,
    floor: json['floor'] as String?,
    apartment: json['apartment'] as String?,
    additionalProperties: Address._extras(json, 'additionalProperties') == null
        ? const {}
        : Address._readExtras(Address._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
  'zipcode': instance.zipcode,
  'addressText': instance.addressText,
  'region': instance.region,
  'city': instance.city,
  'street': instance.street,
  'house': instance.house,
  'cityId': ?instance.cityId,
  'streetId': ?instance.streetId,
  'houseId': ?instance.houseId,
  'kladr': ?instance.kladr,
  'porch': ?instance.porch,
  'floor': ?instance.floor,
  'apartment': ?instance.apartment,
};
