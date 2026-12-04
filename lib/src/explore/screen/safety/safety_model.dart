class SafetyItemInstance {
  int? id;
  int? rowIndex;
  String? itemName;

  SafetyItemInstance({this.id, this.rowIndex, this.itemName});

  SafetyItemInstance.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rowIndex = json['row_index'];
    itemName = json['item_name'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'row_index': rowIndex,
      'item_name': itemName,
    };
  }
}

class ReportHeaderMeta {
  String? formatNo;
  String? revisionNo;
  String? issuedDate;
  String? revisionDate;
  String? project;
  String? inspectionReportNo;
  String? nameOfContractor;
  String? dateOfInspection;
  String? makeModel;
  String? location;
  String? identificationNo;

  ReportHeaderMeta({
    this.formatNo,
    this.revisionNo,
    this.issuedDate,
    this.revisionDate,
    this.project,
    this.inspectionReportNo,
    this.nameOfContractor,
    this.dateOfInspection,
    this.makeModel,
    this.location,
    this.identificationNo,
  });

  ReportHeaderMeta.fromJson(Map<String, dynamic> json) {
    formatNo = json['format_no'];
    revisionNo = json['revision_no'];
    issuedDate = json['issued_date'];
    revisionDate = json['revision_date'];
    project = json['project'];
    inspectionReportNo = json['inspection_report_no'];
    nameOfContractor = json['name_of_contractor'] ?? json['contractor_name'];
    dateOfInspection = json['date_of_inspection'];
    makeModel = json['make_model'];
    location = json['location'];
    identificationNo = json['identification_no'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['format_no'] = formatNo;
    data['revision_no'] = revisionNo;
    data['issued_date'] = issuedDate;
    data['revision_date'] = revisionDate;
    data['project'] = project;
    data['inspection_report_no'] = inspectionReportNo;
    data['name_of_contractor'] = nameOfContractor;
    data['date_of_inspection'] = dateOfInspection;
    data['make_model'] = makeModel;
    data['location'] = location;
    data['identification_no'] = identificationNo;
    return data;
  }
}

class SafetyModel {
  int? id;
  String? name;
  int? projectId;
  String? status;
  int? safetyTemplateId;
  String? templateTitle;
  int? assignedCheckerId;
  int? currentAssigneeId;
  String? currentAssigneeName;
  String? currentAssigneeRole;
  String? contractorName;
  String? inspectionReportNo;
  String? makerName;
  String? createdByName;
  String? userName;
  String? filledBy;
  ReportHeaderMeta? reportHeaderMeta;
  int? assignmentCount;
  int? itemsCount;
  int? itemInstanceCount;
  int? makerRejectedPoints;
  ReviewState? reviewState;
  bool? makerInWorkflow;
  String? createdAt;
  bool? isMultiItem;
  List<SafetyItemInstance>? itemInstances;

  SafetyModel({
    this.id,
    this.name,
    this.projectId,
    this.status,
    this.safetyTemplateId,
    this.templateTitle,
    this.assignedCheckerId,
    this.currentAssigneeId,
    this.currentAssigneeName,
    this.currentAssigneeRole,
    this.contractorName,
    this.inspectionReportNo,
    this.makerName,
    this.createdByName,
    this.userName,
    this.filledBy,
    this.reportHeaderMeta,
    this.assignmentCount,
    this.itemsCount,
    this.itemInstanceCount,
    this.makerRejectedPoints,
    this.reviewState,
    this.makerInWorkflow,
    this.createdAt,
    this.isMultiItem,
    this.itemInstances,
  });

  SafetyModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    projectId = json['project_id'];
    status = json['status'];
    safetyTemplateId = json['safety_template_id'];
    templateTitle = json['template_title'];
    assignedCheckerId = json['assigned_checker_id'];
    currentAssigneeId = json['current_assignee_id'];
    currentAssigneeName = json['current_assignee_name'];
    currentAssigneeRole = json['current_assignee_role'];
    reportHeaderMeta = json['report_header_meta'] != null
        ? ReportHeaderMeta.fromJson(json['report_header_meta'])
        : null;
    contractorName = json['contractor_name'] ??
        json['name_of_contractor'] ??
        reportHeaderMeta?.nameOfContractor;
    inspectionReportNo = json['inspection_report_no'] ??
        reportHeaderMeta?.inspectionReportNo;
    makerName = json['maker_name'];
    createdByName = json['created_by_name'] ?? json['creator_name'];
    userName = json['user_name'];
    filledBy = json['filled_by'];
    assignmentCount = json['assignment_count'];
    itemsCount = json['items_count'];
    itemInstanceCount = json['item_instance_count'] ??
        json['item_instances_count'] ??
        json['items_count'] ??
        (json['item_instances'] as List?)?.length;
    makerRejectedPoints = json['maker_rejected_points'];
    reviewState = json['review_state'] != null
        ? ReviewState.fromJson(json['review_state'])
        : null;
    makerInWorkflow = json['maker_in_workflow'];
    createdAt = json['created_at'];
    isMultiItem = json['is_multi_item'];
    itemInstances = (json['item_instances'] as List? ?? [])
        .map((e) => SafetyItemInstance.fromJson(e))
        .toList();
  }

