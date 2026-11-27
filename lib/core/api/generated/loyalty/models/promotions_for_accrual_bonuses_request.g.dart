// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promotions_for_accrual_bonuses_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromotionsForAccrualBonusesRequest _$PromotionsForAccrualBonusesRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['link'],
    disallowNullValues: const ['link'],
  );
  return PromotionsForAccrualBonusesRequest(
    link: json['link'] as String,
    additionalProperties:
        PromotionsForAccrualBonusesRequest._extras(
              json,
              'additionalProperties',
            ) ==
            null
        ? const {}
        : PromotionsForAccrualBonusesRequest._readExtras(
            PromotionsForAccrualBonusesRequest._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$PromotionsForAccrualBonusesRequestToJson(
  PromotionsForAccrualBonusesRequest instance,
) => <String, dynamic>{'link': instance.link};
