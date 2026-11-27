// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemDTO _$OrderItemDTOFromJson(Map<String, dynamic> json) {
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
  return OrderItemDTO(
    id: OrderItemDTO._read_id(json['id']),
    productId: OrderItemDTO._read_productId(json['productId']),
    quantity: OrderItemDTO._read_quantity(json['quantity']),
    name: json['name'] as String,
    price: json['price'] as num,
    basePrice: json['basePrice'] as num,
    url: json['url'] as String,
    pictureUrl: json['pictureUrl'] as String?,
    additionalProperties:
        OrderItemDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderItemDTO._readExtras(
            OrderItemDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderItemDTOToJson(OrderItemDTO instance) =>
    <String, dynamic>{
      'id': ?OrderItemDTO._write_id(instance.id),
      'productId': ?OrderItemDTO._write_productId(instance.productId),
      'quantity': ?OrderItemDTO._write_quantity(instance.quantity),
      'name': instance.name,
      'price': instance.price,
      'basePrice': instance.basePrice,
      'url': instance.url,
      'pictureUrl': ?instance.pictureUrl,
    };
