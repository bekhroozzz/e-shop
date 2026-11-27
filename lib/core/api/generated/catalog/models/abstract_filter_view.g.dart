// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'abstract_filter_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AbstractFilterView _$AbstractFilterViewFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'type'],
    disallowNullValues: const ['code', 'type'],
  );
  return AbstractFilterView(
    code: json['code'] as String,
    type: json['type'] as String,
    name: json['name'] as String?,
    additionalProperties:
        AbstractFilterView._extras(json, 'additionalProperties') == null
        ? const {}
        : AbstractFilterView._readExtras(
            AbstractFilterView._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AbstractFilterViewToJson(AbstractFilterView instance) =>
    <String, dynamic>{
      'code': instance.code,
      'type': instance.type,
      'name': ?instance.name,
    };
