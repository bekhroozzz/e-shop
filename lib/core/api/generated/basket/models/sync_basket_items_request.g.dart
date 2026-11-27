// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_basket_items_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncBasketItemsRequest _$SyncBasketItemsRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['basketId'],
    disallowNullValues: const ['basketId'],
  );
  return SyncBasketItemsRequest(
    basketId: SyncBasketItemsRequest._read_basketId(json['basketId']),
    selected: json['selected'] as bool?,
    quantity: SyncBasketItemsRequest._read_quantity(json['quantity']),
    delete: json['delete'] as bool?,
    additionalProperties:
        SyncBasketItemsRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : SyncBasketItemsRequest._readExtras(
            SyncBasketItemsRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SyncBasketItemsRequestToJson(
  SyncBasketItemsRequest instance,
) => <String, dynamic>{
  'basketId': ?SyncBasketItemsRequest._write_basketId(instance.basketId),
  'selected': ?instance.selected,
  'quantity': ?SyncBasketItemsRequest._write_quantity(instance.quantity),
  'delete': ?instance.delete,
};
