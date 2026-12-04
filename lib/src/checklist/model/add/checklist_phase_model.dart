class ChecklistPhaseModel {
  int? id;
  int? project;
  Purpose? purpose;
  String? name;
  bool? isActive;
  int? sequence;

  ChecklistPhaseModel(
      {this.id,
        this.project,
        this.purpose,
        this.name,
        this.isActive,
        this.sequence});

  ChecklistPhaseModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    project = json['project'];
    purpose =
    json['purpose'] != null ? Purpose.fromJson(json['purpose']) : null;
    name = json['name'];
    isActive = json['is_active'];
    sequence = json['sequence'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['project'] = project;
    if (purpose != null) {
      data['purpose'] = purpose!.toJson();
    }
    data['name'] = name;
    data['is_active'] = isActive;
    data['sequence'] = sequence;
    return data;
  }
}

class Purpose {
  int? id;
  int? project;
  Name? name;
  bool? isActive;
  bool? isCurrent;

  Purpose({this.id, this.project, this.name, this.isActive, this.isCurrent});

  Purpose.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    project = json['project'];
    name = json['name'] != null ? Name.fromJson(json['name']) : null;
    isActive = json['is_active'];
    isCurrent = json['is_current'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['project'] = project;
    if (name != null) {
      data['name'] = name!.toJson();
    }
    data['is_active'] = isActive;
    data['is_current'] = isCurrent;
    return data;
  }
}

class Name {
  int? id;
  int? clientId;
  Purpose1? purpose1;
  int? assignedBy;
  String? assignedAt;

  Name(
      {this.id,
        this.clientId,
        this.purpose1,
        this.assignedBy,
        this.assignedAt});

  Name.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    clientId = json['client_id'];
    purpose1 = json['purpose'] != null
        ? Purpose1.fromJson(json['purpose'])
        : null;
    assignedBy = json['assigned_by'];
    assignedAt = json['assigned_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['client_id'] = clientId;
    if (purpose1 != null) {
      data['purpose'] = purpose1!.toJson();
    }
    data['assigned_by'] = assignedBy;
    data['assigned_at'] = assignedAt;
    return data;
  }
}

class Purpose1 {
  int? id;
  String? name;
  int? createdBy;
  String? createdAt;

  Purpose1({this.id, this.name, this.createdBy, this.createdAt});

  Purpose1.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    createdBy = json['created_by'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['created_by'] = createdBy;
    data['created_at'] = createdAt;
    return data;
  }
}
