// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Delivery2 _$Delivery2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'id', 'dateFrom', 'dateTo', 'price'],
    disallowNullValues: const [
      'name',
      'id',
      'dateFrom',
      'dateTo',
      'price',
      'availableOffers',
      'shipments',
      'selected',
      'hasMultiplePickupPoints',
    ],
  );
  return Delivery2(
    name: json['name'] as String,
    description: json['description'] as String?,
    id: Delivery2._read_id(json['id']),
    dateFrom: json['dateFrom'] as String,
    dateTo: json['dateTo'] as String,
    price: Delivery2._read_price(json['price']),
    code: json['code'] as String?,
    pickupPoints: (json['pickupPoints'] as List<dynamic>?)
        ?.map((e) => PickupPoint.fromJson(e as Map<String, dynamic>))
        .toList(),
    availableOffers: Delivery2._read_availableOffers(json['availableOffers']),
    subCode: json['subCode'] as String?,
    shipments: (json['shipments'] as List<dynamic>?)
        ?.map((e) => Shipment3.fromJson(e as Map<String, dynamic>))
        .toList(),
    selected: json['selected'] as bool?,
    productIdQuantityMap: Delivery2._read_productIdQuantityMap(
      json['productIdQuantityMap'],
    ),
    hasMultiplePickupPoints: json['hasMultiplePickupPoints'] as bool?,
    term: json['term'] as String?,
    payAttentionText: json['payAttentionText'] as String?,
    additionalProperties:
        Delivery2._extras(json, 'additionalProperties') == null
        ? const {}
        : Delivery2._readExtras(
            Delivery2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Delivery2ToJson(Delivery2 instance) => <String, dynamic>{
  'name': instance.name,
  'description': ?instance.description,
  'id': ?Delivery2._write_id(instance.id),
  'dateFrom': instance.dateFrom,
  'dateTo': instance.dateTo,
  'price': ?Delivery2._write_price(instance.price),
  'code': ?instance.code,
  'pickupPoints': ?instance.pickupPoints?.map((e) => e.toJson()).toList(),
  'availableOffers': ?Delivery2._write_availableOffers(
    instance.availableOffers,
  ),
  'subCode': ?instance.subCode,
  'shipments': ?instance.shipments?.map((e) => e.toJson()).toList(),
  'selected': ?instance.selected,
  'productIdQuantityMap': ?Delivery2._write_productIdQuantityMap(
    instance.productIdQuantityMap,
  ),
  'hasMultiplePickupPoints': ?instance.hasMultiplePickupPoints,
  'term': ?instance.term,
  'payAttentionText': ?instance.payAttentionText,
};
