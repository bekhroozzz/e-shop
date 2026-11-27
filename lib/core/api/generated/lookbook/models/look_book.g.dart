// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_book.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LookBook _$LookBookFromJson(Map<String, dynamic> json) => LookBook(
  theme: json['theme'] as String?,
  title: json['title'] as String?,
  code: json['code'] as String?,
  text: json['text'] as String?,
  link: json['link'] as String?,
  images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
  additionalProperties: LookBook._extras(json, 'additionalProperties') == null
      ? const {}
      : LookBook._readExtras(LookBook._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$LookBookToJson(LookBook instance) => <String, dynamic>{
  'theme': ?instance.theme,
  'title': ?instance.title,
  'code': ?instance.code,
  'text': ?instance.text,
  'link': ?instance.link,
  'images': ?instance.images,
};
