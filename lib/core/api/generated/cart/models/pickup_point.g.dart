// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pickup_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickupPoint _$PickupPointFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'name',
      'deliveryService',
      'id',
      'latitude',
      'longitude',
      'address',
    ],
    disallowNullValues: const [
      'name',
      'deliveryService',
      'id',
      'latitude',
      'longitude',
      'address',
      'services',
      'additionalInfo',
      'productIdQuantityMap',
      'productStocks',
      'productImages',
      'selected',
    ],
  );
  return PickupPoint(
    name: json['name'] as String,
    deliveryService: json['deliveryService'] as String,
    id: json['id'] as String,
    latitude: json['latitude'] as num,
    longitude: json['longitude'] as num,
    address: json['address'] as String,
    tkName: json['tkName'] as String?,
    isTryonAllowed: json['isTryonAllowed'] as bool?,
    isRejectionAllowed: json['isRejectionAllowed'] as bool?,
    is24hours: json['is24hours'] as bool?,
    hasHorizon: json['hasHorizon'] as bool?,
    workTime: json['workTime'] as String?,
    cashEnabled: json['cashEnabled'] as bool?,
    services: (json['services'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    availableOffers: PickupPoint._read_availableOffers(json['availableOffers']),
    additionalInfo: (json['additionalInfo'] as Map<String, dynamic>?)?.map(
      (k, e) => MapEntry(k, e as String?),
    ),
    productIdQuantityMap: PickupPoint._read_productIdQuantityMap(
      json['productIdQuantityMap'],
    ),
    productStocks: PickupPoint._read_productStocks(json['productStocks']),
    productImages: (json['productImages'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    productsWithLessThanTwoOffers:
        PickupPoint._read_productsWithLessThanTwoOffers(
          json['productsWithLessThanTwoOffers'],
        ),
    selected: json['selected'] as bool?,
    price: PickupPoint._read_price(json['price']),
    availableOffersByShop: PickupPoint._read_availableOffersByShop(
      json['availableOffersByShop'],
    ),
    additionalProperties:
        PickupPoint._extras(json, 'additionalProperties') == null
        ? const {}
        : PickupPoint._readExtras(
            PickupPoint._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PickupPointToJson(
  PickupPoint instance,
) => <String, dynamic>{
  'name': instance.name,
  'deliveryService': instance.deliveryService,
  'id': instance.id,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'address': instance.address,
  'tkName': ?instance.tkName,
  'isTryonAllowed': ?instance.isTryonAllowed,
  'isRejectionAllowed': ?instance.isRejectionAllowed,
  'is24hours': ?instance.is24hours,
  'hasHorizon': ?instance.hasHorizon,
  'workTime': ?instance.workTime,
  'cashEnabled': ?instance.cashEnabled,
  'services': ?instance.services,
  'availableOffers': ?PickupPoint._write_availableOffers(
    instance.availableOffers,
  ),
  'additionalInfo': ?instance.additionalInfo,
  'productIdQuantityMap': ?PickupPoint._write_productIdQuantityMap(
    instance.productIdQuantityMap,
  ),
  'productStocks': ?PickupPoint._write_productStocks(instance.productStocks),
  'productImages': ?instance.productImages,
  'productsWithLessThanTwoOffers':
      ?PickupPoint._write_productsWithLessThanTwoOffers(
        instance.productsWithLessThanTwoOffers,
      ),
  'selected': ?instance.selected,
  'price': ?PickupPoint._write_price(instance.price),
  'availableOffersByShop': ?PickupPoint._write_availableOffersByShop(
    instance.availableOffersByShop,
  ),
};
