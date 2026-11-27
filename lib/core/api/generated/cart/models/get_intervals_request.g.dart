// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_intervals_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetIntervalsRequest _$GetIntervalsRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deliveryTypes', 'city', 'fullAddress'],
    disallowNullValues: const ['deliveryTypes', 'city', 'fullAddress'],
  );
  return GetIntervalsRequest(
    deliveryTypes: (json['deliveryTypes'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    city: json['city'] as String,
    fullAddress: json['fullAddress'] as String,
    street: json['street'] as String?,
    cityId: json['cityId'] as String?,
    streetId: json['streetId'] as String?,
    building: json['building'] as String?,
    buildingId: json['buildingId'] as String?,
    additionalProperties:
        GetIntervalsRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : GetIntervalsRequest._readExtras(
            GetIntervalsRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GetIntervalsRequestToJson(
  GetIntervalsRequest instance,
) => <String, dynamic>{
  'deliveryTypes': instance.deliveryTypes,
  'city': instance.city,
  'fullAddress': instance.fullAddress,
  'street': ?instance.street,
  'cityId': ?instance.cityId,
  'streetId': ?instance.streetId,
  'building': ?instance.building,
  'buildingId': ?instance.buildingId,
};
