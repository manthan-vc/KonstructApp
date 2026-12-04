class InitContextModel {
  int? projectId;
  int? purposeId;
  int? phaseId;
  int? stageId;
  int? buildingId;
  int? levelId;
  int? flatId;
  int? roomId;
  String? mode;
  List<Items>? items;
  int? totalItems;
  String? message;

  InitContextModel(
      {this.projectId,
        this.purposeId,
        this.phaseId,
        this.stageId,
        this.buildingId,
        this.levelId,
        this.flatId,
        this.roomId,
        this.mode,
        this.items,
        this.totalItems,
        this.message});

  InitContextModel.fromJson(Map<String, dynamic> json) {
    projectId = json['project_id'];
    purposeId = json['purpose_id'];
    phaseId = json['phase_id'];
    stageId = json['stage_id'];
    buildingId = json['building_id'];
    levelId = json['level_id'];
    flatId = json['flat_id'];
    roomId = json['room_id'];
    mode = json['mode'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    totalItems = json['total_items'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['project_id'] = projectId;
    data['purpose_id'] = purposeId;
    data['phase_id'] = phaseId;
    data['stage_id'] = stageId;
    data['building_id'] = buildingId;
    data['level_id'] = levelId;
    data['flat_id'] = flatId;
    data['room_id'] = roomId;
    data['mode'] = mode;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    data['total_items'] = totalItems;
    data['message'] = message;
    return data;
  }
}

class Items {
  String? type;
  int? templateId;
  int? templateVersion;
  String? questionTargetType;
  String? applicableScope;
  bool? roomWise;
  String? mode;
  List<RoomChecklists>? roomChecklists;
  int? totalTargetRooms;
  int? existingCount;
  int? missingCount;
  String? helpText;

  Items(
      {this.type,
        this.templateId,
        this.templateVersion,
        this.questionTargetType,
        this.applicableScope,
        this.roomWise,
        this.mode,
        this.roomChecklists,
        this.totalTargetRooms,
        this.existingCount,
        this.missingCount,
        this.helpText});

  Items.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    templateId = json['template_id'];
    templateVersion = json['template_version'];
    questionTargetType = json['question_target_type'];
    applicableScope = json['applicable_scope'];
    roomWise = json['room_wise'];
    mode = json['mode'];
    if (json['room_checklists'] != null) {
      roomChecklists = <RoomChecklists>[];
      json['room_checklists'].forEach((v) {
        roomChecklists!.add(RoomChecklists.fromJson(v));
      });
    }
    totalTargetRooms = json['total_target_rooms'];
    existingCount = json['existing_count'];
    missingCount = json['missing_count'];
    helpText = json['help_text'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    data['template_id'] = templateId;
    data['template_version'] = templateVersion;
    data['question_target_type'] = questionTargetType;
    data['applicable_scope'] = applicableScope;
    data['room_wise'] = roomWise;
    data['mode'] = mode;
    if (roomChecklists != null) {
      data['room_checklists'] =
          roomChecklists!.map((v) => v.toJson()).toList();
    }
    data['total_target_rooms'] = totalTargetRooms;
    data['existing_count'] = existingCount;
    data['missing_count'] = missingCount;
    data['help_text'] = helpText;
    return data;
  }
}

class RoomChecklists {
  int? roomId;
  bool? exists;
  int? checklistId;
  String? checklistStatus;
  String? initializedAt;

  RoomChecklists(
      {this.roomId,
        this.exists,
        this.checklistId,
        this.checklistStatus,
        this.initializedAt});

  RoomChecklists.fromJson(Map<String, dynamic> json) {
    roomId = json['room_id'];
    exists = json['exists'];
    checklistId = json['checklist_id'];
    checklistStatus = json['checklist_status'];
    initializedAt = json['initialized_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['room_id'] = roomId;
    data['exists'] = exists;
    data['checklist_id'] = checklistId;
    data['checklist_status'] = checklistStatus;
    data['initialized_at'] = initializedAt;
    return data;
  }
}
