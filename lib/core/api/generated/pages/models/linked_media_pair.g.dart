// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'linked_media_pair.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkedMediaPair _$LinkedMediaPairFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['web', 'mobile']);
  return LinkedMediaPair(
    link: json['link'] as String?,
    web: LinkedMediaPair._read_web(json['web']),
    mobile: LinkedMediaPair._read_mobile(json['mobile']),
    additionalProperties:
        LinkedMediaPair._extras(json, 'additionalProperties') == null
        ? const {}
        : LinkedMediaPair._readExtras(
            LinkedMediaPair._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LinkedMediaPairToJson(LinkedMediaPair instance) =>
    <String, dynamic>{
      'link': ?instance.link,
      'web': LinkedMediaPair._write_web(instance.web),
      'mobile': LinkedMediaPair._write_mobile(instance.mobile),
    };
