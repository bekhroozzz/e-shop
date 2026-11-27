// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'full_menu_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FullMenuResponse _$FullMenuResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['header'],
    disallowNullValues: const ['header'],
  );
  return FullMenuResponse(
    header: MainMenuResponse.fromJson(json['header'] as Map<String, dynamic>),
    footer: (json['footer'] as List<dynamic>?)
        ?.map((e) => PageMenuType.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        FullMenuResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : FullMenuResponse._readExtras(
            FullMenuResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FullMenuResponseToJson(FullMenuResponse instance) =>
    <String, dynamic>{
      'header': instance.header.toJson(),
      'footer': ?instance.footer?.map((e) => e.toJson()).toList(),
    };
