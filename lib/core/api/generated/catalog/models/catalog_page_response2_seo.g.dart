// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_page_response2_seo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SeoData2 _$SeoData2FromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['noindex']);
  return SeoData2(
    h1: json['h1'] as String?,
    title: json['title'] as String?,
    description: json['description'] as String?,
    keywords: json['keywords'] as String?,
    canonical: json['canonical'] as String?,
    url: json['url'] as String?,
    seoText: json['seoText'] as String?,
    noindex: json['noindex'] as bool?,
    additionalProperties: SeoData2._extras(json, 'additionalProperties') == null
        ? const {}
        : SeoData2._readExtras(SeoData2._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$SeoData2ToJson(SeoData2 instance) => <String, dynamic>{
  'h1': ?instance.h1,
  'title': ?instance.title,
  'description': ?instance.description,
  'keywords': ?instance.keywords,
  'canonical': ?instance.canonical,
  'url': ?instance.url,
  'seoText': ?instance.seoText,
  'noindex': ?instance.noindex,
};
