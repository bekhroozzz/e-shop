// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_item_dto2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderItemDTO2 _$OrderItemDTO2FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'size',
      'color',
      'claimed',
      'unBought',
      'outOfStock',
      'id',
      'productId',
      'quantity',
      'name',
      'price',
      'basePrice',
      'url',
    ],
    disallowNullValues: const [
      'size',
      'color',
      'available',
      'disabled',
      'claimed',
      'unBought',
      'outOfStock',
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
  return OrderItemDTO2(
    size: json['size'] as String,
    color: json['color'] as String,
    available: json['available'] as bool?,
    disabled: json['disabled'] as bool?,
    claimed: json['claimed'] as bool,
    unBought: json['unBought'] as bool,
    outOfStock: json['outOfStock'] as bool,
    article: json['article'] as String?,
    status: json['status'] as String?,
    id: OrderItemDTO2._read_id(json['id']),
    productId: OrderItemDTO2._read_productId(json['productId']),
    quantity: OrderItemDTO2._read_quantity(json['quantity']),
    name: json['name'] as String,
    price: json['price'] as num,
    basePrice: json['basePrice'] as num,
    url: json['url'] as String,
    pictureUrl: json['pictureUrl'] as String?,
    additionalProperties:
        OrderItemDTO2._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderItemDTO2._readExtras(
            OrderItemDTO2._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderItemDTO2ToJson(OrderItemDTO2 instance) =>
    <String, dynamic>{
      'size': instance.size,
      'color': instance.color,
      'available': ?instance.available,
      'disabled': ?instance.disabled,
      'claimed': instance.claimed,
      'unBought': instance.unBought,
      'outOfStock': instance.outOfStock,
      'article': ?instance.article,
      'status': ?instance.status,
      'id': ?OrderItemDTO2._write_id(instance.id),
      'productId': ?OrderItemDTO2._write_productId(instance.productId),
      'quantity': ?OrderItemDTO2._write_quantity(instance.quantity),
      'name': instance.name,
      'price': instance.price,
      'basePrice': instance.basePrice,
      'url': instance.url,
      'pictureUrl': ?instance.pictureUrl,
    };
