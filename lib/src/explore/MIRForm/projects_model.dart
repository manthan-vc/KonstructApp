class ProjectModel {
  String? organizationLogo;
  List<Projects>? projects;

  ProjectModel({this.organizationLogo, this.projects});

  ProjectModel.fromJson(Map<String, dynamic> json) {
    organizationLogo = json['organization_logo'];
    if (json['projects'] != null) {
      projects = <Projects>[];
      json['projects'].forEach((v) {
        projects!.add(Projects.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['organization_logo'] = organizationLogo;
    if (projects != null) {
      data['projects'] = projects!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Projects {
  final int id;
  final String name;
  final int organizationId;
  final int? companyId;
  final int? entityId;
  final String image;
  final int createdBy;
  final List<Building> buildings;
  final bool skipSupervisory;
  final bool checklistRepoetory;
  final bool makerToChechker;

  Projects({
    required this.id,
    required this.name,
    required this.organizationId,
    this.companyId,
    this.entityId,
    required this.image,
    required this.createdBy,
    required this.buildings,
    required this.skipSupervisory,
    required this.checklistRepoetory,
    required this.makerToChechker,
  });

  factory Projects.fromJson(Map<String, dynamic> json) {
    return Projects(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      organizationId: json['organization_id'] ?? 0,
      companyId: json['company_id'],
      entityId: json['entity_id'],
      image: json['image'] ?? '',
      createdBy: json['created_by'] ?? 0,
      buildings: json['buildings'] != null
          ? (json['buildings'] as List)
              .map((b) => Building.fromJson(b))
              .toList()
          : [],
      skipSupervisory: json['skip_supervisory'] ?? false,
      checklistRepoetory: json['checklist_repoetory'] ?? false,
      makerToChechker: json['maker_to_chechker'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'organization_id': organizationId,
      'company_id': companyId,
      'entity_id': entityId,
      'image': image,
      'created_by': createdBy,
      'buildings': buildings.map((b) => b.toJson()).toList(),
      'skip_supervisory': skipSupervisory,
      'checklist_repoetory': checklistRepoetory,
      'maker_to_chechker': makerToChechker,
    };
  }
}

class Building {
  final int id;
  final String name;
  final int project;
  final List<dynamic> zones;

  Building({
    required this.id,
    required this.name,
    required this.project,
    required this.zones,
  });

  factory Building.fromJson(Map<String, dynamic> json) {
    return Building(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      project: json['project'] ?? 0,
      zones: json['zones'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'project': project,
      'zones': zones,
    };
  }
}
