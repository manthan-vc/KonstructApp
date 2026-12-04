class ProjectByUserModel {
  int? id;
  String? name;
  int? organizationId;
  int? companyId;
  dynamic entityId;
  String? image;
  int? createdBy;
  List<Buildings>? buildings;

  ProjectByUserModel(
      {this.id,
        this.name,
        this.organizationId,
        this.companyId,
        this.entityId,
        this.image,
        this.createdBy,
        this.buildings});

  ProjectByUserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    organizationId = json['organization_id'];
    companyId = json['company_id'];
    entityId = json['entity_id'];
    image = json['image'];
    createdBy = json['created_by'];
    if (json['buildings'] != null) {
      buildings = <Buildings>[];
      json['buildings'].forEach((v) {
        buildings!.add(Buildings.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['organization_id'] = organizationId;
    data['company_id'] = companyId;
    data['entity_id'] = entityId;
    data['image'] = image;
    data['created_by'] = createdBy;
    if (buildings != null) {
      data['buildings'] = buildings!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Buildings {
  int? id;
  String? name;
  int? project;
  List<Zones>? zones;

  Buildings({this.id, this.name, this.project, this.zones});

  Buildings.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    project = json['project'];
    if (json['zones'] != null) {
      zones = <Zones>[];
      json['zones'].forEach((v) {
        zones!.add(Zones.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['project'] = project;
    if (zones != null) {
      data['zones'] = zones!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Zones {
  int? id;
  String? name;

  Zones({this.id, this.name});

  Zones.fromJson(Map<String, dynamic> json) {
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
