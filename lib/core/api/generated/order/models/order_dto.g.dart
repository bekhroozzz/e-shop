// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderDTO _$OrderDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'canCancel',
      'canRepeat',
      'canProlong',
      'statusProgress',
      'paymentInfo',
      'receipts',
      'discountPrice',
      'giftCardPayedAmount',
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
    disallowNullValues: const [
      'canCancel',
      'canRepeat',
      'canProlong',
      'statusProgress',
      'paymentInfo',
      'receipts',
      'discountPrice',
      'giftCardPayedAmount',
      'online',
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
  return OrderDTO(
    canCancel: json['canCancel'] as bool,
    canRepeat: json['canRepeat'] as bool,
    canProlong: json['canProlong'] as bool,
    statusProgress: OrderStatusProgress.fromJson(
      json['statusProgress'] as Map<String, dynamic>,
    ),
    deliveryInfo: !json.containsKey('deliveryInfo')
        ? null
        : OrderDTO._read_deliveryInfo(json['deliveryInfo']),
    paymentInfo: OrderPaymentInfo.fromJson(
      json['paymentInfo'] as Map<String, dynamic>,
    ),
    receipts: (json['receipts'] as List<dynamic>)
        .map((e) => OrderReceipt.fromJson(e as Map<String, dynamic>))
        .toList(),
    discountPrice: OrderDTO._read_discountPrice(json['discountPrice']),
    giftCardPayedAmount: OrderDTO._read_giftCardPayedAmount(
      json['giftCardPayedAmount'],
    ),
    cancelReason: json['cancelReason'] as String?,
    trackingLink: json['trackingLink'] as String?,
    deliveryCode: json['deliveryCode'] as String?,
    online: json['online'] as bool?,
    addBonus: json['addBonus'] as String?,
    timer: json['timer'] as String?,
    giftCardData: !json.containsKey('giftCardData')
        ? null
        : OrderDTO._read_giftCardData(json['giftCardData']),
    paymentQrCodeLink: json['paymentQrCodeLink'] as String?,
    id: OrderDTO._read_id(json['id']),
    accountNumber: json['accountNumber'] as String,
    payed: json['payed'] as bool,
    dateCreated: json['dateCreated'] as String,
    dateUpdated: json['dateUpdated'] as String,
    deliveryName: json['deliveryName'] as String,
    deliveryId: OrderDTO._read_deliveryId(json['deliveryId']),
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
        .map((e) => OrderItemDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    statusColor: json['statusColor'] as String,
    paymentLink: json['paymentLink'] as String,
    address: json['address'] as String,
    statusId: json['statusId'] as String,
    additionalProperties: OrderDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderDTO._readExtras(OrderDTO._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$OrderDTOToJson(OrderDTO instance) => <String, dynamic>{
  'canCancel': instance.canCancel,
  'canRepeat': instance.canRepeat,
  'canProlong': instance.canProlong,
  'statusProgress': instance.statusProgress.toJson(),
  if (instance.deliveryInfo case final $value?)
    'deliveryInfo': OrderDTO._write_deliveryInfo($value),
  'paymentInfo': instance.paymentInfo.toJson(),
  'receipts': instance.receipts.map((e) => e.toJson()).toList(),
  'discountPrice': ?OrderDTO._write_discountPrice(instance.discountPrice),
  'giftCardPayedAmount': ?OrderDTO._write_giftCardPayedAmount(
    instance.giftCardPayedAmount,
  ),
  'cancelReason': ?instance.cancelReason,
  'trackingLink': ?instance.trackingLink,
  'deliveryCode': ?instance.deliveryCode,
  'online': ?instance.online,
  'addBonus': ?instance.addBonus,
  'timer': ?instance.timer,
  if (instance.giftCardData case final $value?)
    'giftCardData': OrderDTO._write_giftCardData($value),
  'paymentQrCodeLink': ?instance.paymentQrCodeLink,
  'id': ?OrderDTO._write_id(instance.id),
  'accountNumber': instance.accountNumber,
  'payed': instance.payed,
  'dateCreated': instance.dateCreated,
  'dateUpdated': instance.dateUpdated,
  'deliveryName': instance.deliveryName,
  'deliveryId': ?OrderDTO._write_deliveryId(instance.deliveryId),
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
  'statusColor': instance.statusColor,
  'paymentLink': instance.paymentLink,
  'address': instance.address,
  'statusId': instance.statusId,
};
