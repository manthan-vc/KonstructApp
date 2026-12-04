class SafetyCategoryModel {
  int? id;
  int? orgId;
  int? projectId;
  String? name;
  String? description;
  bool? active;
  int? createdById;
  String? createdAt;
  String? updatedAt;

  SafetyCategoryModel(
      {this.id,
        this.orgId,
        this.projectId,
        this.name,
        this.description,
        this.active,
        this.createdById,
        this.createdAt,
        this.updatedAt});

  SafetyCategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orgId = json['org_id'];
    projectId = json['project_id'];
    name = json['name'];
    description = json['description'];
    active = json['active'];
    createdById = json['created_by_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['org_id'] = orgId;
    data['project_id'] = projectId;
    data['name'] = name;
    data['description'] = description;
    data['active'] = active;
    data['created_by_id'] = createdById;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
