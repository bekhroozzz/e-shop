// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_card_order_create_response_design.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftCardDesign _$GiftCardDesignFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'image', 'invertColor'],
    disallowNullValues: const ['id', 'image', 'invertColor'],
  );
  return GiftCardDesign(
    id: json['id'] as String,
    image: json['image'] as String,
    invertColor: json['invertColor'] as bool,
    additionalProperties:
        GiftCardDesign._extras(json, 'additionalProperties') == null
        ? const {}
        : GiftCardDesign._readExtras(
            GiftCardDesign._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GiftCardDesignToJson(GiftCardDesign instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'invertColor': instance.invertColor,
    };
