// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'look_collection_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LookCollectionItem _$LookCollectionItemFromJson(Map<String, dynamic> json) =>
    LookCollectionItem(
      productId: LookCollectionItem._read_productId(json['productId']),
      firstAnimation: !json.containsKey('firstAnimation')
          ? null
          : LookCollectionItem._read_firstAnimation(json['firstAnimation']),
      secondAnimation: !json.containsKey('secondAnimation')
          ? null
          : LookCollectionItem._read_secondAnimation(json['secondAnimation']),
      additionalProperties:
          LookCollectionItem._extras(json, 'additionalProperties') == null
          ? const {}
          : LookCollectionItem._readExtras(
              LookCollectionItem._extras(json, 'additionalProperties'),
            ),
    );

Map<String, dynamic> _$LookCollectionItemToJson(LookCollectionItem instance) =>
    <String, dynamic>{
      'productId': ?LookCollectionItem._write_productId(instance.productId),
      if (instance.firstAnimation case final $value?)
        'firstAnimation': LookCollectionItem._write_firstAnimation($value),
      if (instance.secondAnimation case final $value?)
        'secondAnimation': LookCollectionItem._write_secondAnimation($value),
    };
