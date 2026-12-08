import 'submission.dart';

class CheckListModelCSM {
  int? count;
  dynamic next;
  dynamic previous;
  List<Results>? results;
  List<StageHistory>? stageHistory;
  List<dynamic>? userGeneratedChecklists;
  List<dynamic>? trackedChecklists;

  CheckListModelCSM(
      {this.count,
      this.next,
      this.previous,
      this.results,
      this.stageHistory,
      this.userGeneratedChecklists,
      this.trackedChecklists});

  CheckListModelCSM.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    next = json['next'];
    previous = json['previous'];
    if (json['results'] != null) {
      results = <Results>[];
      json['results'].forEach((v) {
        results!.add(Results.fromJson(v));
      });
    }
    if (json['stage_history'] != null) {
      stageHistory = <StageHistory>[];
      json['stage_history'].forEach((v) {
        stageHistory!.add(StageHistory.fromJson(v));
      });
    }
    if (json['user_generated_checklists'] != null) {
      userGeneratedChecklists = json['user_generated_checklists'];
    }
    if (json['tracked_checklists'] != null) {
      trackedChecklists = json['tracked_checklists'];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    data['next'] = next;
    data['previous'] = previous;
    if (results != null) {
      data['results'] = results!.map((v) => v.toJson()).toList();
    }
    if (stageHistory != null) {
      data['stage_history'] =
          stageHistory!.map((v) => v.toJson()).toList();
    }
    if (userGeneratedChecklists != null) {
      data['user_generated_checklists'] = userGeneratedChecklists;
    }
    if (trackedChecklists != null) {
      data['tracked_checklists'] = trackedChecklists;
    }
    return data;
  }
}

class Results {
  int? roomId;
  dynamic roomDetails;
  bool? groupComplete;
  List<Checklist>? assignedToMe;
  List<Checklist>? availableForMe;

  Results(
      {this.roomId, this.roomDetails, this.groupComplete, this.assignedToMe, this.availableForMe});

