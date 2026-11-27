// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_payment_installment_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductPaymentInstallmentResponse _$ProductPaymentInstallmentResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['paymentType', 'paymentName', 'schedule', 'limit'],
    disallowNullValues: const [
      'paymentType',
      'paymentName',
      'schedule',
      'limit',
    ],
  );
  return ProductPaymentInstallmentResponse(
    paymentType: json['paymentType'] as String,
    paymentName: json['paymentName'] as String,
    schedule: (json['schedule'] as List<dynamic>)
        .map(
          (e) =>
              InstallmentScheduleResponse.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    limit: ProductPaymentInstallmentResponse._read_limit(json['limit']),
    additionalProperties:
        ProductPaymentInstallmentResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : ProductPaymentInstallmentResponse._readExtras(
            ProductPaymentInstallmentResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$ProductPaymentInstallmentResponseToJson(
  ProductPaymentInstallmentResponse instance,
) => <String, dynamic>{
  'paymentType': instance.paymentType,
  'paymentName': instance.paymentName,
  'schedule': instance.schedule.map((e) => e.toJson()).toList(),
  'limit': ?ProductPaymentInstallmentResponse._write_limit(instance.limit),
};
