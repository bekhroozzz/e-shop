// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter_tag_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FilterTagItem _$FilterTagItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'url', 'count'],
    disallowNullValues: const ['title', 'url', 'count'],
  );
  return FilterTagItem(
    title: json['title'] as String,
    url: json['url'] as String,
    count: FilterTagItem._read_count(json['count']),
    additionalProperties:
        FilterTagItem._extras(json, 'additionalProperties') == null
        ? const {}
        : FilterTagItem._readExtras(
            FilterTagItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FilterTagItemToJson(FilterTagItem instance) =>
    <String, dynamic>{
      'title': instance.title,
      'url': instance.url,
      'count': ?FilterTagItem._write_count(instance.count),
    };
