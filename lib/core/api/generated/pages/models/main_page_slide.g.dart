// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main_page_slide.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MainPageSlide _$MainPageSlideFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['page', 'name', 'next', 'previous'],
    disallowNullValues: const ['page', 'name', 'blocks', 'next', 'previous'],
  );
  return MainPageSlide(
    page: MainPageSlide._read_page(json['page']),
    name: json['name'] as String,
    blocks: (json['blocks'] as List<dynamic>?)
        ?.map(
          (e) => MainPageSlideBlocksItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
    next: MainPageAdjacentSlide.fromJson(json['next'] as Map<String, dynamic>),
    previous: MainPageAdjacentSlide.fromJson(
      json['previous'] as Map<String, dynamic>,
    ),
    additionalProperties:
        MainPageSlide._extras(json, 'additionalProperties') == null
        ? const {}
        : MainPageSlide._readExtras(
            MainPageSlide._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MainPageSlideToJson(MainPageSlide instance) =>
    <String, dynamic>{
      'page': ?MainPageSlide._write_page(instance.page),
      'name': instance.name,
      'blocks': ?instance.blocks?.map((e) => e.toJson()).toList(),
      'next': instance.next.toJson(),
      'previous': instance.previous.toJson(),
    };
