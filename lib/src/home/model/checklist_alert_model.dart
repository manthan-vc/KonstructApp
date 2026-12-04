class ChecklistAlertModel {
  String? role;
  int? userId;
  int? totalProjects;
  int? totalNotifications;
  List<Projects>? projects;

  ChecklistAlertModel(
      {this.role,
        this.userId,
        this.totalProjects,
        this.totalNotifications,
        this.projects});

  ChecklistAlertModel.fromJson(Map<String, dynamic> json) {
    role = json['role'];
    userId = json['user_id'];
    totalProjects = json['total_projects'];
    totalNotifications = json['total_notifications'];
    if (json['projects'] != null) {
      projects = <Projects>[];
      json['projects'].forEach((v) {
        projects!.add(Projects.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['role'] = role;
    data['user_id'] = userId;
    data['total_projects'] = totalProjects;
    data['total_notifications'] = totalNotifications;
    if (projects != null) {
      data['projects'] = projects!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Projects {
  int? projectId;
  String? projectName;
  int? totalNotifications;
  List<Notifications>? notifications;

  Projects(
      {this.projectId,
        this.projectName,
        this.totalNotifications,
        this.notifications});

  Projects.fromJson(Map<String, dynamic> json) {
    projectId = json['project_id'];
    projectName = json['project_name'];
    totalNotifications = json['total_notifications'];
    if (json['notifications'] != null) {
      notifications = <Notifications>[];
      json['notifications'].forEach((v) {
        notifications!.add(Notifications.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['project_id'] = projectId;
    data['project_name'] = projectName;
    data['total_notifications'] = totalNotifications;
    if (notifications != null) {
      data['notifications'] =
          notifications!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Notifications {
  String? message;
  String? role;
  String? actionType;
  String? scopeType;
  int? checklistCount;
  List<int>? checklistIds;
  Tower? tower;
  Tower? floor;
  Tower? unit;
  Room? room;
  Room? phase;
  Room? stage;
  Filters? filters;

  Notifications(
      {this.message,
        this.role,
        this.actionType,
        this.scopeType,
        this.checklistCount,
        this.checklistIds,
        this.tower,
        this.floor,
        this.unit,
        this.room,
        this.phase,
        this.stage,
        this.filters});

  Notifications.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    role = json['role'];
    actionType = json['action_type'];
    scopeType = json['scope_type'];
    checklistCount = json['checklist_count'];
    checklistIds = json['checklist_ids'].cast<int>();
    tower = json['tower'] != null ? Tower.fromJson(json['tower']) : null;
    floor = json['floor'] != null ? Tower.fromJson(json['floor']) : null;
    unit = json['unit'] != null ? Tower.fromJson(json['unit']) : null;
    room = json['room'] != null ? Room.fromJson(json['room']) : null;
    phase = json['phase'] != null ? Room.fromJson(json['phase']) : null;
    stage = json['stage'] != null ? Room.fromJson(json['stage']) : null;
    filters =
    json['filters'] != null ? Filters.fromJson(json['filters']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['role'] = role;
    data['action_type'] = actionType;
    data['scope_type'] = scopeType;
    data['checklist_count'] = checklistCount;
    data['checklist_ids'] = checklistIds;
    if (tower != null) {
      data['tower'] = tower!.toJson();
    }
    if (floor != null) {
      data['floor'] = floor!.toJson();
    }
    if (unit != null) {
      data['unit'] = unit!.toJson();
    }
    if (room != null) {
      data['room'] = room!.toJson();
    }
    if (phase != null) {
      data['phase'] = phase!.toJson();
    }
    if (stage != null) {
      data['stage'] = stage!.toJson();
    }
    if (filters != null) {
      data['filters'] = filters!.toJson();
    }
    return data;
  }
}

class Tower {
  int? id;
  String? name;

  Tower({this.id, this.name});

  Tower.fromJson(Map<String, dynamic> json) {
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

class Room {
  int? id;
  String? name;

  Room({this.id, this.name});

  Room.fromJson(Map<String, dynamic> json) {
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

class Filters {
  int? projectId;
  String? roleId;
  int? towerId;
  int? levelId;
  int? flatId;
  int? roomId;
  int? phaseId;
  int? stageId;

  Filters(
      {this.projectId,
        this.roleId,
        this.towerId,
        this.levelId,
        this.flatId,
        this.roomId,
        this.phaseId,
        this.stageId});

  Filters.fromJson(Map<String, dynamic> json) {
    projectId = json['project_id'];
    roleId = json['role_id'];
    towerId = json['tower_id'];
    levelId = json['level_id'];
    flatId = json['flat_id'];
    roomId = json['room_id'];
    phaseId = json['phase_id'];
    stageId = json['stage_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['project_id'] = projectId;
    data['role_id'] = roleId;
    data['tower_id'] = towerId;
    data['level_id'] = levelId;
    data['flat_id'] = flatId;
    data['room_id'] = roomId;
    data['phase_id'] = phaseId;
    data['stage_id'] = stageId;
    return data;
  }
}
