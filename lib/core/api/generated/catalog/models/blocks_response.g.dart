// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocks_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlocksResponse _$BlocksResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['blocks'],
    disallowNullValues: const ['blocks'],
  );
  return BlocksResponse(
    blocks: (json['blocks'] as List<dynamic>)
        .map((e) => ProductBlock.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        BlocksResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : BlocksResponse._readExtras(
            BlocksResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BlocksResponseToJson(BlocksResponse instance) =>
    <String, dynamic>{
      'blocks': instance.blocks.map((e) => e.toJson()).toList(),
    };
