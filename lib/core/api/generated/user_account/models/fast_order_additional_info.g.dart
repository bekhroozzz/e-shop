// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fast_order_additional_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FastOrderAdditionalInfo _$FastOrderAdditionalInfoFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'interval',
      'subCode',
      'storageDate',
      'paymentEndDate',
      'paymentLink',
      'totalPrice',
      'deliveryPrice',
      'paymentCode',
    ],
    disallowNullValues: const [
      'interval',
      'subCode',
      'storageDate',
      'paymentEndDate',
      'paymentLink',
      'totalPrice',
      'deliveryPrice',
      'paymentCode',
    ],
  );
  return FastOrderAdditionalInfo(
    interval: FastOrderDeliveryInterval.fromJson(
      json['interval'] as Map<String, dynamic>,
    ),
    subCode: json['subCode'] as String,
    storageDate: json['storageDate'] as String,
    paymentEndDate: FastOrderAdditionalInfo._read_paymentEndDate(
      json['paymentEndDate'],
    ),
    paymentLink: json['paymentLink'] as String,
    totalPrice: json['totalPrice'] as num,
    deliveryPrice: json['deliveryPrice'] as num,
    paymentCode: json['paymentCode'] as String,
    additionalProperties:
        FastOrderAdditionalInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : FastOrderAdditionalInfo._readExtras(
            FastOrderAdditionalInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FastOrderAdditionalInfoToJson(
  FastOrderAdditionalInfo instance,
) => <String, dynamic>{
  'interval': instance.interval.toJson(),
  'subCode': instance.subCode,
  'storageDate': instance.storageDate,
  'paymentEndDate': ?FastOrderAdditionalInfo._write_paymentEndDate(
    instance.paymentEndDate,
  ),
  'paymentLink': instance.paymentLink,
  'totalPrice': instance.totalPrice,
  'deliveryPrice': instance.deliveryPrice,
  'paymentCode': instance.paymentCode,
};
