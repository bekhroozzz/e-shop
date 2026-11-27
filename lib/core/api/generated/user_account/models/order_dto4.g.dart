// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto4.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDTO4 _$OrderDTO4FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'accountNumber',
      'payed',
      'dateCreated',
      'dateUpdated',
      'deliveryName',
      'paymentName',
      'paymentCode',
      'statusName',
      'buyerData',
      'descriptionStatus',
      'price',
      'totalPrice',
      'deliveryPrice',
      'completed',
      'items',
    ],
    disallowNullValues: const [
      'id',
      'accountNumber',
      'payed',
      'dateCreated',
      'dateUpdated',
      'deliveryName',
      'paymentName',
      'paymentCode',
      'statusName',
      'buyerData',
      'descriptionStatus',
      'price',
      'totalPrice',
      'deliveryPrice',
      'completed',
      'items',
      'statusColor',
      'paymentLink',
      'address',
      'statusId',
    ],
  );
  return OrderDTO4(
    id: OrderDTO4._read_id(json['id']),
    accountNumber: json['accountNumber'] as String,
    payed: json['payed'] as bool,
    dateCreated: json['dateCreated'] as String,
    dateUpdated: json['dateUpdated'] as String,
    deliveryName: json['deliveryName'] as String,
    deliveryId: OrderDTO4._read_deliveryId(json['deliveryId']),
    paymentName: json['paymentName'] as String,
    paymentCode: json['paymentCode'] as String,
    statusName: json['statusName'] as String,
    buyerData: Map<String, String>.from(json['buyerData'] as Map),
    descriptionStatus: json['descriptionStatus'] as String,
    price: json['price'] as num,
    totalPrice: json['totalPrice'] as num,
    deliveryPrice: json['deliveryPrice'] as num,
    completed: json['completed'] as bool,
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderItemDTO3.fromJson(e as Map<String, dynamic>))
        .toList(),
    statusColor: json['statusColor'] as String?,
    paymentLink: json['paymentLink'] as String?,
    address: json['address'] as String?,
    statusId: json['statusId'] as String?,
    additionalProperties:
        OrderDTO4._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderDTO4._readExtras(
            OrderDTO4._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderDTO4ToJson(OrderDTO4 instance) => <String, dynamic>{
  'id': ?OrderDTO4._write_id(instance.id),
  'accountNumber': instance.accountNumber,
  'payed': instance.payed,
  'dateCreated': instance.dateCreated,
  'dateUpdated': instance.dateUpdated,
  'deliveryName': instance.deliveryName,
  'deliveryId': ?OrderDTO4._write_deliveryId(instance.deliveryId),
  'paymentName': instance.paymentName,
  'paymentCode': instance.paymentCode,
  'statusName': instance.statusName,
  'buyerData': instance.buyerData,
  'descriptionStatus': instance.descriptionStatus,
  'price': instance.price,
  'totalPrice': instance.totalPrice,
  'deliveryPrice': instance.deliveryPrice,
  'completed': instance.completed,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'statusColor': ?instance.statusColor,
  'paymentLink': ?instance.paymentLink,
  'address': ?instance.address,
  'statusId': ?instance.statusId,
};