  Results.fromJson(Map<String, dynamic> json) {
    // Safely parse roomId to handle both int and String
    if (json['room_id'] != null) {
      if (json['room_id'] is int) {
        roomId = json['room_id'];
      } else if (json['room_id'] is String) {
        roomId = int.tryParse(json['room_id']);
      } else {
        roomId = null;
      }
    }

    // Keep roomDetails as dynamic but log its type for debugging
    roomDetails = json['room_details'];
    groupComplete = json['group_complete'];
    if (json['assigned_to_me'] != null) {
      assignedToMe = <Checklist>[];
      json['assigned_to_me'].forEach((v) {
        assignedToMe!.add(Checklist.fromJson(v));
      });
    }
    if (json['available_for_me'] != null) {
      availableForMe = <Checklist>[];
      json['available_for_me'].forEach((v) {
        availableForMe!.add(Checklist.fromJson(v));
      });
    } else if (json['checklists'] != null) {
      availableForMe = <Checklist>[];
      json['checklists'].forEach((v) {
        availableForMe!.add(Checklist.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['room_id'] = roomId;
    data['room_details'] = roomDetails;
    data['group_complete'] = groupComplete;
    if (assignedToMe != null) {
      data['assigned_to_me'] = assignedToMe!.map((v) => v.toJson()).toList();
    }
    if (availableForMe != null) {
      data['available_for_me'] =
          availableForMe!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  Results copyWith({
    int? roomId,
    dynamic roomDetails,
    bool? groupComplete,
    List<Checklist>? assignedToMe,
    List<Checklist>? availableForMe,
  }) {
    return Results(
      roomId: roomId ?? this.roomId,
      roomDetails: roomDetails ?? this.roomDetails,
      groupComplete: groupComplete ?? this.groupComplete,
      assignedToMe: assignedToMe ?? this.assignedToMe,
      availableForMe: availableForMe ?? this.availableForMe,
    );
  }
}

class Checklist {
  int? id;
  List<Items>? items;
  String? name;
  String? description;
  String? status;
  dynamic userGeneratedId;  // Changed from String? to dynamic
  int? projectId;
  int? buildingId;
  dynamic zoneId;
  int? roomId;
  int? flatId;
  dynamic subzoneId;
  int? levelId;
  int? purposeId;
  int? phaseId;
  int? stageId;
  int? category;
  dynamic categoryLevel1;
  dynamic categoryLevel2;
  dynamic categoryLevel3;
  dynamic categoryLevel4;
  dynamic categoryLevel5;
  dynamic categoryLevel6;
  String? remarks;
  int? createdById;
  String? createdAt;
  String? updatedAt;

  Checklist({
    this.id,
    this.items,
    this.name,
    this.description,
    this.status,
    this.userGeneratedId,
    this.projectId,
    this.buildingId,
    this.zoneId,
    this.roomId,
    this.flatId,
    this.subzoneId,
    this.levelId,
    this.purposeId,
    this.phaseId,
    this.stageId,
    this.category,
    this.categoryLevel1,
    this.categoryLevel2,
    this.categoryLevel3,
    this.categoryLevel4,
    this.categoryLevel5,
    this.categoryLevel6,
    this.remarks,
    this.createdById,
    this.createdAt,
    this.updatedAt,
  });

  Checklist.fromJson(Map<String, dynamic> json) {
    // Safely parse id
    if (json['id'] != null) {
      if (json['id'] is int) {
        id = json['id'];
      } else if (json['id'] is String) {
        id = int.tryParse(json['id']);
      }
    }

    // Parse items
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }

    name = json['name'];
    description = json['description'];
    status = json['status'];

    // Handle userGeneratedId - can be int, String, or null
    userGeneratedId = json['user_generated_id'];

    // Safely parse all int fields
    projectId = _parseToInt(json['project_id']);
    buildingId = _parseToInt(json['building_id']);
    zoneId = json['zone_id'];
    roomId = _parseToInt(json['room_id']);
    flatId = _parseToInt(json['flat_id']);
    subzoneId = json['subzone_id'];
    levelId = _parseToInt(json['level_id']);
    purposeId = _parseToInt(json['purpose_id']);
    phaseId = _parseToInt(json['phase_id']);
    stageId = _parseToInt(json['stage_id']);
    category = _parseToInt(json['category']);

    categoryLevel1 = json['category_level1'];
    categoryLevel2 = json['category_level2'];
    categoryLevel3 = json['category_level3'];
    categoryLevel4 = json['category_level4'];
    categoryLevel5 = json['category_level5'];
    categoryLevel6 = json['category_level6'];

    remarks = json['remarks'];
    createdById = _parseToInt(json['created_by_id']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  // Helper method to safely parse int
  int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    data['name'] = name;
    data['description'] = description;
    data['status'] = status;
    data['user_generated_id'] = userGeneratedId;
    data['project_id'] = projectId;
    data['building_id'] = buildingId;
    data['zone_id'] = zoneId;
    data['room_id'] = roomId;
    data['flat_id'] = flatId;
    data['subzone_id'] = subzoneId;
    data['level_id'] = levelId;
    data['purpose_id'] = purposeId;
    data['phase_id'] = phaseId;
    data['stage_id'] = stageId;
    data['category'] = category;
    data['category_level1'] = categoryLevel1;
    data['category_level2'] = categoryLevel2;
    data['category_level3'] = categoryLevel3;
    data['category_level4'] = categoryLevel4;
    data['category_level5'] = categoryLevel5;
    data['category_level6'] = categoryLevel6;
    data['remarks'] = remarks;
    data['created_by_id'] = createdById;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Items {
  int? id;
  List<Options>? options;
  int? roomId;
  String? title;
  String? description;
  String? status;
  bool? ignoreNow;
  bool? photoRequired;
  int? checklist;
  List<Submissions>? submissions;

  Items({
    this.id,
    this.options,
    this.roomId,
    this.title,
    this.description,
    this.status,
    this.ignoreNow,
    this.photoRequired,
    this.checklist,
    this.submissions,
  });

  Items.fromJson(Map<String, dynamic> json) {
    // Safely parse id
    id = _parseToInt(json['id']);

    if (json['options'] != null) {
      options = <Options>[];
      json['options'].forEach((v) {
        options!.add(Options.fromJson(v));
      });
    }

    roomId = _parseToInt(json['room_id']);
    title = json['title'];
    description = json['description'];
    status = json['status'];
    ignoreNow = json['ignore_now'];
    photoRequired = json['photo_required'];
    checklist = _parseToInt(json['checklist']);

    if (json['submissions'] != null) {
      submissions = <Submissions>[];
      json['submissions'].forEach((v) {
        submissions!.add(Submissions.fromJson(v));
      });
    }
  }

  // Helper method to safely parse int
  int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (options != null) {
      data['options'] = options!.map((v) => v.toJson()).toList();
    }
    data['room_id'] = roomId;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['ignore_now'] = ignoreNow;
    data['photo_required'] = photoRequired;
    data['checklist'] = checklist;
    if (submissions != null) {
      data['submissions'] = submissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Options {
  int? id;
  String? name;
  String? choice;
  int? checklistItem;

  Options({this.id, this.name, this.choice, this.checklistItem});

  Options.fromJson(Map<String, dynamic> json) {
    id = _parseToInt(json['id']);
    name = json['name'];
    choice = json['choice'];
    checklistItem = _parseToInt(json['checklist_item']);
  }

  // Helper method to safely parse int
  int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['choice'] = choice;
    data['checklist_item'] = checklistItem;
    return data;
  }
}

class StageHistory {
  int? id;
  int? project;
  int? building;
  int? stage;
  int? phaseId;
  dynamic flat;
  dynamic zone;
  dynamic room;
  bool? isCurrent;
  String? status;
  String? startedAt;
  dynamic completedAt;
  dynamic completedBy;
  dynamic completedByName;
  bool? crmHoto;
  dynamic crmDate;
  dynamic crmCompletedBy;
  dynamic crmCompletedByName;

  StageHistory(
      {this.id,
        this.project,
        this.building,
        this.stage,
        this.phaseId,
        this.flat,
        this.zone,
        this.room,
        this.isCurrent,
        this.status,
        this.startedAt,
        this.completedAt,
        this.completedBy,
        this.completedByName,
        this.crmHoto,
        this.crmDate,
        this.crmCompletedBy,
        this.crmCompletedByName});

  StageHistory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    project = json['project'];
    building = json['building'];
    stage = json['stage'];
    phaseId = json['phase_id'];
    flat = json['flat'];
    zone = json['zone'];
    room = json['room'];
    isCurrent = json['is_current'];
    status = json['status'];
    startedAt = json['started_at'];
    completedAt = json['completed_at'];
    completedBy = json['completed_by'];
    completedByName = json['completed_by_name'];
    crmHoto = json['crm_hoto'];
    crmDate = json['crm_date'];
    crmCompletedBy = json['crm_completed_by'];
    crmCompletedByName = json['crm_completed_by_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['project'] = project;
    data['building'] = building;
    data['stage'] = stage;
    data['phase_id'] = phaseId;
    data['flat'] = flat;
    data['zone'] = zone;
    data['room'] = room;
    data['is_current'] = isCurrent;
    data['status'] = status;
    data['started_at'] = startedAt;
    data['completed_at'] = completedAt;
    data['completed_by'] = completedBy;
    data['completed_by_name'] = completedByName;
    data['crm_hoto'] = crmHoto;
    data['crm_date'] = crmDate;
    data['crm_completed_by'] = crmCompletedBy;
    data['crm_completed_by_name'] = crmCompletedByName;
    return data;
  }
}
