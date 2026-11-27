// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'two_photos_with_padding_block_view_padding.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockPadding _$BlockPaddingFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['mobile', 'desktop'],
    disallowNullValues: const ['mobile', 'desktop'],
  );
  return BlockPadding(
    mobile: BlockPadding._read_mobile(json['mobile']),
    desktop: BlockPadding._read_desktop(json['desktop']),
    additionalProperties:
        BlockPadding._extras(json, 'additionalProperties') == null
        ? const {}
        : BlockPadding._readExtras(
            BlockPadding._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlockPaddingToJson(BlockPadding instance) =>
    <String, dynamic>{
      'mobile': ?BlockPadding._write_mobile(instance.mobile),
      'desktop': ?BlockPadding._write_desktop(instance.desktop),
    };
