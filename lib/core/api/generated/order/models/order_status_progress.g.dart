// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_status_progress.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderStatusProgress _$OrderStatusProgressFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['checkpoints', 'currentCheckpointIndex'],
    disallowNullValues: const [
      'checkpoints',
      'currentCheckpointIndex',
      'notifications',
    ],
  );
  return OrderStatusProgress(
    checkpoints: json['checkpoints'] as List<dynamic>,
    currentCheckpointIndex: OrderStatusProgress._read_currentCheckpointIndex(
      json['currentCheckpointIndex'],
    ),
    notifications: json['notifications'] as List<dynamic>?,
    additionalProperties:
        OrderStatusProgress._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderStatusProgress._readExtras(
            OrderStatusProgress._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderStatusProgressToJson(
  OrderStatusProgress instance,
) => <String, dynamic>{
  'checkpoints': instance.checkpoints,
  'currentCheckpointIndex': ?OrderStatusProgress._write_currentCheckpointIndex(
    instance.currentCheckpointIndex,
  ),
  'notifications': ?instance.notifications,
};
