// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'podeli_payment_schedule_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PodeliPaymentScheduleResponse _$PodeliPaymentScheduleResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['paymentSchedule'],
    disallowNullValues: const ['paymentSchedule'],
  );
  return PodeliPaymentScheduleResponse(
    paymentSchedule: (json['paymentSchedule'] as List<dynamic>)
        .map((e) => PodeliPaymentSchedule.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        PodeliPaymentScheduleResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : PodeliPaymentScheduleResponse._readExtras(
            PodeliPaymentScheduleResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PodeliPaymentScheduleResponseToJson(
  PodeliPaymentScheduleResponse instance,
) => <String, dynamic>{
  'paymentSchedule': instance.paymentSchedule.map((e) => e.toJson()).toList(),
};
