// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'limit_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LimitDTO _$LimitDTOFromJson(Map<String, dynamic> json) => LimitDTO(
  available: json['available'] as bool?,
  additionalProperties: LimitDTO._extras(json, 'additionalProperties') == null
      ? const {}
      : LimitDTO._readExtras(LimitDTO._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$LimitDTOToJson(LimitDTO instance) => <String, dynamic>{
  'available': ?instance.available,
};
