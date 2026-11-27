// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fast_order_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FastOrderInfo _$FastOrderInfoFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'status',
      'accountNumber',
      'items',
      'additionalInfo',
    ],
    disallowNullValues: const [
      'id',
      'status',
      'accountNumber',
      'items',
      'additionalInfo',
    ],
  );
  return FastOrderInfo(
    id: FastOrderInfo._read_id(json['id']),
    status: json['status'] as String,
    accountNumber: json['accountNumber'] as String,
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderItemDTO.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalInfo: FastOrderAdditionalInfo.fromJson(
      json['additionalInfo'] as Map<String, dynamic>,
    ),
    additionalProperties:
        FastOrderInfo._extras(json, 'additionalProperties') == null
        ? const {}
        : FastOrderInfo._readExtras(
            FastOrderInfo._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$FastOrderInfoToJson(FastOrderInfo instance) =>
    <String, dynamic>{
      'id': ?FastOrderInfo._write_id(instance.id),
      'status': instance.status,
      'accountNumber': instance.accountNumber,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'additionalInfo': instance.additionalInfo.toJson(),
    };
