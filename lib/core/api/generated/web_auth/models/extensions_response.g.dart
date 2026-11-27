// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'extensions_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExtensionsResponse _$ExtensionsResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['exts'],
    disallowNullValues: const ['exts'],
  );
  return ExtensionsResponse(
    exts: json['exts'] as bool,
    additionalProperties:
        ExtensionsResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : ExtensionsResponse._readExtras(
            ExtensionsResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ExtensionsResponseToJson(ExtensionsResponse instance) =>
    <String, dynamic>{'exts': instance.exts};
