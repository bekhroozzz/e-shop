// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'main_page_adjacent_slide.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MainPageAdjacentSlide _$MainPageAdjacentSlideFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['page', 'name'],
    disallowNullValues: const ['page', 'name'],
  );
  return MainPageAdjacentSlide(
    page: MainPageAdjacentSlide._read_page(json['page']),
    name: json['name'] as String,
    additionalProperties:
        MainPageAdjacentSlide._extras(json, 'additionalProperties') == null
        ? const {}
        : MainPageAdjacentSlide._readExtras(
            MainPageAdjacentSlide._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MainPageAdjacentSlideToJson(
  MainPageAdjacentSlide instance,
) => <String, dynamic>{
  'page': ?MainPageAdjacentSlide._write_page(instance.page),
  'name': instance.name,
};
