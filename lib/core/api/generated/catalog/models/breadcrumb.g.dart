// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'breadcrumb.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Breadcrumb _$BreadcrumbFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['title'],
    disallowNullValues: const ['title'],
  );
  return Breadcrumb(
    title: json['title'] as String,
    link: json['link'] as String?,
    additionalProperties:
        Breadcrumb._extras(json, 'additionalProperties') == null
        ? const {}
        : Breadcrumb._readExtras(
            Breadcrumb._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$BreadcrumbToJson(Breadcrumb instance) =>
    <String, dynamic>{'title': instance.title, 'link': ?instance.link};
