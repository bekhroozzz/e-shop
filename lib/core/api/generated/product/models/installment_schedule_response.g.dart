// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'installment_schedule_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InstallmentScheduleResponse _$InstallmentScheduleResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['paymentNumber', 'paymentDate', 'paymentAmount'],
    disallowNullValues: const ['paymentNumber', 'paymentDate', 'paymentAmount'],
  );
  return InstallmentScheduleResponse(
    paymentNumber: json['paymentNumber'] as String,
    paymentDate: json['paymentDate'] as String,
    paymentAmount: json['paymentAmount'] as num,
    additionalProperties:
        InstallmentScheduleResponse._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : InstallmentScheduleResponse._readExtras(
            InstallmentScheduleResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InstallmentScheduleResponseToJson(
  InstallmentScheduleResponse instance,
) => <String, dynamic>{
  'paymentNumber': instance.paymentNumber,
  'paymentDate': instance.paymentDate,
  'paymentAmount': instance.paymentAmount,
};
