// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'button.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Button _$ButtonFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'link'],
    disallowNullValues: const ['name', 'link'],
  );
  return Button(
    name: json['name'] as String,
    link: json['link'] as String,
    additionalProperties: Button._extras(json, 'additionalProperties') == null
        ? const {}
        : Button._readExtras(Button._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$ButtonToJson(Button instance) => <String, dynamic>{
  'name': instance.name,
  'link': instance.link,
};
