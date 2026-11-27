// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basket_product_dto2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BasketProductDTO2 _$BasketProductDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'basketId',
      'productId',
      'price',
      'basePrice',
      'quantity',
      'name',
      'properties',
      'link',
      'picture',
      'delay',
      'canBuy',
    ],
    disallowNullValues: const [
      'basketId',
      'productId',
      'price',
      'basePrice',
      'quantity',
      'name',
      'properties',
      'link',
      'picture',
      'delay',
      'canBuy',
      'additionalInfo',
      'discountPrice',
      'totalPrice',
    ],
  );
  return BasketProductDTO2(
    basketId: BasketProductDTO2._read_basketId(json['basketId']),
    productId: BasketProductDTO2._read_productId(json['productId']),
    price: json['price'] as num,
    basePrice: json['basePrice'] as num,
    quantity: BasketProductDTO2._read_quantity(json['quantity']),
    name: json['name'] as String,
    properties: (json['properties'] as List<dynamic>)
        .map((e) => PropertyDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    link: json['link'] as String,
    picture: json['picture'] as String,
    delay: json['delay'] as bool,
    canBuy: json['canBuy'] as bool,
    additionalInfo: BasketProductDTO2._read_additionalInfo(
      json['additionalInfo'],
    ),
    discountPrice: json['discountPrice'] as num?,
    totalPrice: json['totalPrice'] as num?,
    additionalProperties:
        BasketProductDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : BasketProductDTO2._readExtras(
            BasketProductDTO2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BasketProductDTO2ToJson(BasketProductDTO2 instance) =>
    <String, dynamic>{
      'basketId': ?BasketProductDTO2._write_basketId(instance.basketId),
      'productId': ?BasketProductDTO2._write_productId(instance.productId),
      'price': instance.price,
      'basePrice': instance.basePrice,
      'quantity': ?BasketProductDTO2._write_quantity(instance.quantity),
      'name': instance.name,
      'properties': instance.properties.map((e) => e.toJson()).toList(),
      'link': instance.link,
      'picture': instance.picture,
      'delay': instance.delay,
      'canBuy': instance.canBuy,
      'additionalInfo': ?BasketProductDTO2._write_additionalInfo(
        instance.additionalInfo,
      ),
      'discountPrice': ?instance.discountPrice,
      'totalPrice': ?instance.totalPrice,
    };
