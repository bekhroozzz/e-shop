// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'podeli_payment_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PodeliPaymentSchedule _$PodeliPaymentScheduleFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'paymentNumber',
      'paymentDate',
      'paymentAmount',
      'statusName',
    ],
    disallowNullValues: const [
      'paymentNumber',
      'paymentDate',
      'paymentAmount',
      'statusName',
    ],
  );
  return PodeliPaymentSchedule(
    paymentNumber: json['paymentNumber'] as String,
    paymentDate: json['paymentDate'] as String,
    paymentAmount: json['paymentAmount'] as num,
    statusName: json['statusName'] as String,
    additionalProperties:
        PodeliPaymentSchedule._extras(json, 'additionalProperties') == null
        ? const {}
        : PodeliPaymentSchedule._readExtras(
            PodeliPaymentSchedule._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PodeliPaymentScheduleToJson(
  PodeliPaymentSchedule instance,
) => <String, dynamic>{
  'paymentNumber': instance.paymentNumber,
  'paymentDate': instance.paymentDate,
  'paymentAmount': instance.paymentAmount,
  'statusName': instance.statusName,
};
