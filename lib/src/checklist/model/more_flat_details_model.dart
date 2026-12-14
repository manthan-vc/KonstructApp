// more_flat_details_model.dart

// Dart imports:
import 'dart:convert';

MoreFlatDetails moreFlatDetailsFromJson(String str) =>
    MoreFlatDetails.fromJson(json.decode(str));

class MoreFlatDetails {
  FlatInfo flat;
  Summary summary;
  String reportDate;
  Completion completion;
  Filters filters;
  List<Room> rooms;
  List<Question> questions;
  dynamic stage;
  List<Stage> stages;
  String? pdfUrl;

  MoreFlatDetails({
    required this.flat,
    required this.summary,
    required this.reportDate,
    required this.completion,
    required this.filters,
    required this.rooms,
    required this.questions,
    required this.stage,
    required this.stages,
    this.pdfUrl,
  });

  factory MoreFlatDetails.fromJson(Map<String, dynamic> json) =>
      MoreFlatDetails(
        flat: FlatInfo.fromJson(json["flat"]),
        summary: Summary.fromJson(json["summary"]),
        reportDate: json["report_date"] ?? "",
        completion: Completion.fromJson(json["completion"]),
        filters: Filters.fromJson(json["filters"]),
        rooms:
            List<Room>.from((json["rooms"] ?? []).map((x) => Room.fromJson(x))),
        questions: List<Question>.from(
            (json["questions"] ?? []).map((x) => Question.fromJson(x))),
        stage: json["stage"],
        stages: List<Stage>.from(
            (json["stages"] ?? []).map((x) => Stage.fromJson(x))),
        pdfUrl: json["pdf_url"],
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
        id: json["id"] ?? 0,
        project: json["project"] ?? 0,
        building: json["building"] ?? 0,
        level: json["level"] ?? 0,
        flattype: json["flattype"] ?? 0,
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

  Room({required this.id, required this.name});

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        id: json["id"] ?? 0,
        name: json["name"] ?? "",
      );
}

class Question {
  String title;
  int totalCount;
  int pending;
  int completed;
  int rejected;
  List<Cell> cells;

  Question({
    required this.title,
    required this.totalCount,
    required this.pending,
    required this.completed,
    required this.rejected,
    required this.cells,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        title: json["title"] ?? "",
        totalCount: json["total_count"] ?? 0,
        pending: json["pending"] ?? 0,
        completed: json["completed"] ?? 0,
        rejected: json["rejected"] ?? 0,
        cells:
            List<Cell>.from((json["cells"] ?? []).map((x) => Cell.fromJson(x))),
      );
}

class Cell {
  int roomId;
  int total;
  int pending;
  int completed;
  int rejected;
  String status;

  Cell({
    required this.roomId,
    required this.total,
    required this.pending,
    required this.completed,
    required this.rejected,
    required this.status,
  });

  factory Cell.fromJson(Map<String, dynamic> json) => Cell(
        roomId: json["room_id"] ?? 0,
        total: json["total"] ?? 0,
        pending: json["pending"] ?? 0,
        completed: json["completed"] ?? 0,
        rejected: json["rejected"] ?? 0,
        status: json["status"] ?? "",
      );
}

class Stage {
  int stageId;
  String stageName;
  List<Checklist> checklists;

  Stage({
    required this.stageId,
    required this.stageName,
    required this.checklists,
  });

  factory Stage.fromJson(Map<String, dynamic> json) => Stage(
        stageId: json["stage_id"] ?? 0,
        stageName: json["stage_name"] ?? "",
        checklists: List<Checklist>.from(
            (json["checklists"] ?? []).map((x) => Checklist.fromJson(x))),
      );
}

class Checklist {
  int id;
  String name;
  bool isUserGenerated;
  int roomId;
  String roomName;
  List<Item> items;

  Checklist({
    required this.id,
    required this.name,
    required this.isUserGenerated,
    required this.roomId,
    required this.roomName,
    required this.items,
  });

  factory Checklist.fromJson(Map<String, dynamic> json) => Checklist(
        id: json["id"] ?? 0,
        name: json["name"] ?? "",
        isUserGenerated: json["is_user_generated"] ?? false,
        roomId: json["room_id"] ?? 0,
        roomName: json["room_name"] ?? "",
        items:
            List<Item>.from((json["items"] ?? []).map((x) => Item.fromJson(x))),
      );
}

class Item {
  String title;
  String status;
  List<Submission> submissions;

  Item({
    required this.title,
    required this.status,
    required this.submissions,
  });

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        title: json["title"] ?? "",
        status: json["status"] ?? "",
        submissions: List<Submission>.from(
            (json["submissions"] ?? []).map((x) => Submission.fromJson(x))),
      );
}

class Submission {
  String status;
  String? makerName;
  String? supervisorName;
  String? checkerName;
  String? makerRemarks;
  String? supervisorRemarks;
  String? checkerRemarks;
  String? remarks;
  String? makerAt;
  String? supervisedAt;
  String? checkedAt;
  dynamic makerMedia;
  String? reviewerPhoto;
  String? inspectorPhoto;

  Submission({
    required this.status,
    this.makerName,
    this.supervisorName,
    this.checkerName,
    this.makerRemarks,
    this.supervisorRemarks,
    this.checkerRemarks,
    this.remarks,
    this.makerAt,
    this.supervisedAt,
    this.checkedAt,
    this.makerMedia,
    this.reviewerPhoto,
    this.inspectorPhoto,
  });

  factory Submission.fromJson(Map<String, dynamic> json) => Submission(
        status: json["status"] ?? "",
        makerName: json["maker_name"],
        supervisorName: json["supervisor_name"],
        checkerName: json["checker_name"],
        makerRemarks: json["maker_remarks"],
        supervisorRemarks: json["supervisor_remarks"],
        checkerRemarks: json["checker_remarks"],
        remarks: json["remarks"],
        makerAt: json["maker_at"],
        supervisedAt: json["supervised_at"],
        checkedAt: json["checked_at"],
        makerMedia: json["maker_media"],
        reviewerPhoto: json["reviewer_photo"],
        inspectorPhoto: json["inspector_photo"],
      );
}
