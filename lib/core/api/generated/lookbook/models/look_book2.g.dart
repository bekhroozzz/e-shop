// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_book2.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LookBook2 _$LookBook2FromJson(Map<String, dynamic> json) => LookBook2(
  title: json['title'] as String?,
  photoProducts: (json['photoProducts'] as List<dynamic>?)
      ?.map((e) => PhotoProducts.fromJson(e as Map<String, dynamic>))
      .toList(),
  additionalProperties: LookBook2._extras(json, 'additionalProperties') == null
      ? const {}
      : LookBook2._readExtras(LookBook2._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$LookBook2ToJson(LookBook2 instance) => <String, dynamic>{
  'title': ?instance.title,
  'photoProducts': ?instance.photoProducts?.map((e) => e.toJson()).toList(),
};
