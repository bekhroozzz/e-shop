// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_selected_delivery_address2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LastSelectedDeliveryAddress _$LastSelectedDeliveryAddressFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'cityId', 'house'],
    disallowNullValues: const ['name', 'cityId', 'house'],
  );
  return LastSelectedDeliveryAddress(
    name: json['name'] as String,
    cityId: json['cityId'] as String,
    city: json['city'] as String?,
    street: json['street'] as String?,
    house: json['house'] as String,
    zipCode: json['zipCode'] as String?,
    streetId: json['streetId'] as String?,
    houseId: json['houseId'] as String?,
    apartment: json['apartment'] as String?,
    addressId: json['addressId'] as String?,
    porch: json['porch'] as String?,
    floor: json['floor'] as String?,
    additionalProperties:
        LastSelectedDeliveryAddress._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : LastSelectedDeliveryAddress._readExtras(
            LastSelectedDeliveryAddress._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LastSelectedDeliveryAddressToJson(
  LastSelectedDeliveryAddress instance,
) => <String, dynamic>{
  'name': instance.name,
  'cityId': instance.cityId,
  'city': ?instance.city,
  'street': ?instance.street,
  'house': instance.house,
  'zipCode': ?instance.zipCode,
  'streetId': ?instance.streetId,
  'houseId': ?instance.houseId,
  'apartment': ?instance.apartment,
  'addressId': ?instance.addressId,
  'porch': ?instance.porch,
  'floor': ?instance.floor,
};
