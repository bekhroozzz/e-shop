// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'suggest_search_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SuggestSearchDTO _$SuggestSearchDTOFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['elements', 'sections'],
    disallowNullValues: const ['elements', 'sections', 'count'],
  );
  return SuggestSearchDTO(
    elements: (json['elements'] as List<dynamic>)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList(),
    sections: (json['sections'] as List<dynamic>)
        .map((e) => Section.fromJson(e as Map<String, dynamic>))
        .toList(),
    count: SuggestSearchDTO._read_count(json['count']),
    additionalProperties:
        SuggestSearchDTO._extras(json, 'additionalProperties') == null
        ? const {}
        : SuggestSearchDTO._readExtras(
            SuggestSearchDTO._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SuggestSearchDTOToJson(SuggestSearchDTO instance) =>
    <String, dynamic>{
      'elements': instance.elements.map((e) => e.toJson()).toList(),
      'sections': instance.sections.map((e) => e.toJson()).toList(),
      'count': ?SuggestSearchDTO._write_count(instance.count),
    };
