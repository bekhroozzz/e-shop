// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main_menu_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MainMenuResponse _$MainMenuResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['left', 'right'],
    disallowNullValues: const ['left', 'right'],
  );
  return MainMenuResponse(
    left: (json['left'] as List<dynamic>)
        .map((e) => MenuItem2.fromJson(e as Map<String, dynamic>))
        .toList(),
    right: (json['right'] as List<dynamic>)
        .map((e) => MenuItem2.fromJson(e as Map<String, dynamic>))
        .toList(),
    banners: (json['banners'] as List<dynamic>?)
        ?.map((e) => BannerItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        MainMenuResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : MainMenuResponse._readExtras(
            MainMenuResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MainMenuResponseToJson(MainMenuResponse instance) =>
    <String, dynamic>{
      'left': instance.left.map((e) => e.toJson()).toList(),
      'right': instance.right.map((e) => e.toJson()).toList(),
      'banners': ?instance.banners?.map((e) => e.toJson()).toList(),
    };
