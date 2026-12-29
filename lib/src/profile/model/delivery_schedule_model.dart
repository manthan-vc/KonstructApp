// Dart imports:
import 'dart:convert';

DeliveryScheduleResponse deliveryScheduleResponseFromJson(String str) =>
    DeliveryScheduleResponse.fromJson(json.decode(str));

class DeliveryScheduleResponse {
  final int projectId;
  final int total;
  final int limit;
  final int offset;
  final List<Schedule> schedules;

  DeliveryScheduleResponse({
    required this.projectId,
    required this.total,
    required this.limit,
    required this.offset,
    required this.schedules,
  });

  factory DeliveryScheduleResponse.fromJson(Map<String, dynamic> json) =>
      DeliveryScheduleResponse(
        projectId: json["project_id"] ?? 0,
        total: json["total"] ?? 0,
        limit: json["limit"] ?? 100,
        offset: json["offset"] ?? 0,
        schedules: (json["schedules"] as List<dynamic>?)
                ?.map((e) => Schedule.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

class Schedule {
  final int id;
  final int project;
  final int purpose;
  final String purposeName;
  final int phase;
  final String phaseName;
  final int stage;
  final String stageName;
  final String startDate;
  final String endDate;
  final int remindBeforeDays;
  final String status;
  final int? rejectedById;
  final bool isActive;
  final int createdBy;
  final String createdAt;
  final String updatedAt;
  final List<Assignee> assignees;
  final List<Mapping> mappings;
  final List<int> flatIds;
  final List<String> flatNos;
  final List<String> flatTypes;

  Schedule({
    required this.id,
    required this.project,
    required this.purpose,
    required this.purposeName,
    required this.phase,
    required this.phaseName,
    required this.stage,
    required this.stageName,
    required this.startDate,
    required this.endDate,
    required this.remindBeforeDays,
    required this.status,
    this.rejectedById,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.assignees,
    required this.mappings,
    required this.flatIds,
    required this.flatNos,
    required this.flatTypes,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) {
    final List<Mapping> mappings = (json['mappings'] as List<dynamic>?)
            ?.map((e) => Mapping.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final List<int> flatIds = mappings
        .expand((mapping) => mapping.mapping.targets)
        .map((target) => target.flatId)
        .toList();

    final List<String> flatNos = mappings
        .expand((mapping) => mapping.mapping.targets)
        .map((target) => target.flatNo)
        .toList();

    final List<String> flatTypes = mappings
        .expand((mapping) => mapping.mapping.targets)
        .map((target) => target.flatType)
        .toList();

    return Schedule(
      id: json["id"] ?? 0,
      project: json["project"] ?? 0,
      purpose: json["purpose"] ?? 0,
      purposeName: json["purpose_name"] ?? '',
      phase: json["phase"] ?? 0,
      phaseName: json["phase_name"] ?? '',
      stage: json["stage"] ?? 0,
      stageName: json["stage_name"] ?? '',
      startDate: json["start_date"] ?? '',
      endDate: json["end_date"] ?? '',
      remindBeforeDays: json["remind_before_days"] ?? 0,
      status: json["status"] ?? 'PENDING',
      rejectedById: json["rejected_by_id"],
      isActive: json["is_active"] ?? true,
      createdBy: json["created_by"] ?? 0,
      createdAt: json["created_at"] ?? '',
      updatedAt: json["updated_at"] ?? '',
      assignees: (json["assignees"] as List<dynamic>?)
              ?.map((e) => Assignee.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      mappings: mappings,
      flatIds: flatIds,
      flatNos: flatNos,
      flatTypes: flatTypes,
    );
  }
}

class Assignee {
  final int userId;
  final bool isActive;
  final String assignedAt;

  Assignee({
    required this.userId,
    required this.isActive,
    required this.assignedAt,
  });

  factory Assignee.fromJson(Map<String, dynamic> json) => Assignee(
        userId: json["user_id"] ?? 0,
        isActive: json["is_active"] ?? true,
        assignedAt: json["assigned_at"] ?? '',
      );
}

class Mapping {
  final MappingDetail mapping;
  final int createdBy;
  final String createdAt;
  final String updatedAt;

  Mapping({
    required this.mapping,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Mapping.fromJson(Map<String, dynamic> json) => Mapping(
        mapping: MappingDetail.fromJson(
            json["mapping"] as Map<String, dynamic>? ?? {}),
        createdBy: json["created_by"] ?? 0,
        createdAt: json["created_at"] ?? '',
        updatedAt: json["updated_at"] ?? '',
      );
}

class MappingDetail {
  final Scope scope;
  final List<Target> targets;
  final Meta meta;

  MappingDetail({
    required this.scope,
    required this.targets,
    required this.meta,
  });

  factory MappingDetail.fromJson(Map<String, dynamic> json) => MappingDetail(
        scope: Scope.fromJson(json["scope"] as Map<String, dynamic>? ?? {}),
        targets: (json["targets"] as List<dynamic>?)
                ?.map((e) => Target.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        meta: Meta.fromJson(json["meta"] as Map<String, dynamic>? ?? {}),
      );
}

class Scope {
  final int buildingId;
  final int levelId;

  Scope({
    required this.buildingId,
    required this.levelId,
  });

  factory Scope.fromJson(Map<String, dynamic> json) => Scope(
        buildingId: json["building_id"] ?? 0,
        levelId: json["level_id"] ?? 0,
      );
}

class Target {
  final int flatId;
  final String flatNo;
  final String flatType;

  Target({
    required this.flatId,
    required this.flatNo,
    required this.flatType,
  });

  factory Target.fromJson(Map<String, dynamic> json) => Target(
        flatId: json["flat_id"] ?? 0,
        flatNo: json["flat_no"] ?? '',
        flatType: json["flat_type"] ?? '',
      );
}

class Meta {
  final String batch;

  Meta({
    required this.batch,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
        batch: json["batch"] ?? '',
      );
}
