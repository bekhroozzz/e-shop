// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dolyame_payment_schedule_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DolyamePaymentScheduleResponse _$DolyamePaymentScheduleResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['paymentSchedule'],
    disallowNullValues: const ['paymentSchedule'],
  );
  return DolyamePaymentScheduleResponse(
    paymentSchedule: (json['paymentSchedule'] as List<dynamic>)
        .map((e) => DolyamePaymentSchedule.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        DolyamePaymentScheduleResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : DolyamePaymentScheduleResponse._readExtras(
            DolyamePaymentScheduleResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$DolyamePaymentScheduleResponseToJson(
  DolyamePaymentScheduleResponse instance,
) => <String, dynamic>{
  'paymentSchedule': instance.paymentSchedule.map((e) => e.toJson()).toList(),
};
