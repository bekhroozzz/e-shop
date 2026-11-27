// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_basket_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBasketRequest _$SyncBasketRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return SyncBasketRequest(
    items: (json['items'] as List<dynamic>)
        .map((e) => SyncBasketItemsRequest.fromJson(e as Map<String, dynamic>))
        .toList(),
    promoCode: json['promoCode'] as String?,
    additionalProperties:
        SyncBasketRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : SyncBasketRequest._readExtras(
            SyncBasketRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SyncBasketRequestToJson(SyncBasketRequest instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'promoCode': ?instance.promoCode,
    };
