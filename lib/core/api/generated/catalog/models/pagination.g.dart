// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pagination.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Pagination _$PaginationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['current', 'pages', 'total'],
    disallowNullValues: const ['current', 'pages', 'total'],
  );
  return Pagination(
    current: Pagination._read_current(json['current']),
    pages: Pagination._read_pages(json['pages']),
    total: Pagination._read_total(json['total']),
    additionalProperties:
        Pagination._extras(json, 'additionalProperties') == null
        ? const {}
        : Pagination._readExtras(
            Pagination._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PaginationToJson(Pagination instance) =>
    <String, dynamic>{
      'current': ?Pagination._write_current(instance.current),
      'pages': ?Pagination._write_pages(instance.pages),
      'total': ?Pagination._write_total(instance.total),
    };
