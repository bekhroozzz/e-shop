// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dolyame_payment_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DolyamePaymentSchedule _$DolyamePaymentScheduleFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['paymentNumber', 'paymentDate', 'paymentAmount'],
    disallowNullValues: const ['paymentNumber', 'paymentDate', 'paymentAmount'],
  );
  return DolyamePaymentSchedule(
    paymentNumber: json['paymentNumber'] as String,
    paymentDate: json['paymentDate'] as String,
    paymentAmount: json['paymentAmount'] as num,
    additionalProperties:
        DolyamePaymentSchedule._extras(json, 'additionalProperties') == null
        ? const {}
        : DolyamePaymentSchedule._readExtras(
            DolyamePaymentSchedule._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DolyamePaymentScheduleToJson(
  DolyamePaymentSchedule instance,
) => <String, dynamic>{
  'paymentNumber': instance.paymentNumber,
  'paymentDate': instance.paymentDate,
  'paymentAmount': instance.paymentAmount,
};
