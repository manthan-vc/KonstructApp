// Dart imports:
import 'dart:convert';

FlatReportResponse flatReportResponseFromJson(String str) =>
    FlatReportResponse.fromJson(json.decode(str));

class FlatReportResponse {
  FlatInfo flat;
  Summary summary;
  String reportDate;
  Completion completion;
  Filters filters;
  List<Room> rooms;
  List<dynamic> questions;
  dynamic stage;
  List<dynamic> stages;
  String pdfUrl;

  FlatReportResponse({
    required this.flat,
    required this.summary,
    required this.reportDate,
    required this.completion,
    required this.filters,
    required this.rooms,
    required this.questions,
    required this.stage,
    required this.stages,
    required this.pdfUrl,
  });

  factory FlatReportResponse.fromJson(Map<String, dynamic> json) =>
      FlatReportResponse(
        flat: FlatInfo.fromJson(json["flat"]),
        summary: Summary.fromJson(json["summary"]),
        reportDate: json["report_date"] ?? "",
        completion: Completion.fromJson(json["completion"]),
        filters: Filters.fromJson(json["filters"]),
        rooms:
            List<Room>.from((json["rooms"] ?? []).map((x) => Room.fromJson(x))),
        questions: List<dynamic>.from(json["questions"] ?? []),
        stage: json["stage"],
        stages: List<dynamic>.from(json["stages"] ?? []),
        pdfUrl: json["pdf_url"] ?? "",
      );
}

class FlatInfo {
  int id;
  int project;
  int building;
  int level;
  int flattype;
  String number;
  String projectName;
  String buildingName;
  String levelName;
  String flattypeName;

  FlatInfo({
    required this.id,
    required this.project,
    required this.building,
    required this.level,
    required this.flattype,
    required this.number,
    required this.projectName,
    required this.buildingName,
    required this.levelName,
    required this.flattypeName,
  });

  factory FlatInfo.fromJson(Map<String, dynamic> json) => FlatInfo(
        id: json["id"],
        project: json["project"],
        building: json["building"],
        level: json["level"],
        flattype: json["flattype"],
        number: json["number"] ?? "",
        projectName: json["project_name"] ?? "",
        buildingName: json["building_name"] ?? "",
        levelName: json["level_name"] ?? "",
        flattypeName: json["flattype_name"] ?? "",
      );
}

class Summary {
  int totalCheckpoints;
  int pending;
  int completed;
  int rejected;

  Summary({
    required this.totalCheckpoints,
    required this.pending,
    required this.completed,
    required this.rejected,
  });

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalCheckpoints: json["total_checkpoints"] ?? 0,
        pending: json["pending"] ?? 0,
        completed: json["completed"] ?? 0,
        rejected: json["rejected"] ?? 0,
      );
}

class Completion {
  bool isCompleted;
  Completion({required this.isCompleted});

  factory Completion.fromJson(Map<String, dynamic> json) => Completion(
        isCompleted: json["is_completed"] ?? false,
      );
}

class Filters {
  String? fromDate;
  String? toDate;
  String decisionRole;
  String outcome;
  bool withPhotos;
  int? stageId;
  String? stageName;
  String category;
  int? categoryId;

  Filters({
    this.fromDate,
    this.toDate,
    required this.decisionRole,
    required this.outcome,
    required this.withPhotos,
    this.stageId,
    this.stageName,
    required this.category,
    this.categoryId,
  });

  factory Filters.fromJson(Map<String, dynamic> json) => Filters(
        fromDate: json["from_date"],
        toDate: json["to_date"],
        decisionRole: json["decision_role"] ?? "",
        outcome: json["outcome"] ?? "",
        withPhotos: json["with_photos"] ?? false,
        stageId: json["stage_id"],
        stageName: json["stage_name"],
        category: json["category"] ?? "",
        categoryId: json["category_id"],
      );
}

class Room {
  int id;
  String name;

  Room({
    required this.id,
    required this.name,
  });

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        id: json["id"],
        name: json["name"] ?? "",
      );
}
