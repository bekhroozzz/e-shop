// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeCard _$EmployeeCardFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['owner', 'number', 'blocked'],
    disallowNullValues: const ['owner', 'number', 'blocked', 'unlimited'],
  );
  return EmployeeCard(
    owner: EmployeeCard._read_owner(json['owner']),
    number: json['number'] as String,
    blocked: json['blocked'] as bool,
    amount: EmployeeCard._read_amount(json['amount']),
    message: json['message'] as String?,
    qrLink: json['qrLink'] as String?,
    unlimited: json['unlimited'] as bool?,
    additionalProperties:
        EmployeeCard._extras(json, 'additionalProperties') == null
        ? const {}
        : EmployeeCard._readExtras(
            EmployeeCard._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$EmployeeCardToJson(EmployeeCard instance) =>
    <String, dynamic>{
      'owner': ?EmployeeCard._write_owner(instance.owner),
      'number': instance.number,
      'blocked': instance.blocked,
      'amount': ?EmployeeCard._write_amount(instance.amount),
      'message': ?instance.message,
      'qrLink': ?instance.qrLink,
      'unlimited': ?instance.unlimited,
    };
