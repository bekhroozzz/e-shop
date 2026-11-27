// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_menu_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FileMenuDTO _$FileMenuDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type'],
    disallowNullValues: const ['type', 'useExt'],
  );
  return FileMenuDTO(
    type: json['type'] as String,
    path: json['path'] as String?,
    useExt: json['useExt'] as bool?,
    additionalProperties:
        FileMenuDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : FileMenuDTO._readExtras(
            FileMenuDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FileMenuDTOToJson(FileMenuDTO instance) =>
    <String, dynamic>{
      'type': instance.type,
      'path': ?instance.path,
      'useExt': ?instance.useExt,
    };
