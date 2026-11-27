// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CollectionItem _$CollectionItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title', 'image', 'href', 'id'],
    disallowNullValues: const ['title', 'href', 'id', 'hidden'],
  );
  return CollectionItem(
    title: json['title'] as String,
    image: CollectionItem._read_image(json['image']),
    href: json['href'] as String,
    id: json['id'] as String,
    mobileImage: !json.containsKey('mobileImage')
        ? null
        : CollectionItem._read_mobileImage(json['mobileImage']),
    hidden: json['hidden'] as bool?,
    additionalProperties:
        CollectionItem._extras(json, 'additionalProperties') == null
        ? const {}
        : CollectionItem._readExtras(
            CollectionItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CollectionItemToJson(CollectionItem instance) =>
    <String, dynamic>{
      'title': instance.title,
      'image': CollectionItem._write_image(instance.image),
      'href': instance.href,
      'id': instance.id,
      if (instance.mobileImage case final $value?)
        'mobileImage': CollectionItem._write_mobileImage($value),
      'hidden': ?instance.hidden,
    };
