// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'basket_recalc_dto_gift_card_apply_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardApplyResult _$GiftCardApplyResultFromJson(Map<String, dynamic> json) =>
    GiftCardApplyResult(
      orderPrice: GiftCardApplyResult._read_orderPrice(json['orderPrice']),
      giftCardAmount: GiftCardApplyResult._read_giftCardAmount(
        json['giftCardAmount'],
      ),
      error: !json.containsKey('error')
          ? null
          : GiftCardApplyResult._read_error(json['error']),
      additionalProperties:
          GiftCardApplyResult._extras(json, 'additionalProperties') == null
          ? const {}
          : GiftCardApplyResult._readExtras(
              GiftCardApplyResult._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$GiftCardApplyResultToJson(
  GiftCardApplyResult instance,
) => <String, dynamic>{
  'orderPrice': ?GiftCardApplyResult._write_orderPrice(instance.orderPrice),
  'giftCardAmount': ?GiftCardApplyResult._write_giftCardAmount(
    instance.giftCardAmount,
  ),
  if (instance.error case final $value?)
    'error': GiftCardApplyResult._write_error($value),
};
