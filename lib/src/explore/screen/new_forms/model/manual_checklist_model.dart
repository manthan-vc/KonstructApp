class ManualChecklistModel {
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
  int? createdById;
  String? createdAt;
  int? totalQuestions;
  int? completedQuestions;
  int? pendingQuestions;
  String? checklistDate;
  String? checklistTime;

  ManualChecklistModel(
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
        this.createdById,
        this.createdAt,
        this.totalQuestions,
        this.completedQuestions,
        this.pendingQuestions,
        this.checklistDate,
        this.checklistTime});

  ManualChecklistModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    template = json['template'];
    templateName = json['template_name'];
    projectId = json['project_id'] ??
        (json['project'] is Map ? json['project']['id'] : null);
    projectName = json['project_name'] ??
        (json['project'] is Map
            ? json['project']['name']
            : (json['project'] is String ? json['project'] : null));
    phaseId = json['phase_id'] ??
        (json['phase'] is Map ? json['phase']['id'] : null);
    phaseName = json['phase_name'] ??
        (json['phase'] is Map
            ? json['phase']['name']
            : (json['phase'] is String ? json['phase'] : null));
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
    createdById = json['created_by_id'];
    createdAt = json['created_at'];
    totalQuestions = json['total_questions'];
    completedQuestions = json['completed_questions'];
    pendingQuestions = json['pending_questions'];
    checklistDate = json['checklist_date'];
    checklistTime = json['checklist_time'];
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
    data['created_by_id'] = createdById;
    data['created_at'] = createdAt;
    data['total_questions'] = totalQuestions;
    data['completed_questions'] = completedQuestions;
    data['pending_questions'] = pendingQuestions;
    data['checklist_date'] = checklistDate;
    data['checklist_time'] = checklistTime;
    return data;
  }
}