  int get effectiveEquipmentCount {
    if (itemInstanceCount != null && itemInstanceCount! > 0) {
      return itemInstanceCount!;
    }
    if (itemInstances != null && itemInstances!.isNotEmpty) {
      return itemInstances!.length;
    }
    if (itemsCount != null && itemsCount! > 0) {
      return itemsCount!;
    }
    return 0;
  }

  String get displayContractor {
    if (contractorName != null && contractorName!.trim().isNotEmpty) {
      return contractorName!.trim();
    }
    if (reportHeaderMeta?.nameOfContractor != null &&
        reportHeaderMeta!.nameOfContractor!.trim().isNotEmpty) {
      return reportHeaderMeta!.nameOfContractor!.trim();
    }
    return "";
  }

  String get displayInspectionReportNo {
    if (inspectionReportNo != null && inspectionReportNo!.trim().isNotEmpty) {
      return inspectionReportNo!.trim();
    }
    if (reportHeaderMeta?.inspectionReportNo != null &&
        reportHeaderMeta!.inspectionReportNo!.trim().isNotEmpty) {
      return reportHeaderMeta!.inspectionReportNo!.trim();
    }
    return "";
  }

  String get displayFilledBy {
    if (makerName != null && makerName!.trim().isNotEmpty) {
      return makerName!.trim();
    }
    if (filledBy != null && filledBy!.trim().isNotEmpty) {
      return filledBy!.trim();
    }
    if (createdByName != null && createdByName!.trim().isNotEmpty) {
      return createdByName!.trim();
    }
    if (userName != null && userName!.trim().isNotEmpty) {
      return userName!.trim();
    }
    if (currentAssigneeName != null && currentAssigneeName!.trim().isNotEmpty) {
      return currentAssigneeName!.trim();
    }
    return "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['project_id'] = projectId;
    data['status'] = status;
    data['safety_template_id'] = safetyTemplateId;
    data['template_title'] = templateTitle;
    data['assigned_checker_id'] = assignedCheckerId;
    data['current_assignee_id'] = currentAssigneeId;
    data['current_assignee_name'] = currentAssigneeName;
    data['current_assignee_role'] = currentAssigneeRole;
    data['contractor_name'] = contractorName;
    data['inspection_report_no'] = inspectionReportNo;
    data['maker_name'] = makerName;
    data['created_by_name'] = createdByName;
    data['user_name'] = userName;
    data['filled_by'] = filledBy;
    if (reportHeaderMeta != null) {
      data['report_header_meta'] = reportHeaderMeta!.toJson();
    }
    data['assignment_count'] = assignmentCount;
    data['items_count'] = itemsCount;
    data['maker_rejected_points'] = makerRejectedPoints;
    if (reviewState != null) {
      data['review_state'] = reviewState!.toJson();
    }
    data['maker_in_workflow'] = makerInWorkflow;
    data['created_at'] = createdAt;
    data['is_multi_item'] = isMultiItem;
    data['item_instances'] = itemInstances
        ?.map((e) => {
              'id': e.id,
              'row_index': e.rowIndex,
              'item_name': e.itemName
            })
        .toList();
    return data;
  }
}

class ReviewState {
  String? approvalMode;
  int? maxReviewRounds;
  int? completedReviewRounds;
  int? currentRound;
  bool? isFirstReview;
  bool? maxRoundReached;
  bool? isClosed;
  String? closedReason;

  ReviewState({
    this.approvalMode,
    this.maxReviewRounds,
    this.completedReviewRounds,
    this.currentRound,
    this.isFirstReview,
    this.maxRoundReached,
    this.isClosed,
    this.closedReason,
  });

  ReviewState.fromJson(Map<String, dynamic> json) {
    approvalMode = json['approval_mode'];
    maxReviewRounds = json['max_review_rounds'];
    completedReviewRounds = json['completed_review_rounds'];
    currentRound = json['current_round'];
    isFirstReview = json['is_first_review'];
    maxRoundReached = json['max_round_reached'];
    isClosed = json['is_closed'];
    closedReason = json['closed_reason'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['approval_mode'] = approvalMode;
    data['max_review_rounds'] = maxReviewRounds;
    data['completed_review_rounds'] = completedReviewRounds;
    data['current_round'] = currentRound;
    data['is_first_review'] = isFirstReview;
    data['max_round_reached'] = maxRoundReached;
    data['is_closed'] = isClosed;
    data['closed_reason'] = closedReason;
    return data;
  }
}
