// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_dto3.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemDTO3 _$OrderItemDTO3FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'productId',
      'quantity',
      'name',
      'price',
      'basePrice',
      'url',
    ],
    disallowNullValues: const [
      'id',
      'productId',
      'quantity',
      'name',
      'price',
      'basePrice',
      'url',
      'pictureUrl',
    ],
  );
  return OrderItemDTO3(
    id: OrderItemDTO3._read_id(json['id']),
    productId: OrderItemDTO3._read_productId(json['productId']),
    quantity: OrderItemDTO3._read_quantity(json['quantity']),
    name: json['name'] as String,
    price: json['price'] as num,
    basePrice: json['basePrice'] as num,
    url: json['url'] as String,
    pictureUrl: json['pictureUrl'] as String?,
    additionalProperties:
        OrderItemDTO3._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderItemDTO3._readExtras(
            OrderItemDTO3._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderItemDTO3ToJson(OrderItemDTO3 instance) =>
    <String, dynamic>{
      'id': ?OrderItemDTO3._write_id(instance.id),
      'productId': ?OrderItemDTO3._write_productId(instance.productId),
      'quantity': ?OrderItemDTO3._write_quantity(instance.quantity),
      'name': instance.name,
      'price': instance.price,
      'basePrice': instance.basePrice,
      'url': instance.url,
      'pictureUrl': ?instance.pictureUrl,
    };
