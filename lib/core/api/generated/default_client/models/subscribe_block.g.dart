// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscribe_block.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscribeBlock _$SubscribeBlockFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'textColor',
      'title',
      'subTitle',
      'preBottomText',
      'bottomText',
    ],
    disallowNullValues: const [
      'textColor',
      'title',
      'subTitle',
      'preBottomText',
      'bottomText',
    ],
  );
  return SubscribeBlock(
    image: !json.containsKey('image')
        ? null
        : SubscribeBlock._read_image(json['image']),
    textColor: json['textColor'] as String,
    title: json['title'] as String,
    subTitle: json['subTitle'] as String,
    preBottomText: json['preBottomText'] as String,
    bottomText: json['bottomText'] as String,
    imageMob: !json.containsKey('imageMob')
        ? null
        : SubscribeBlock._read_imageMob(json['imageMob']),
    additionalProperties:
        SubscribeBlock._extras(json, 'additionalProperties') == null
        ? const {}
        : SubscribeBlock._readExtras(
            SubscribeBlock._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SubscribeBlockToJson(SubscribeBlock instance) =>
    <String, dynamic>{
      if (instance.image case final $value?)
        'image': SubscribeBlock._write_image($value),
      'textColor': instance.textColor,
      'title': instance.title,
      'subTitle': instance.subTitle,
      'preBottomText': instance.preBottomText,
      'bottomText': instance.bottomText,
      if (instance.imageMob case final $value?)
        'imageMob': SubscribeBlock._write_imageMob($value),
    };
