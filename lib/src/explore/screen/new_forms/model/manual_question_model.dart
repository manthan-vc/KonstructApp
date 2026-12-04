class ManualQuestionModel {
  int? id;
  int? template;
  String? templateName;
  int? projectId;
  String? projectName;
  int? phaseId;
  String? phaseName;
  int? stageId;
  String? stageName;
  int? towerId;
  String? towerName;
  int? floorId;
  String? floorName;
  int? unitId;
  String? unitName;
  String? locationText;
  String? status;
  int? completedById;
  int? createdById;
  String? completedAt;
  String? remarks;
  String? createdAt;
  List<QuestionThreads>? questionThreads;

  ManualQuestionModel(
      {this.id,
        this.template,
        this.templateName,
        this.projectId,
        this.projectName,
        this.phaseId,
        this.phaseName,
        this.stageId,
        this.stageName,
        this.towerId,
        this.towerName,
        this.floorId,
        this.floorName,
        this.unitId,
        this.unitName,
        this.locationText,
        this.status,
        this.completedById,
        this.createdById,
        this.completedAt,
        this.remarks,
        this.createdAt,
        this.questionThreads});

  ManualQuestionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    template = json['template'];
    templateName = json['template_name'];
    projectId = json['project_id'];
    projectName = json['project_name'];
    phaseId = json['phase_id'];
    phaseName = json['phase_name'];
    stageId = json['stage_id'];
    stageName = json['stage_name'];
    towerId = json['tower_id'];
    towerName = json['tower_name'];
    floorId = json['floor_id'];
    floorName = json['floor_name'];
    unitId = json['unit_id'];
    unitName = json['unit_name'];
    locationText = json['location_text'];
    status = json['status'];
    completedById = json['completed_by_id'];
    createdById = json['created_by_id'];
    completedAt = json['completed_at'];
    remarks = json['remarks'];
    createdAt = json['created_at'];
    if (json['question_threads'] != null) {
      questionThreads = <QuestionThreads>[];
      json['question_threads'].forEach((v) {
        questionThreads!.add(QuestionThreads.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['template'] = template;
    data['template_name'] = templateName;
    data['project_id'] = projectId;
    data['project_name'] = projectName;
    data['phase_id'] = phaseId;
    data['phase_name'] = phaseName;
    data['stage_id'] = stageId;
    data['stage_name'] = stageName;
    data['tower_id'] = towerId;
    data['tower_name'] = towerName;
    data['floor_id'] = floorId;
    data['floor_name'] = floorName;
    data['unit_id'] = unitId;
    data['unit_name'] = unitName;
    data['location_text'] = locationText;
    data['status'] = status;
    data['completed_by_id'] = completedById;
    data['created_by_id'] = createdById;
    data['completed_at'] = completedAt;
    data['remarks'] = remarks;
    data['created_at'] = createdAt;
    if (questionThreads != null) {
      data['question_threads'] =
          questionThreads!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QuestionThreads {
  int? id;
  Question? question;
  bool? isCompleted;
  int? completedById;
  String? completedAt;
  String? latestAction;
  int? latestActionById;
  String? latestActionAt;
  List<Routings>? routings;
  List<CurrentAssignees>? currentAssignees;
  List<Responses>? responses;

  QuestionThreads(
      {this.id,
        this.question,
        this.isCompleted,
        this.completedById,
        this.completedAt,
        this.latestAction,
        this.latestActionById,
        this.latestActionAt,
        this.routings,
        this.currentAssignees,
        this.responses});

  QuestionThreads.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    question = json['question'] != null
        ? Question.fromJson(json['question'])
        : null;
    isCompleted = json['is_completed'];
    completedById = json['completed_by_id'];
    completedAt = json['completed_at'];
    latestAction = json['latest_action'];
    latestActionById = json['latest_action_by_id'];
    latestActionAt = json['latest_action_at'];
    if (json['routings'] != null) {
      routings = <Routings>[];
      json['routings'].forEach((v) {
        routings!.add(Routings.fromJson(v));
      });
    }
    if (json['current_assignees'] != null) {
      currentAssignees = <CurrentAssignees>[];
      json['current_assignees'].forEach((v) {
        currentAssignees!.add(CurrentAssignees.fromJson(v));
      });
    }
    if (json['responses'] != null) {
      responses = <Responses>[];
      json['responses'].forEach((v) {
        responses!.add(Responses.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (question != null) {
      data['question'] = question!.toJson();
    }
    data['is_completed'] = isCompleted;
    data['completed_by_id'] = completedById;
    data['completed_at'] = completedAt;
    data['latest_action'] = latestAction;
    data['latest_action_by_id'] = latestActionById;
    data['latest_action_at'] = latestActionAt;
    if (routings != null) {
      data['routings'] = routings!.map((v) => v.toJson()).toList();
    }
    if (currentAssignees != null) {
      data['current_assignees'] =
          currentAssignees!.map((v) => v.toJson()).toList();
    }
    if (responses != null) {
      data['responses'] = responses!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Question {
  int? id;
  String? title;
  bool? photoRequired;
  int? sequence;
  Section? section;
  List<Options>? options;

  Question(
      {this.id,
        this.title,
        this.photoRequired,
        this.sequence,
        this.section,
        this.options});

  Question.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    photoRequired = json['photo_required'];
    sequence = json['sequence'];
    section =
    json['section'] != null ? Section.fromJson(json['section']) : null;
    if (json['options'] != null) {
      options = <Options>[];
      json['options'].forEach((v) {
        options!.add(Options.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['photo_required'] = photoRequired;
    data['sequence'] = sequence;
    if (section != null) {
      data['section'] = section!.toJson();
    }
    if (options != null) {
      data['options'] = options!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Section {
  int? id;
  String? title;

  Section({this.id, this.title});

  Section.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    return data;
  }
}

class Options {
  int? id;
  String? name;
  String? choice;

  Options({this.id, this.name, this.choice});

  Options.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    choice = json['choice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['choice'] = choice;
    return data;
  }
}

class Routings {
  int? id;
  int? fromUserId;
  String? fromUserName;
  String? fromRole;
  List<AssignedUsers>? assignedUsers;
  int? actionById;
  String? action;
  int? respondedById;
  String? respondedByName;
  String? status;
  bool? isActive;
  String? remarks;
  String? actedAt;
  String? createdAt;

  Routings(
      {this.id,
        this.fromUserId,
        this.fromUserName,
        this.fromRole,
        this.assignedUsers,
        this.actionById,
        this.action,
        this.respondedById,
        this.respondedByName,
        this.status,
        this.isActive,
        this.remarks,
        this.actedAt,
        this.createdAt});

  Routings.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fromUserId = json['from_user_id'];
    fromUserName = json['from_user_name'];
    fromRole = json['from_role'];
    if (json['assigned_users'] != null) {
      assignedUsers = <AssignedUsers>[];
      json['assigned_users'].forEach((v) {
        assignedUsers!.add(AssignedUsers.fromJson(v));
      });
    }
    actionById = json['action_by_id'];
    action = json['action'];
    respondedById = json['responded_by_id'];
    respondedByName = json['responded_by_name'];
    status = json['status'];
    isActive = json['is_active'];
    remarks = json['remarks'];
    actedAt = json['acted_at'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['from_user_id'] = fromUserId;
    data['from_user_name'] = fromUserName;
    data['from_role'] = fromRole;
    if (assignedUsers != null) {
      data['assigned_users'] =
          assignedUsers!.map((v) => v.toJson()).toList();
    }
    data['action_by_id'] = actionById;
    data['action'] = action;
    data['responded_by_id'] = respondedById;
    data['responded_by_name'] = respondedByName;
    data['status'] = status;
    data['is_active'] = isActive;
    data['remarks'] = remarks;
    data['acted_at'] = actedAt;
    data['created_at'] = createdAt;
    return data;
  }
}

class AssignedUsers {
  int? userId;
  String? name;
  String? role;
  String? status;
  String? actedAt;

  AssignedUsers({this.userId, this.name, this.role, this.status, this.actedAt});

  AssignedUsers.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    name = json['name'];
    role = json['role'];
    status = json['status'];
    actedAt = json['acted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['name'] = name;
    data['role'] = role;
    data['status'] = status;
    data['acted_at'] = actedAt;
    return data;
  }
}

class CurrentAssignees {
  int? routingId;
  int? userId;
  String? name;
  String? role;
  String? status;
  String? action;
  String? assignedAt;

  CurrentAssignees(
      {this.routingId,
        this.userId,
        this.name,
        this.role,
        this.status,
        this.action,
        this.assignedAt});

  CurrentAssignees.fromJson(Map<String, dynamic> json) {
    routingId = json['routing_id'];
    userId = json['user_id'];
    name = json['name'];
    role = json['role'];
    status = json['status'];
    action = json['action'];
    assignedAt = json['assigned_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['routing_id'] = routingId;
    data['user_id'] = userId;
    data['name'] = name;
    data['role'] = role;
    data['status'] = status;
    data['action'] = action;
    data['assigned_at'] = assignedAt;
    return data;
  }
}

class Responses {
  int? id;
  int? submittedById;
  int? selectedOption;
  String? remarks;
  List<Images>? images;
  String? createdAt;

  Responses(
      {this.id,
        this.submittedById,
        this.selectedOption,
        this.remarks,
        this.images,
        this.createdAt});

  Responses.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    submittedById = json['submitted_by_id'];
    selectedOption = json['selected_option'];
    remarks = json['remarks'];
    if (json['images'] != null) {
      images = <Images>[];
      json['images'].forEach((v) {
        images!.add(Images.fromJson(v));
      });
    }
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['submitted_by_id'] = submittedById;
    data['selected_option'] = selectedOption;
    data['remarks'] = remarks;
    if (images != null) {
      data['images'] = images!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = createdAt;
    return data;
  }
}

class Images {
  int? id;
  String? image;
  String? createdAt;

  Images({this.id, this.image, this.createdAt});

  Images.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    image = json['image'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['image'] = image;
    data['created_at'] = createdAt;
    return data;
  }
}
