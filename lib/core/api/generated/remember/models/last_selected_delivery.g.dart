// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_selected_delivery.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LastSelectedDelivery _$LastSelectedDeliveryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code'],
    disallowNullValues: const ['code'],
  );
  return LastSelectedDelivery(
    code: json['code'] as String,
    id: LastSelectedDelivery._read_id(json['id']),
    subCode: json['subCode'] as String?,
    shopId: json['shopId'] as String?,
    address: !json.containsKey('address')
        ? null
        : LastSelectedDelivery._read_address(json['address']),
    additionalProperties:
        LastSelectedDelivery._extras(json, 'additionalProperties') == null
        ? const {}
        : LastSelectedDelivery._readExtras(
            LastSelectedDelivery._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LastSelectedDeliveryToJson(
  LastSelectedDelivery instance,
) => <String, dynamic>{
  'code': instance.code,
  'id': ?LastSelectedDelivery._write_id(instance.id),
  'subCode': ?instance.subCode,
  'shopId': ?instance.shopId,
  if (instance.address case final $value?)
    'address': LastSelectedDelivery._write_address($value),
};
