// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JobDTO _$JobDTOFromJson(Map<String, dynamic> json) => JobDTO(
  requestId: json['requestId'] as String?,
  status: json['status'] as String?,
  additionalProperties: JobDTO._extras(json, 'additionalProperties') == null
      ? const {}
      : JobDTO._readExtras(JobDTO._extras(json, 'additionalProperties')),
);

Map<String, dynamic> _$JobDTOToJson(JobDTO instance) => <String, dynamic>{
  'requestId': ?instance.requestId,
  'status': ?instance.status,
};
