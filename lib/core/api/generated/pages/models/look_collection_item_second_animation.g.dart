// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_collection_item_second_animation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaItem _$MediaItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['url', 'mediaType'],
    disallowNullValues: const ['url', 'mediaType'],
  );
  return MediaItem(
    url: json['url'] as String,
    mediaType: MediaItem._read_mediaType(json['mediaType']),
    additionalProperties:
        MediaItem._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaItem._readExtras(
            MediaItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaItemToJson(MediaItem instance) => <String, dynamic>{
  'url': instance.url,
  'mediaType': ?MediaItem._write_mediaType(instance.mediaType),
};
