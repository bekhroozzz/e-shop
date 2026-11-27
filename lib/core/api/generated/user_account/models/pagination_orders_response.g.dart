// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pagination_orders_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaginationOrdersResponse _$PaginationOrdersResponseFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['total', 'current', 'pages']);
  return PaginationOrdersResponse(
    total: PaginationOrdersResponse._read_total(json['total']),
    current: PaginationOrdersResponse._read_current(json['current']),
    pages: PaginationOrdersResponse._read_pages(json['pages']),
    additionalProperties:
        PaginationOrdersResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : PaginationOrdersResponse._readExtras(
            PaginationOrdersResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PaginationOrdersResponseToJson(
  PaginationOrdersResponse instance,
) => <String, dynamic>{
  'total': ?PaginationOrdersResponse._write_total(instance.total),
  'current': ?PaginationOrdersResponse._write_current(instance.current),
  'pages': ?PaginationOrdersResponse._write_pages(instance.pages),
};
