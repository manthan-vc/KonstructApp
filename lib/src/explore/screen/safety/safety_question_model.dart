class SafetyQuestionModel {
  int? id;
  String? name;
  int? projectId;
  String? status;
  int? safetyTemplateId;
  String? templateTitle;
  ReportHeaderMeta? reportHeaderMeta;
  List<ReportHeaderFields>? reportHeaderFields;
  int? assignedCheckerId;
  List<WorkflowAssignments>? workflowAssignments;
  int? currentAssigneeId;
  String? currentAssigneeName;
  String? currentAssigneeRole;
  ReviewState? reviewState;
  String? makerName;
  String? checkerName;
  String? makerSignature;
  String? checkerSignature;
  Signoff? contractorCheckerSignoff;
  Signoff? internalCheckerSignoff;
  String? safetyFlowMode;
  String? currentCheckerScope;
  String? contractorCheckerName;
  String? contractorCheckerRespondedAt;
  List<Items>? items;
  String? createdAt;

  SafetyQuestionModel(
      {this.id,
        this.name,
        this.projectId,
        this.status,
        this.safetyTemplateId,
        this.templateTitle,
        this.reportHeaderMeta,
        this.reportHeaderFields,
        this.assignedCheckerId,
        this.workflowAssignments,
        this.currentAssigneeId,
        this.currentAssigneeName,
        this.currentAssigneeRole,
        this.reviewState,
        this.makerName,
        this.checkerName,
        this.makerSignature,
        this.checkerSignature,
        this.contractorCheckerSignoff,
        this.internalCheckerSignoff,
        this.safetyFlowMode,
        this.currentCheckerScope,
        this.contractorCheckerName,
        this.contractorCheckerRespondedAt,
        this.items,
        this.createdAt});

  SafetyQuestionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    projectId = json['project_id'];
    status = json['status'];
    safetyTemplateId = json['safety_template_id'];
    templateTitle = json['template_title'];
    reportHeaderMeta = json['report_header_meta'] != null
        ? ReportHeaderMeta.fromJson(json['report_header_meta'])
        : null;
    if (json['report_header_fields'] != null) {
      reportHeaderFields = <ReportHeaderFields>[];
      json['report_header_fields'].forEach((v) {
        reportHeaderFields!.add(ReportHeaderFields.fromJson(v));
      });
    }
    assignedCheckerId = json['assigned_checker_id'];
    if (json['workflow_assignments'] != null) {
      workflowAssignments = <WorkflowAssignments>[];
      json['workflow_assignments'].forEach((v) {
        workflowAssignments!.add(WorkflowAssignments.fromJson(v));
      });
    }
    currentAssigneeId = json['current_assignee_id'];
    currentAssigneeName = json['current_assignee_name'];
    currentAssigneeRole = json['current_assignee_role'];
    reviewState = json['review_state'] != null
        ? ReviewState.fromJson(json['review_state'])
        : null;
    makerName = json['maker_name'];
    checkerName = json['checker_name'];
    makerSignature = json['maker_signature'];
    checkerSignature = json['checker_signature'];
    contractorCheckerSignoff = json['contractor_checker_signoff'] != null
        ? Signoff.fromJson(json['contractor_checker_signoff'])
        : null;
    internalCheckerSignoff = json['internal_checker_signoff'] != null
        ? Signoff.fromJson(json['internal_checker_signoff'])
        : null;
    safetyFlowMode = json['safety_flow_mode'];
    currentCheckerScope = json['current_checker_scope'];
    contractorCheckerName = json['contractor_checker_name'];
    contractorCheckerRespondedAt = json['contractor_checker_responded_at'];
    if (json['items'] != null) {
      items = <Items>[];
      json['items'].forEach((v) {
        items!.add(Items.fromJson(v));
      });
    }
    createdAt = json['created_at'];
  }

  String? get effectiveCheckerSignature {
    if (checkerSignature != null && checkerSignature!.isNotEmpty) {
      return checkerSignature;
    }
    if (contractorCheckerSignoff?.signature != null &&
        contractorCheckerSignoff!.signature!.isNotEmpty) {
      return contractorCheckerSignoff!.signature;
    }
    if (internalCheckerSignoff?.signature != null &&
        internalCheckerSignoff!.signature!.isNotEmpty) {
      return internalCheckerSignoff!.signature;
    }
    return null;
  }

  String? get effectiveCheckerName {
    if (contractorCheckerSignoff?.actorName != null &&
        contractorCheckerSignoff!.actorName!.isNotEmpty) {
      return contractorCheckerSignoff!.actorName;
    }
    if (internalCheckerSignoff?.actorName != null &&
        internalCheckerSignoff!.actorName!.isNotEmpty) {
      return internalCheckerSignoff!.actorName;
    }
    if (checkerName != null && checkerName!.isNotEmpty) {
      return checkerName;
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['project_id'] = projectId;
    data['status'] = status;
    data['safety_template_id'] = safetyTemplateId;
    data['template_title'] = templateTitle;
    if (reportHeaderMeta != null) {
      data['report_header_meta'] = reportHeaderMeta!.toJson();
    }
    if (reportHeaderFields != null) {
      data['report_header_fields'] =
          reportHeaderFields!.map((v) => v.toJson()).toList();
    }
    data['assigned_checker_id'] = assignedCheckerId;
    if (workflowAssignments != null) {
      data['workflow_assignments'] =
          workflowAssignments!.map((v) => v.toJson()).toList();
    }
    data['current_assignee_id'] = currentAssigneeId;
    data['current_assignee_name'] = currentAssigneeName;
    data['current_assignee_role'] = currentAssigneeRole;
    if (reviewState != null) {
      data['review_state'] = reviewState!.toJson();
    }
    data['maker_name'] = makerName;
    data['checker_name'] = checkerName;
    data['maker_signature'] = makerSignature;
    data['checker_signature'] = checkerSignature;
    if (contractorCheckerSignoff != null) {
      data['contractor_checker_signoff'] = contractorCheckerSignoff!.toJson();
    }
    if (internalCheckerSignoff != null) {
      data['internal_checker_signoff'] = internalCheckerSignoff!.toJson();
    }
    data['safety_flow_mode'] = safetyFlowMode;
    data['current_checker_scope'] = currentCheckerScope;
    data['contractor_checker_name'] = contractorCheckerName;
    data['contractor_checker_responded_at'] = contractorCheckerRespondedAt;
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = createdAt;
    return data;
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
  String? customField13;
  String? customField14;
  String? customField15;
  String? location;
  String? identificationNo;

  ReportHeaderMeta(
      {this.formatNo,
        this.revisionNo,
        this.issuedDate,
        this.revisionDate,
        this.project,
        this.inspectionReportNo,
        this.nameOfContractor,
        this.dateOfInspection,
        this.makeModel,
        this.customField13,
        this.customField14,
        this.customField15,
        this.location,
        this.identificationNo});

  ReportHeaderMeta.fromJson(Map<String, dynamic> json) {
    formatNo = json['format_no'];
    revisionNo = json['revision_no'];
    issuedDate = json['issued_date'];
    revisionDate = json['revision_date'];
    project = json['project'];
    inspectionReportNo = json['inspection_report_no'];
    nameOfContractor = json['name_of_contractor'];
    dateOfInspection = json['date_of_inspection'];
    makeModel = json['make_model'];
    customField13 = json['custom_field_13'];
    customField14 = json['custom_field_14'];
    customField15 = json['custom_field_15'];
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
    data['custom_field_13'] = customField13;
    data['custom_field_14'] = customField14;
    data['custom_field_15'] = customField15;
    data['location'] = location;
    data['identification_no'] = identificationNo;
    return data;
  }
}

class ReportHeaderFields {
  String? key;
  String? label;
  int? orderIndex;
  int? rowIndex;
  int? columnIndex;
  String? source;
  String? inputType;
  String? defaultValue;
  String? systemKey;
  bool? required;
  bool? editableByMaker;
  bool? visibleInReport;
  bool? visibleInPreview;
  ValidationConfig? validationConfig;
  String? value;

  ReportHeaderFields(
      {this.key,
        this.label,
        this.orderIndex,
        this.rowIndex,
        this.columnIndex,
        this.source,
        this.inputType,
        this.defaultValue,
        this.systemKey,
        this.required,
        this.editableByMaker,
        this.visibleInReport,
        this.visibleInPreview,
        this.validationConfig,
        this.value});

  ReportHeaderFields.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    label = json['label'];
    orderIndex = json['order_index'];
    rowIndex = json['row_index'];
    columnIndex = json['column_index'];
    source = json['source'];
    inputType = json['input_type'];
    defaultValue = json['default_value'];
    systemKey = json['system_key'];
    required = json['required'];
    editableByMaker = json['editable_by_maker'];
    visibleInReport = json['visible_in_report'];
    visibleInPreview = json['visible_in_preview'];
    validationConfig = json['validation_config'] != null
        ? ValidationConfig.fromJson(json['validation_config'])
        : null;
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['label'] = label;
    data['order_index'] = orderIndex;
    data['row_index'] = rowIndex;
    data['column_index'] = columnIndex;
    data['source'] = source;
    data['input_type'] = inputType;
    data['default_value'] = defaultValue;
    data['system_key'] = systemKey;
    data['required'] = required;
    data['editable_by_maker'] = editableByMaker;
    data['visible_in_report'] = visibleInReport;
    data['visible_in_preview'] = visibleInPreview;
    if (validationConfig != null) {
      data['validation_config'] = validationConfig!.toJson();
    }
    data['value'] = value;
    return data;
  }
}

