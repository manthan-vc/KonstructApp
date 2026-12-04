class ScheduleModel {
  int? count;
  List<Results>? results;

  ScheduleModel({this.count, this.results});

  ScheduleModel.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    if (json['results'] != null) {
      results = <Results>[];
      json['results'].forEach((v) {
        results!.add(Results.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    if (results != null) {
      data['results'] = results!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Results {
  int? id;
  int? projectId;
  int? purposeId;
  int? phaseId;
  int? stageId;
  String? startDate;
  String? endDate;
  int? remindBeforeDays;
  bool? directToCheckers;
  String? status;
  bool? isActive;
  int? createdById;
  String? createdAt;
  String? updatedAt;
  Counts? counts;
  List<Checklists>? checklists;
  List<int>? checklistIds;
  List<Targets>? targets;

  Results(
      {this.id,
        this.projectId,
        this.purposeId,
        this.phaseId,
        this.stageId,
        this.startDate,
        this.endDate,
        this.remindBeforeDays,
        this.directToCheckers,
        this.status,
        this.isActive,
        this.createdById,
        this.createdAt,
        this.updatedAt,
        this.counts,
        this.checklists,
        this.checklistIds,
        this.targets});

  Results.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    projectId = json['project_id'];
    purposeId = json['purpose_id'];
    phaseId = json['phase_id'];
    stageId = json['stage_id'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    remindBeforeDays = json['remind_before_days'];
    directToCheckers = json['direct_to_checkers'];
    status = json['status'];
    isActive = json['is_active'];
    createdById = json['created_by_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    counts =
    json['counts'] != null ? Counts.fromJson(json['counts']) : null;
    if (json['checklists'] != null) {
      checklists = <Checklists>[];
      json['checklists'].forEach((v) {
        checklists!.add(Checklists.fromJson(v));
      });
    }
    checklistIds = json['checklist_ids'].cast<int>();
    if (json['targets'] != null) {
      targets = <Targets>[];
      json['targets'].forEach((v) {
        targets!.add(new Targets.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['project_id'] = projectId;
    data['purpose_id'] = purposeId;
    data['phase_id'] = phaseId;
    data['stage_id'] = stageId;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['remind_before_days'] = remindBeforeDays;
    data['direct_to_checkers'] = directToCheckers;
    data['status'] = status;
    data['is_active'] = isActive;
    data['created_by_id'] = createdById;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (counts != null) {
      data['counts'] = counts!.toJson();
    }
    if (checklists != null) {
      data['checklists'] = checklists!.map((v) => v.toJson()).toList();
    }
    data['checklist_ids'] = checklistIds;
    if (targets != null) {
      data['targets'] = targets!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Counts {
  int? checklists;
  int? assignees;
  int? targets;

  Counts({this.checklists, this.assignees, this.targets});

  Counts.fromJson(Map<String, dynamic> json) {
    checklists = json['checklists'];
    assignees = json['assignees'];
    targets = json['targets'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['checklists'] = checklists;
    data['assignees'] = assignees;
    data['targets'] = targets;
    return data;
  }
}

class Checklists {
  int? id;
  String? name;

  Checklists({this.id, this.name});

  Checklists.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Targets {
  int? id;
  int? buildingId;
  int? levelId;
  int? zoneId;
  int? subzoneId;
  int? flatId;
  int? roomId;

  Targets(
      {this.id,
        this.buildingId,
        this.levelId,
        this.zoneId,
        this.subzoneId,
        this.flatId,
        this.roomId});

  Targets.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    buildingId = json['building_id'];
    levelId = json['level_id'];
    zoneId = json['zone_id'];
    subzoneId = json['subzone_id'];
    flatId = json['flat_id'];
    roomId = json['room_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['building_id'] = buildingId;
    data['level_id'] = levelId;
    data['zone_id'] = zoneId;
    data['subzone_id'] = subzoneId;
    data['flat_id'] = flatId;
    data['room_id'] = roomId;
    return data;
  }
}
