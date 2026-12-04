class SafetyQuestionHistoryModel {
  Checklist? checklist;
  Summary? summary;
  List<Attempts>? attempts;

  SafetyQuestionHistoryModel({this.checklist, this.summary, this.attempts});

  SafetyQuestionHistoryModel.fromJson(Map<String, dynamic> json) {
    checklist = json['checklist'] != null
        ? Checklist.fromJson(json['checklist'])
        : null;
    summary =
    json['summary'] != null ? Summary.fromJson(json['summary']) : null;
    if (json['attempts'] != null) {
      attempts = <Attempts>[];
      json['attempts'].forEach((v) {
        attempts!.add(Attempts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (checklist != null) {
      data['checklist'] = checklist!.toJson();
    }
    if (summary != null) {
      data['summary'] = summary!.toJson();
    }
    if (attempts != null) {
      data['attempts'] = attempts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Checklist {
  int? id;
  String? name;
  String? status;
  int? projectId;
  String? templateInstructionImage;
  String? createdAt;
  String? submittedAt;
  String? reviewedAt;
  String? makerCreatedAt;
  String? checkerCreatedAt;
  String? makerSignedAt;
  String? checkerSignedAt;
  ReportHeaderMeta? reportHeaderMeta;
  List<ReportHeaderFields>? reportHeaderFields;
  String? makerName;
  String? checkerName;
  String? makerSignature;
  String? checkerSignature;
  Signoff? contractorCheckerSignoff;
  Signoff? internalCheckerSignoff;

  Checklist(
      {this.id,
        this.name,
        this.status,
        this.projectId,
        this.createdAt,
        this.templateInstructionImage,
        this.submittedAt,
        this.reviewedAt,
        this.makerCreatedAt,
        this.checkerCreatedAt,
        this.makerSignedAt,
        this.checkerSignedAt,
        this.reportHeaderMeta,
        this.reportHeaderFields,
        this.makerName,
        this.checkerName,
        this.makerSignature,
        this.checkerSignature,
        this.contractorCheckerSignoff,
        this.internalCheckerSignoff});

  Checklist.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    status = json['status'];
    projectId = json['project_id'];
    templateInstructionImage = json['template_instruction_image'];
    createdAt = json['created_at'];
    submittedAt = json['submitted_at'];
    reviewedAt = json['reviewed_at'];
    makerCreatedAt = json['maker_created_at'];
    checkerCreatedAt = json['checker_created_at'];
    makerSignedAt = json['maker_signed_at'];
    checkerSignedAt = json['checker_signed_at'];
    reportHeaderMeta = json['report_header_meta'] != null
        ? ReportHeaderMeta.fromJson(json['report_header_meta'])
        : null;
    if (json['report_header_fields'] != null) {
      reportHeaderFields = <ReportHeaderFields>[];
      json['report_header_fields'].forEach((v) {
        reportHeaderFields!.add(ReportHeaderFields.fromJson(v));
      });
    }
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
    data['status'] = status;
    data['project_id'] = projectId;
    data['template_instruction_image'] = templateInstructionImage;
    data['created_at'] = createdAt;
    data['submitted_at'] = submittedAt;
    data['reviewed_at'] = reviewedAt;
    data['maker_created_at'] = makerCreatedAt;
    data['checker_created_at'] = checkerCreatedAt;
    data['maker_signed_at'] = makerSignedAt;
    data['checker_signed_at'] = checkerSignedAt;
    if (reportHeaderMeta != null) {
      data['report_header_meta'] = reportHeaderMeta!.toJson();
    }
    if (reportHeaderFields != null) {
      data['report_header_fields'] =
          reportHeaderFields!.map((v) => v.toJson()).toList();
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
  String? identificationNo;
  String? location;
  String? nameOfOperator;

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
        this.identificationNo,
        this.location,
        this.nameOfOperator});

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
    identificationNo = json['identification_no'];
    location = json['location'];
    nameOfOperator = json['name_of_operator'];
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
    data['identification_no'] = identificationNo;
    data['location'] = location;
    data['name_of_operator'] = nameOfOperator;
    return data;
  }
}

class ReportHeaderFields {
  String? key;
  String? label;
  String? source;
  String? inputType;
  String? systemKey;
  bool? required;
  bool? editableByMaker;
  int? rowIndex;
  int? columnIndex;
  int? orderIndex;
  bool? visibleInReport;
  bool? visibleInPreview;
  ValidationConfig? validationConfig;
  String? defaultValue;
  String? value;

  ReportHeaderFields(
      {this.key,
        this.label,
        this.source,
        this.inputType,
        this.systemKey,
        this.required,
        this.editableByMaker,
        this.rowIndex,
        this.columnIndex,
        this.orderIndex,
        this.visibleInReport,
        this.visibleInPreview,
        this.validationConfig,
        this.defaultValue,
        this.value});

  ReportHeaderFields.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    label = json['label'];
    source = json['source'];
    inputType = json['input_type'];
    systemKey = json['system_key'];
    required = json['required'];
    editableByMaker = json['editable_by_maker'];
    rowIndex = json['row_index'];
    columnIndex = json['column_index'];
    orderIndex = json['order_index'];
    visibleInReport = json['visible_in_report'];
    visibleInPreview = json['visible_in_preview'];
    validationConfig = json['validation_config'] != null
        ? ValidationConfig.fromJson(json['validation_config'])
        : null;
    defaultValue = json['default_value'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['label'] = label;
    data['source'] = source;
    data['input_type'] = inputType;
    data['system_key'] = systemKey;
    data['required'] = required;
    data['editable_by_maker'] = editableByMaker;
    data['row_index'] = rowIndex;
    data['column_index'] = columnIndex;
    data['order_index'] = orderIndex;
    data['visible_in_report'] = visibleInReport;
    data['visible_in_preview'] = visibleInPreview;
    if (validationConfig != null) {
      data['validation_config'] = validationConfig!.toJson();
    }
    data['default_value'] = defaultValue;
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

class Summary {
  int? attemptCount;
  bool? historyAvailable;

  Summary({this.attemptCount, this.historyAvailable});

  Summary.fromJson(Map<String, dynamic> json) {
    attemptCount = json['attempt_count'];
    historyAvailable = json['history_available'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['attempt_count'] = attemptCount;
    data['history_available'] = historyAvailable;
    return data;
  }
}

class Attempts {
  int? attemptNo;
  int? makerRoundNo;
  String? status;
  String? submittedAt;
  String? reviewedAt;
  List<Questions>? questions;

  Attempts(
      {this.attemptNo,
        this.makerRoundNo,
        this.status,
        this.submittedAt,
        this.reviewedAt,
        this.questions});

  Attempts.fromJson(Map<String, dynamic> json) {
    attemptNo = json['attempt_no'];
    makerRoundNo = json['maker_round_no'];
    status = json['status'];
    submittedAt = json['submitted_at'];
    reviewedAt = json['reviewed_at'];
    if (json['questions'] != null) {
      questions = <Questions>[];
      json['questions'].forEach((v) {
        questions!.add(Questions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['attempt_no'] = attemptNo;
    data['maker_round_no'] = makerRoundNo;
    data['status'] = status;
    data['submitted_at'] = submittedAt;
    data['reviewed_at'] = reviewedAt;
    if (questions != null) {
      data['questions'] = questions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Questions {
  int? itemId;
  int? submissionId;
  int? rowIndex;
  String? question;
  bool? photoRequired;
  String? status;
  bool? carriedForward;
  Maker? maker;
  Checker? checker;

  Questions(
      {this.itemId,
        this.submissionId,
        this.rowIndex,
        this.question,
        this.photoRequired,
        this.status,
        this.carriedForward,
        this.maker,
        this.checker});

  Questions.fromJson(Map<String, dynamic> json) {
    itemId = json['item_id'];
    submissionId = json['submission_id'];
    rowIndex = json['row_index'] ?? json['row_no'] ?? json['row'] ?? json['item_no'] ?? json['index'];
    question = json['question'];
    photoRequired = json['photo_required'];
    status = json['status'];
    carriedForward = json['carried_forward'];
    maker = json['maker'] != null ? Maker.fromJson(json['maker']) : null;
    checker =
    json['checker'] != null ? Checker.fromJson(json['checker']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['item_id'] = itemId;
    data['submission_id'] = submissionId;
    data['row_index'] = rowIndex;
    data['question'] = question;
    data['photo_required'] = photoRequired;
    data['status'] = status;
    data['carried_forward'] = carriedForward;
    if (maker != null) {
      data['maker'] = maker!.toJson();
    }
    if (checker != null) {
      data['checker'] = checker!.toJson();
    }
    return data;
  }
}

class Maker {
  int? id;
  int? roundNo;
  String? actorRole;
  int? actorId;
  String? actorName;
  String? action;
  String? answer;
  String? remarks;
  String? photoUrl;
  String? signatureUrl;
  String? createdAt;

  Maker(
      {this.id,
        this.roundNo,
        this.actorRole,
        this.actorId,
        this.actorName,
        this.action,
        this.answer,
        this.remarks,
        this.photoUrl,
        this.signatureUrl,
        this.createdAt});

  Maker.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roundNo = json['round_no'];
    actorRole = json['actor_role'];
    actorId = json['actor_id'];
    actorName = json['actor_name'];
    action = json['action'];
    answer = json['answer'];
    remarks = json['remarks'];
    photoUrl = json['photo_url'];
    signatureUrl = json['signature_url'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['round_no'] = roundNo;
    data['actor_role'] = actorRole;
    data['actor_id'] = actorId;
    data['actor_name'] = actorName;
    data['action'] = action;
    data['answer'] = answer;
    data['remarks'] = remarks;
    data['photo_url'] = photoUrl;
    data['signature_url'] = signatureUrl;
    data['created_at'] = createdAt;
    return data;
  }
}

class Checker {
  int? id;
  int? roundNo;
  String? actorRole;
  int? actorId;
  String? actorName;
  String? action;
  String? answer;
  String? remarks;
  String? photoUrl;
  String? signatureUrl;
  String? createdAt;

  Checker(
      {this.id,
        this.roundNo,
        this.actorRole,
        this.actorId,
        this.actorName,
        this.action,
        this.answer,
        this.remarks,
        this.photoUrl,
        this.signatureUrl,
        this.createdAt});

  Checker.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roundNo = json['round_no'];
    actorRole = json['actor_role'];
    actorId = json['actor_id'];
    actorName = json['actor_name'];
    action = json['action'];
    answer = json['answer'];
    remarks = json['remarks'];
    photoUrl = json['photo_url'];
    signatureUrl = json['signature_url'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['round_no'] = roundNo;
    data['actor_role'] = actorRole;
    data['actor_id'] = actorId;
    data['actor_name'] = actorName;
    data['action'] = action;
    data['answer'] = answer;
    data['remarks'] = remarks;
    data['photo_url'] = photoUrl;
    data['signature_url'] = signatureUrl;
    data['created_at'] = createdAt;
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

