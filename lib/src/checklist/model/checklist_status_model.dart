class ChecklistStatusModel {
  Flat? flat;
  Summary? summary;
  String? reportDate;
  Completion? completion;
  List<Stages>? stages;
  String? pdfUrl;

  ChecklistStatusModel({this.flat, this.summary, this.reportDate, this.completion, this.stages, this.pdfUrl});

  ChecklistStatusModel.fromJson(Map<String, dynamic> json) {
    flat = json['flat'] != null ? Flat.fromJson(json['flat']) : null;
    summary =
    json['summary'] != null ? Summary.fromJson(json['summary']) : null;
    reportDate = json['report_date'];
    completion = json['completion'] != null
        ? Completion.fromJson(json['completion'])
        : null;
    if (json['stages'] != null) {
      stages = <Stages>[];
      json['stages'].forEach((v) {
        stages!.add(Stages.fromJson(v));
      });
    }
    pdfUrl = json['pdf_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (flat != null) {
      data['flat'] = flat!.toJson();
    }
    if (summary != null) {
      data['summary'] = summary!.toJson();
    }
    data['report_date'] = reportDate;
    if (completion != null) {
      data['completion'] = completion!.toJson();
    }
    if (stages != null) {
      data['stages'] = stages!.map((v) => v.toJson()).toList();
    }
    data['pdf_url'] = pdfUrl;
    return data;
  }
}

class Flat {
  int? id;
  int? project;
  int? building;
  int? level;
  int? flattype;
  String? number;
  String? buildingName;
  String? levelName;
  String? flattypeName;

  Flat(
      {this.id,
        this.project,
        this.building,
        this.level,
        this.flattype,
        this.number,
        this.buildingName,
        this.levelName,
        this.flattypeName});

  Flat.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    project = json['project'];
    building = json['building'];
    level = json['level'];
    flattype = json['flattype'];
    number = json['number'];
    buildingName = json['building_name'];
    levelName = json['level_name'];
    flattypeName = json['flattype_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['project'] = project;
    data['building'] = building;
    data['level'] = level;
    data['flattype'] = flattype;
    data['number'] = number;
    data['building_name'] = buildingName;
    data['level_name'] = levelName;
    data['flattype_name'] = flattypeName;
    return data;
  }
}

class Summary {
  int? totalCheckpoints;
  int? pending;
  int? completed;
  int? rejected;

  Summary({this.totalCheckpoints, this.pending, this.completed, this.rejected});

  Summary.fromJson(Map<String, dynamic> json) {
    totalCheckpoints = json['total_checkpoints'];
    pending = json['pending'];
    completed = json['completed'];
    rejected = json['rejected'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_checkpoints'] = totalCheckpoints;
    data['pending'] = pending;
    data['completed'] = completed;
    data['rejected'] = rejected;
    return data;
  }
}

class Completion {
  bool? isCompleted;

  Completion({this.isCompleted});

  Completion.fromJson(Map<String, dynamic> json) {
    isCompleted = json['is_completed'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['is_completed'] = isCompleted;
    return data;
  }
}

class Stages {
  int? stageId;
  String? stageName;
  List<Checklists>? checklists;

  Stages({this.stageId, this.stageName, this.checklists});

  Stages.fromJson(Map<String, dynamic> json) {
    stageId = json['stage_id'];
    stageName = json['stage_name'];
    if (json['checklists'] != null) {
      checklists = <Checklists>[];
      json['checklists'].forEach((v) {
        checklists!.add(Checklists.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['stage_id'] = stageId;
    data['stage_name'] = stageName;
    if (checklists != null) {
      data['checklists'] = checklists!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Checklists {
  int? id;
  String? name;
  bool? isUserGenerated;
  List<Items>? items;

  Checklists({this.id, this.name, this.isUserGenerated, this.items});

  Checklists.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    isUserGenerated = json['is_user_generated'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['is_user_generated'] = isUserGenerated;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Items {
  String? title;
  String? status;
  List<Submissions>? submissions;

  Items({this.title, this.status, this.submissions});

  Items.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    status = json['status'];
    if (json['submissions'] != null) {
      submissions = <Submissions>[];
      json['submissions'].forEach((v) {
        submissions!.add(Submissions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['status'] = status;
    if (submissions != null) {
      data['submissions'] = submissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Submissions {
  String? status;
  dynamic makerName;
  dynamic supervisorName;
  String? checkerName;
  dynamic makerRemarks;
  dynamic supervisorRemarks;
  String? checkerRemarks;
  dynamic remarks;
  dynamic makerAt;
  dynamic supervisedAt;
  String? checkedAt;
  dynamic makerMedia;
  dynamic reviewerPhoto;
  String? inspectorPhoto;

  Submissions(
      {this.status,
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
        this.inspectorPhoto});

  Submissions.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    makerName = json['maker_name'];
    supervisorName = json['supervisor_name'];
    checkerName = json['checker_name'];
    makerRemarks = json['maker_remarks'];
    supervisorRemarks = json['supervisor_remarks'];
    checkerRemarks = json['checker_remarks'];
    remarks = json['remarks'];
    makerAt = json['maker_at'];
    supervisedAt = json['supervised_at'];
    checkedAt = json['checked_at'];
    makerMedia = json['maker_media'];
    reviewerPhoto = json['reviewer_photo'];
    inspectorPhoto = json['inspector_photo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['maker_name'] = makerName;
    data['supervisor_name'] = supervisorName;
    data['checker_name'] = checkerName;
    data['maker_remarks'] = makerRemarks;
    data['supervisor_remarks'] = supervisorRemarks;
    data['checker_remarks'] = checkerRemarks;
    data['remarks'] = remarks;
    data['maker_at'] = makerAt;
    data['supervised_at'] = supervisedAt;
    data['checked_at'] = checkedAt;
    data['maker_media'] = makerMedia;
    data['reviewer_photo'] = reviewerPhoto;
    data['inspector_photo'] = inspectorPhoto;
    return data;
  }
}
