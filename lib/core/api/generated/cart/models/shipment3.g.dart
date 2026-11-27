// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shipment3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Shipment3 _$Shipment3FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['deliveryCode', 'name', 'availableOffers'],
    disallowNullValues: const ['deliveryCode', 'name', 'availableOffers'],
  );
  return Shipment3(
    deliveryCode: json['deliveryCode'] as String,
    name: json['name'] as String,
    availableOffers: Shipment3._read_availableOffers(json['availableOffers']),
    price: json['price'] as String?,
    deliveryDate: json['deliveryDate'] as String?,
    additionalProperties:
        Shipment3._extras(json, 'additionalProperties') == null
        ? const {}
        : Shipment3._readExtras(
            Shipment3._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$Shipment3ToJson(Shipment3 instance) => <String, dynamic>{
  'deliveryCode': instance.deliveryCode,
  'name': instance.name,
  'availableOffers': ?Shipment3._write_availableOffers(
    instance.availableOffers,
  ),
  'price': ?instance.price,
  'deliveryDate': ?instance.deliveryDate,
};
