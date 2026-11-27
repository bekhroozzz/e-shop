// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardRequest _$GiftCardRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['cardId', 'code'],
    disallowNullValues: const ['cardId', 'code'],
  );
  return GiftCardRequest(
    cardId: json['cardId'] as String,
    code: json['code'] as String,
    additionalProperties:
        GiftCardRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardRequest._readExtras(
            GiftCardRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardRequestToJson(GiftCardRequest instance) =>
    <String, dynamic>{'cardId': instance.cardId, 'code': instance.code};
