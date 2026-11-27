// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_info_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerInfoResponse _$CustomerInfoResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['charge', 'points', 'cardNumber'],
    disallowNullValues: const [
      'charge',
      'points',
      'cardNumber',
      'buyAmount',
      'level',
    ],
  );
  return CustomerInfoResponse(
    charge: json['charge'] as num,
    points: json['points'] as num,
    cardNumber: json['cardNumber'] as String,
    buyAmount: CustomerInfoResponse._read_buyAmount(json['buyAmount']),
    toNextLevel: CustomerInfoResponse._read_toNextLevel(json['toNextLevel']),
    level: json['level'] as String?,
    nextLevelCharge: CustomerInfoResponse._read_nextLevelCharge(
      json['nextLevelCharge'],
    ),
    remainToNextLevel: CustomerInfoResponse._read_remainToNextLevel(
      json['remainToNextLevel'],
    ),
    additionalProperties:
        CustomerInfoResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : CustomerInfoResponse._readExtras(
            CustomerInfoResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CustomerInfoResponseToJson(
  CustomerInfoResponse instance,
) => <String, dynamic>{
  'charge': instance.charge,
  'points': instance.points,
  'cardNumber': instance.cardNumber,
  'buyAmount': ?CustomerInfoResponse._write_buyAmount(instance.buyAmount),
  'toNextLevel': ?CustomerInfoResponse._write_toNextLevel(instance.toNextLevel),
  'level': ?instance.level,
  'nextLevelCharge': ?CustomerInfoResponse._write_nextLevelCharge(
    instance.nextLevelCharge,
  ),
  'remainToNextLevel': ?CustomerInfoResponse._write_remainToNextLevel(
    instance.remainToNextLevel,
  ),
};
