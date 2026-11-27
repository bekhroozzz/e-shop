// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'yandex_id_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

YandexIdRequest _$YandexIdRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['token'],
    disallowNullValues: const ['token', 'road'],
  );
  return YandexIdRequest(
    token: json['token'] as String,
    road: YandexIdRequest._read_road(json['road']),
    additionalProperties:
        YandexIdRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : YandexIdRequest._readExtras(
            YandexIdRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$YandexIdRequestToJson(YandexIdRequest instance) =>
    <String, dynamic>{
      'token': instance.token,
      'road': ?YandexIdRequest._write_road(instance.road),
    };