class ValidationConfig {
  String? formatNo;
  String? revisionNo;

  ValidationConfig({this.formatNo, this.revisionNo});

  ValidationConfig.fromJson(Map<String, dynamic> json) {
    formatNo = json['format_no'];
    revisionNo = json['revision_no'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['format_no'] = formatNo;
    data['revision_no'] = revisionNo;
    return data;
  }
}

class WorkflowAssignments {
  int? orderIndex;
  String? role;
  int? userId;
  String? userName;

  WorkflowAssignments({this.orderIndex, this.role, this.userId, this.userName});

  WorkflowAssignments.fromJson(Map<String, dynamic> json) {
    orderIndex = json['order_index'];
    role = json['role'];
    userId = json['user_id'];
    userName = json['user_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_index'] = orderIndex;
    data['role'] = role;
    data['user_id'] = userId;
    data['user_name'] = userName;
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

  ReviewState(
      {this.approvalMode,
        this.maxReviewRounds,
        this.completedReviewRounds,
        this.currentRound,
        this.isFirstReview,
        this.maxRoundReached,
        this.isClosed,
        this.closedReason});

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

class Items {
  int? id;
  String? title;
  String? description;
  String? quantityValue;
  String? status;
  bool? photoRequired;
  List<String>? options;
  List<Submissions>? submissions;

  Items(
      {this.id,
        this.title,
        this.description,
        this.quantityValue,
        this.status,
        this.photoRequired,
        this.options,
        this.submissions});

  Items.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    quantityValue = json['quantity_value']?.toString() ?? json['quantity']?.toString();
    status = json['status'];
    photoRequired = json['photo_required'];
    if (json['options'] != null) {
      options = json['options'].cast<String>();
    }
    if (json['submissions'] != null) {
      submissions = <Submissions>[];
      json['submissions'].forEach((v) {
        submissions!.add(Submissions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['quantity_value'] = quantityValue;
    data['status'] = status;
    data['photo_required'] = photoRequired;
    data['options'] = options;
    if (submissions != null) {
      data['submissions'] = submissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Submissions {
  int? id;
  int? rowIndex;
  String? status;
  int? makerId;
  int? checkerId;
  bool? hasPhoto;
  String? latestMakerAnswer;
  int? latestMakerRoundNo;
  String? latestMakerName;
  bool? isRejectedForMaker;
  bool? hasCheckerObjection;
  bool? isPendingChecker;
  bool? isResubmittedAfterRejection;
  String? photoUrl;
  String? makerRemarks;
  String? checkerRemarks;
  String? supervisorRemarks;
  String? latestMakerRemarks;
  String? latestCheckerRemarks;
  String? latestCheckerRejectRemarks;
  String? latestMakerPhotoUrl;
  String? latestCheckerPhotoUrl;
  String? latestCheckerRejectPhotoUrl;

  Submissions(
      {this.id,
        this.rowIndex,
        this.status,
        this.makerId,
        this.checkerId,
        this.hasPhoto,
        this.latestMakerAnswer,
        this.latestMakerRoundNo,
        this.latestMakerName,
        this.isRejectedForMaker,
        this.hasCheckerObjection,
        this.isPendingChecker,
        this.isResubmittedAfterRejection,
        this.photoUrl,
        this.makerRemarks,
        this.checkerRemarks,
        this.supervisorRemarks,
        this.latestMakerRemarks,
        this.latestCheckerRemarks,
        this.latestCheckerRejectRemarks,
        this.latestMakerPhotoUrl,
        this.latestCheckerPhotoUrl,
        this.latestCheckerRejectPhotoUrl});

  Submissions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rowIndex = json['row_index'] ?? json['row_no'] ?? json['row'] ?? json['item_no'] ?? json['index'];
    status = json['status'];
    makerId = json['maker_id'];
    checkerId = json['checker_id'];
    hasPhoto = json['has_photo'];
    latestMakerAnswer = json['latest_maker_answer'] ?? json['answer'] ?? json['maker_answer'] ?? json['value'];
    latestMakerRoundNo = json['latest_maker_round_no'];
    latestMakerName = json['latest_maker_name'];
    isRejectedForMaker = json['is_rejected_for_maker'];
    hasCheckerObjection = json['has_checker_objection'];
    isPendingChecker = json['is_pending_checker'];
    isResubmittedAfterRejection = json['is_resubmitted_after_rejection'];
    photoUrl = json['photo_url'];
    makerRemarks = json['maker_remarks'];
    checkerRemarks = json['checker_remarks'];
    supervisorRemarks = json['supervisor_remarks'];
    latestMakerRemarks = json['latest_maker_remarks'] ?? json['maker_remarks'];
    latestCheckerRemarks = json['latest_checker_remarks'] ?? json['checker_remarks'];
    latestCheckerRejectRemarks = json['latest_checker_reject_remarks'];
    latestMakerPhotoUrl = json['latest_maker_photo_url'] ?? json['maker_photo_url'] ?? json['photo_url'];
    latestCheckerPhotoUrl = json['latest_checker_photo_url'] ?? json['checker_photo_url'];
    latestCheckerRejectPhotoUrl = json['latest_checker_reject_photo_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['row_index'] = rowIndex;
    data['status'] = status;
    data['maker_id'] = makerId;
    data['checker_id'] = checkerId;
    data['has_photo'] = hasPhoto;
    data['latest_maker_answer'] = latestMakerAnswer;
    data['latest_maker_round_no'] = latestMakerRoundNo;
    data['latest_maker_name'] = latestMakerName;
    data['is_rejected_for_maker'] = isRejectedForMaker;
    data['has_checker_objection'] = hasCheckerObjection;
    data['is_pending_checker'] = isPendingChecker;
    data['is_resubmitted_after_rejection'] = isResubmittedAfterRejection;
    data['photo_url'] = photoUrl;
    data['maker_remarks'] = makerRemarks;
    data['checker_remarks'] = checkerRemarks;
    data['supervisor_remarks'] = supervisorRemarks;
    data['latest_maker_remarks'] = latestMakerRemarks;
    data['latest_checker_remarks'] = latestCheckerRemarks;
    data['latest_checker_reject_remarks'] = latestCheckerRejectRemarks;
    data['latest_maker_photo_url'] = latestMakerPhotoUrl;
    data['latest_checker_photo_url'] = latestCheckerPhotoUrl;
    data['latest_checker_reject_photo_url'] = latestCheckerRejectPhotoUrl;
    return data;
  }
}

class Signoff {
  String? scope;
  int? actorId;
  String? actorName;
  String? action;
  String? signature;
  String? signedAt;

  Signoff({
    this.scope,
    this.actorId,
    this.actorName,
    this.action,
    this.signature,
    this.signedAt,
  });

  Signoff.fromJson(Map<String, dynamic> json) {
    scope = json['scope'];
    actorId = json['actor_id'];
    actorName = json['actor_name'];
    action = json['action'];
    signature = json['signature'];
    signedAt = json['signed_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['scope'] = scope;
    data['actor_id'] = actorId;
    data['actor_name'] = actorName;
    data['action'] = action;
    data['signature'] = signature;
    data['signed_at'] = signedAt;
    return data;
  }
}

