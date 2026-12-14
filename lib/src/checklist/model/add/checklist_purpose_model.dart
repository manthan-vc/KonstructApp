class ChecklistPurposeModel {
  int? id;
  int? project;
  Name? name;
  bool? isActive;
  bool? isCurrent;

  ChecklistPurposeModel(
      {this.id, this.project, this.name, this.isActive, this.isCurrent});

  ChecklistPurposeModel.fromJson(Map<String, dynamic> json) {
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
  Purpose? purpose;
  int? assignedBy;
  String? assignedAt;

  Name(
      {this.id, this.clientId, this.purpose, this.assignedBy, this.assignedAt});

  Name.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    clientId = json['client_id'];
    purpose =
        json['purpose'] != null ? Purpose.fromJson(json['purpose']) : null;
    assignedBy = json['assigned_by'];
    assignedAt = json['assigned_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['client_id'] = clientId;
    if (purpose != null) {
      data['purpose'] = purpose!.toJson();
    }
    data['assigned_by'] = assignedBy;
    data['assigned_at'] = assignedAt;
    return data;
  }
}

class Purpose {
  int? id;
  String? name;
  int? createdBy;
  String? createdAt;

  Purpose({this.id, this.name, this.createdBy, this.createdAt});

  Purpose.fromJson(Map<String, dynamic> json) {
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
