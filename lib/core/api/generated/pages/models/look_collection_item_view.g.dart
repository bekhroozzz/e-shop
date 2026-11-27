// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_collection_item_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LookCollectionItemView _$LookCollectionItemViewFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['url', 'media'],
    disallowNullValues: const ['url', 'media'],
  );
  return LookCollectionItemView(
    url: json['url'] as String,
    media: (json['media'] as List<dynamic>)
        .map((e) => MediaItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        LookCollectionItemView._extras(json, 'additionalProperties') == null
        ? const {}
        : LookCollectionItemView._readExtras(
            LookCollectionItemView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LookCollectionItemViewToJson(
  LookCollectionItemView instance,
) => <String, dynamic>{
  'url': instance.url,
  'media': instance.media.map((e) => e.toJson()).toList(),
};
