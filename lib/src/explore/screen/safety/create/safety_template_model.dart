class SafetyTemplateModel {
  int? id;
  int? orgId;
  int? projectId;
  String? name;
  String? title;
  String? description;
  String? templateCode;
  int? version;
  bool? isLatest;
  String? status;
  int? category;
  String? categoryName;
  ReportHeaderMeta? reportHeaderMeta;
  String? reportLogo;
  String? reportLogoRight;
  List<WorkflowConfig>? workflowConfig;
  Map<String, dynamic>? rawJson;

  SafetyTemplateModel(
      {this.id,
        this.orgId,
        this.projectId,
        this.name,
        this.title,
        this.description,
        this.templateCode,
        this.version,
        this.isLatest,
        this.status,
        this.category,
        this.categoryName,
        this.reportHeaderMeta,
        this.reportLogo,
        this.reportLogoRight,
        this.workflowConfig,
        this.rawJson});

  SafetyTemplateModel.fromJson(Map<String, dynamic> json) {
    rawJson = json;
    id = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '');
    orgId = json['org_id'];
    projectId = json['project_id'];
    name = (json['name'] ??
            json['template_name'] ??
            json['title'] ??
            json['category_name'] ??
            json['display_name'] ??
            json['work_type'])
        ?.toString();
    title = name;
    description = (json['description'] ??
            json['permit_description'] ??
            json['definition'] ??
            json['instruction_text'] ??
            json['help_text'] ??
            json['sop_description'] ??
            json['summary'])
        ?.toString();
    templateCode = (json['template_code'] ?? json['code'])?.toString();
    version = json['version'];
    isLatest = json['is_latest'];
    status = json['status']?.toString();
    category = json['category'];
    categoryName = (json['category_name'] ?? json['name'])?.toString();
    reportHeaderMeta = json['report_header_meta'] != null
        ? ReportHeaderMeta.fromJson(json['report_header_meta'])
        : null;
    reportLogo = json['report_logo'];
    reportLogoRight = json['report_logo_right'];
    if (json['workflow_config'] != null) {
      workflowConfig = <WorkflowConfig>[];
      json['workflow_config'].forEach((v) {
        workflowConfig!.add(WorkflowConfig.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['org_id'] = orgId;
    data['project_id'] = projectId;
    data['title'] = title;
    data['template_code'] = templateCode;
    data['version'] = version;
    data['is_latest'] = isLatest;
    data['status'] = status;
    data['category'] = category;
    data['category_name'] = categoryName;
    if (reportHeaderMeta != null) {
      data['report_header_meta'] = reportHeaderMeta!.toJson();
    }
    data['report_logo'] = reportLogo;
    data['report_logo_right'] = reportLogoRight;
    if (workflowConfig != null) {
      data['workflow_config'] =
          workflowConfig!.map((v) => v.toJson()).toList();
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
  String? inspectionReportPrefix;
  String? inspectionReportNo;
  String? dateOfInspection;
  String? nameOfContractor;
  String? makeModel;
  String? location;
  String? identificationNo;
  String? nameOfOperator;

  ReportHeaderMeta(
      {this.formatNo,
        this.revisionNo,
        this.issuedDate,
        this.revisionDate,
        this.project,
        this.inspectionReportPrefix,
        this.inspectionReportNo,
        this.dateOfInspection,
        this.nameOfContractor,
        this.makeModel,
        this.location,
        this.identificationNo,
        this.nameOfOperator});

  ReportHeaderMeta.fromJson(Map<String, dynamic> json) {
    formatNo = json['format_no'];
    revisionNo = json['revision_no'];
    issuedDate = json['issued_date'];
    revisionDate = json['revision_date'];
    project = json['project'];
    inspectionReportPrefix = json['inspection_report_prefix'];
    inspectionReportNo = json['inspection_report_no'];
    dateOfInspection = json['date_of_inspection'];
    nameOfContractor = json['name_of_contractor'];
    makeModel = json['make_model'];
    location = json['location'];
    identificationNo = json['identification_no'];
    nameOfOperator = json['name_of_operator'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['format_no'] = formatNo;
    data['revision_no'] = revisionNo;
    data['issued_date'] = issuedDate;
    data['revision_date'] = revisionDate;
    data['project'] = project;
    data['inspection_report_prefix'] = inspectionReportPrefix;
    data['inspection_report_no'] = inspectionReportNo;
    data['date_of_inspection'] = dateOfInspection;
    data['name_of_contractor'] = nameOfContractor;
    data['make_model'] = makeModel;
    data['location'] = location;
    data['identification_no'] = identificationNo;
    data['name_of_operator'] = nameOfOperator;
    return data;
  }
}

class WorkflowConfig {
  int? orderIndex;
  String? role;

  WorkflowConfig({this.orderIndex, this.role});

  WorkflowConfig.fromJson(Map<String, dynamic> json) {
    orderIndex = json['order_index'];
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['order_index'] = orderIndex;
    data['role'] = role;
    return data;
  }
}
