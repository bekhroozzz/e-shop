// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promotions_for_accrual_bonuses_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromotionsForAccrualBonusesResponse
_$PromotionsForAccrualBonusesResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['data', 'awardedPoints'],
    disallowNullValues: const ['data', 'awardedPoints'],
  );
  return PromotionsForAccrualBonusesResponse(
    data: CustomerInfoResponse.fromJson(json['data'] as Map<String, dynamic>),
    awardedPoints: PromotionsForAccrualBonusesResponse._read_awardedPoints(
      json['awardedPoints'],
    ),
    additionalProperties:
        PromotionsForAccrualBonusesResponse._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : PromotionsForAccrualBonusesResponse._readExtras(
            PromotionsForAccrualBonusesResponse._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$PromotionsForAccrualBonusesResponseToJson(
  PromotionsForAccrualBonusesResponse instance,
) => <String, dynamic>{
  'data': instance.data.toJson(),
  'awardedPoints': ?PromotionsForAccrualBonusesResponse._write_awardedPoints(
    instance.awardedPoints,
  ),
};
