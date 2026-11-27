// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_cart_product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShareCartProductDTO _$ShareCartProductDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'productId',
      'price',
      'basePrice',
      'quantity',
      'name',
      'properties',
      'link',
      'picture',
      'canBuy',
      'additionalInfo',
    ],
    disallowNullValues: const [
      'productId',
      'price',
      'basePrice',
      'quantity',
      'name',
      'properties',
      'link',
      'picture',
      'canBuy',
      'additionalInfo',
    ],
  );
  return ShareCartProductDTO(
    productId: ShareCartProductDTO._read_productId(json['productId']),
    price: json['price'] as num,
    basePrice: json['basePrice'] as num,
    quantity: ShareCartProductDTO._read_quantity(json['quantity']),
    name: json['name'] as String,
    properties: (json['properties'] as List<dynamic>)
        .map((e) => PropertyDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    link: json['link'] as String,
    picture: json['picture'] as String,
    canBuy: json['canBuy'] as bool,
    additionalInfo: json['additionalInfo'] as Map<String, dynamic>,
    additionalProperties:
        ShareCartProductDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : ShareCartProductDTO._readExtras(
            ShareCartProductDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ShareCartProductDTOToJson(
  ShareCartProductDTO instance,
) => <String, dynamic>{
  'productId': ?ShareCartProductDTO._write_productId(instance.productId),
  'price': instance.price,
  'basePrice': instance.basePrice,
  'quantity': ?ShareCartProductDTO._write_quantity(instance.quantity),
  'name': instance.name,
  'properties': instance.properties.map((e) => e.toJson()).toList(),
  'link': instance.link,
  'picture': instance.picture,
  'canBuy': instance.canBuy,
  'additionalInfo': instance.additionalInfo,
};
