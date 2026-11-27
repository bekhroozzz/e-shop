// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page2_page_seo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PageSeo _$PageSeoFromJson(Map<String, dynamic> json) => PageSeo(
  keywords: json['keywords'] as String?,
  title: json['title'] as String?,
  description: json['description'] as String?,
  additionalProperties: PageSeo._extras(json, 'additionalProperties') == null
      ? const {}
      : PageSeo._readExtras(PageSeo._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$PageSeoToJson(PageSeo instance) => <String, dynamic>{
  'keywords': ?instance.keywords,
  'title': ?instance.title,
  'description': ?instance.description,
};
