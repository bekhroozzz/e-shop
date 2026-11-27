// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_apply_result_error.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardApplyError _$GiftCardApplyErrorFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['text', 'type'],
    disallowNullValues: const ['text', 'type'],
  );
  return GiftCardApplyError(
    text: json['text'] as String,
    type: GiftCardApplyError._read_type(json['type']),
    additionalProperties:
        GiftCardApplyError._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardApplyError._readExtras(
            GiftCardApplyError._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardApplyErrorToJson(GiftCardApplyError instance) =>
    <String, dynamic>{
      'text': instance.text,
      'type': ?GiftCardApplyError._write_type(instance.type),
    };
