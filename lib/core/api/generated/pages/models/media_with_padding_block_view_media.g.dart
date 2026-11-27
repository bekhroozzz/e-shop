// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_with_padding_block_view_media.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaPair _$MediaPairFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['web', 'mobile']);
  return MediaPair(
    web: MediaPair._read_web(json['web']),
    mobile: MediaPair._read_mobile(json['mobile']),
    additionalProperties:
        MediaPair._extras(json, 'additionalProperties') == null
        ? const {}
        : MediaPair._readExtras(
            MediaPair._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MediaPairToJson(MediaPair instance) => <String, dynamic>{
  'web': MediaPair._write_web(instance.web),
  'mobile': MediaPair._write_mobile(instance.mobile),
};
