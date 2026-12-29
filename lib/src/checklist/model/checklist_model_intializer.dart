// Project imports:
import 'submission.dart';

class CheckListModelIntializer {
  int? count;
  dynamic next;
  dynamic previous;
  List<Checklist>? results; //ResultsIntializer

  CheckListModelIntializer(
      {this.count, this.next, this.previous, this.results});

  CheckListModelIntializer.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    next = json['next'];
    previous = json['previous'];
    if (json['results'] != null) {
      results = <Checklist>[]; //ResultsIntializer
      json['results'].forEach((v) {
        results!.add(Checklist.fromJson(v)); //ResultsIntializer
      });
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
    return data;
  }
}

class ResultsIntializer {
  int? roomId;
  dynamic roomDetails;
  List<Checklist>? checklists;

  ResultsIntializer({this.roomId, this.roomDetails, this.checklists});

  ResultsIntializer.fromJson(Map<String, dynamic> json) {
    roomId = json['room_id'];
    roomDetails = json['room_details'];
    if (json['checklists'] != null) {
      checklists = <Checklist>[];
      json['checklists'].forEach((v) {
        checklists!.add(Checklist.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['room_id'] = roomId;
    data['room_details'] = roomDetails;
    if (checklists != null) {
      data['checklists'] = checklists!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Checklist {
  int? id;
  List<Items>? items;
  String? name;
  String? description;
  String? status;
  String? userGeneratedId;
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
  String? initializedAt;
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
    this.initializedAt,
    this.updatedAt,
  });

  Checklist.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    name = json['name'];
    description = json['description'];
    status = json['status'];
    userGeneratedId = json['user_generated_id'];
    projectId = json['project_id'];
    buildingId = json['building_id'];
    zoneId = json['zone_id'];
    roomId = json['room_id'];
    flatId = json['flat_id'];
    subzoneId = json['subzone_id'];
    levelId = json['level_id'];
    purposeId = json['purpose_id'];
    phaseId = json['phase_id'];
    stageId = json['stage_id'];
    category = json['category'];
    categoryLevel1 = json['category_level1'];
    categoryLevel2 = json['category_level2'];
    categoryLevel3 = json['category_level3'];
    categoryLevel4 = json['category_level4'];
    categoryLevel5 = json['category_level5'];
    categoryLevel6 = json['category_level6'];
    remarks = json['remarks'];
    createdById = json['created_by_id'];
    createdAt = json['created_at'];
    initializedAt = json['initialized_at'];
    updatedAt = json['updated_at'];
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
    data['initialized_at'] = initializedAt;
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
    id = json['id'];
    if (json['options'] != null) {
      options = <Options>[];
      json['options'].forEach((v) {
        options!.add(Options.fromJson(v));
      });
    }
    roomId = json['room_id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    ignoreNow = json['ignore_now'];
    photoRequired = json['photo_required'];
    checklist = json['checklist'];
    if (json['submissions'] != null) {
      submissions = <Submissions>[];
      json['submissions'].forEach((v) {
        submissions!.add(Submissions.fromJson(v));
      });
    }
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
    id = json['id'];
    name = json['name'];
    choice = json['choice'];
    checklistItem = json['checklist_item'];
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
