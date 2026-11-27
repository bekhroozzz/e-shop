// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_menu_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PageMenuItem _$PageMenuItemFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['title', 'url']);
  return PageMenuItem(
    title: json['title'] as String?,
    url: json['url'] as String?,
    additionalProperties:
        PageMenuItem._extras(json, 'additionalProperties') == null
        ? const {}
        : PageMenuItem._readExtras(
            PageMenuItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PageMenuItemToJson(PageMenuItem instance) =>
    <String, dynamic>{'title': ?instance.title, 'url': ?instance.url};
