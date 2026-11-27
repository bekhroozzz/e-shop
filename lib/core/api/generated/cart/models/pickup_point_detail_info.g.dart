// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_point_detail_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupPointDetailInfo _$PickupPointDetailInfoFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'id',
      'latitude',
      'longitude',
      'address',
      'deliveryDateMin',
      'deliveryDateMax',
      'locationDescription',
      'metro',
      'workTime',
    ],
    disallowNullValues: const [
      'name',
      'id',
      'latitude',
      'longitude',
      'address',
      'deliveryDateMin',
      'deliveryDateMax',
      'locationDescription',
      'metro',
      'workTime',
      'additionalInfo',
      'intervals',
    ],
  );
  return PickupPointDetailInfo(
    name: json['name'] as String,
    deliveryService: json['deliveryService'] as String?,
    id: json['id'] as String,
    latitude: json['latitude'] as num,
    longitude: json['longitude'] as num,
    address: json['address'] as String,
    deliveryDateMin: json['deliveryDateMin'] as String,
    deliveryDateMax: json['deliveryDateMax'] as String,
    locationDescription: json['locationDescription'] as String,
    metro: json['metro'] as String,
    workTime: json['workTime'] as String,
    additionalInfo: json['additionalInfo'] as List<dynamic>?,
    isTryonAllowed: json['isTryonAllowed'] as bool?,
    isRejectionAllowed: json['isRejectionAllowed'] as bool?,
    is24hours: json['is24hours'] as bool?,
    hasHorizon: json['hasHorizon'] as bool?,
    storageDays: json['storageDays'] as String?,
    availableOffers: PickupPointDetailInfo._read_availableOffers(
      json['availableOffers'],
    ),
    storageDaysNumber: PickupPointDetailInfo._read_storageDaysNumber(
      json['storageDaysNumber'],
    ),
    storageMaxWaitingDays: PickupPointDetailInfo._read_storageMaxWaitingDays(
      json['storageMaxWaitingDays'],
    ),
    phoneNumbers: (json['phoneNumbers'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    routeDescription: json['routeDescription'] as String?,
    photos: (json['photos'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    intervals: (json['intervals'] as List<dynamic>?)
        ?.map((e) => PickupAvailableDay.fromJson(e as Map<String, dynamic>))
        .toList(),
    price: json['price'] as String?,
    subCode: json['subCode'] as String?,
    carrierId: json['carrierId'] as String?,
    payAttentionText: json['payAttentionText'] as String?,
    cashEnabled: json['cashEnabled'] as bool?,
    additionalProperties:
        PickupPointDetailInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupPointDetailInfo._readExtras(
            PickupPointDetailInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupPointDetailInfoToJson(
  PickupPointDetailInfo instance,
) => <String, dynamic>{
  'name': instance.name,
  'deliveryService': ?instance.deliveryService,
  'id': instance.id,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'address': instance.address,
  'deliveryDateMin': instance.deliveryDateMin,
  'deliveryDateMax': instance.deliveryDateMax,
  'locationDescription': instance.locationDescription,
  'metro': instance.metro,
  'workTime': instance.workTime,
  'additionalInfo': ?instance.additionalInfo,
  'isTryonAllowed': ?instance.isTryonAllowed,
  'isRejectionAllowed': ?instance.isRejectionAllowed,
  'is24hours': ?instance.is24hours,
  'hasHorizon': ?instance.hasHorizon,
  'storageDays': ?instance.storageDays,
  'availableOffers': ?PickupPointDetailInfo._write_availableOffers(
    instance.availableOffers,
  ),
  'storageDaysNumber': ?PickupPointDetailInfo._write_storageDaysNumber(
    instance.storageDaysNumber,
  ),
  'storageMaxWaitingDays': ?PickupPointDetailInfo._write_storageMaxWaitingDays(
    instance.storageMaxWaitingDays,
  ),
  'phoneNumbers': ?instance.phoneNumbers,
  'routeDescription': ?instance.routeDescription,
  'photos': ?instance.photos,
  'intervals': ?instance.intervals?.map((e) => e.toJson()).toList(),
  'price': ?instance.price,
  'subCode': ?instance.subCode,
  'carrierId': ?instance.carrierId,
  'payAttentionText': ?instance.payAttentionText,
  'cashEnabled': ?instance.cashEnabled,
};
