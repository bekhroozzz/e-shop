// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_denomination_limit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardDenominationLimit _$GiftCardDenominationLimitFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['min', 'max'],
    disallowNullValues: const ['min', 'max'],
  );
  return GiftCardDenominationLimit(
    min: GiftCardDenominationLimit._read_min(json['min']),
    max: GiftCardDenominationLimit._read_max(json['max']),
    additionalProperties:
        GiftCardDenominationLimit._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardDenominationLimit._readExtras(
            GiftCardDenominationLimit._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardDenominationLimitToJson(
  GiftCardDenominationLimit instance,
) => <String, dynamic>{
  'min': ?GiftCardDenominationLimit._write_min(instance.min),
  'max': ?GiftCardDenominationLimit._write_max(instance.max),
};
