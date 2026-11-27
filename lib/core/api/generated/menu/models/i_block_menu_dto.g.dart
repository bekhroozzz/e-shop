// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'i_block_menu_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IBlockMenuDTO _$IBlockMenuDTOFromJson(Map<String, dynamic> json) =>
    IBlockMenuDTO(
      code: json['code'] as String?,
      id: IBlockMenuDTO._read_id(json['id']),
      userFields: (json['userFields'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      additionalProperties:
          IBlockMenuDTO._extras(json, 'additionalProperties') == null
          ? const {}
          : IBlockMenuDTO._readExtras(
              IBlockMenuDTO._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$IBlockMenuDTOToJson(IBlockMenuDTO instance) =>
    <String, dynamic>{
      'code': ?instance.code,
      'id': ?IBlockMenuDTO._write_id(instance.id),
      'userFields': ?instance.userFields,
    };
