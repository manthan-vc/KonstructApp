class SafetyQuestionModel {
  int? id;
  int? orgId;
  int? projectId;
  int? category;
  String? categoryName;
  String? title;
  String? description;
  String? templateCode;
  String? horizontalFormat;
  List<HeaderFields>? headerFields;
  List<TemplateSection>? sections;
  int? version;
  bool? isLatest;
  String? status;
  String? sourceExcelKey;
  String? reportTemplateKey;
  String? reportTemplateType;
  String? templateEngine;
  String? reportLogo;
  String? reportLogoRight;
  ReportHeaderMeta? reportHeaderMeta;
  ReportNumberConfig? reportNumberConfig;
  ReportLayout? reportLayout;
  List<WorkflowConfig>? workflowConfig;
  int? createdById;
  String? publishedAt;
  String? createdAt;
  String? updatedAt;
  List<Questions>? questions;
  List<SpecialSection>? specialSections;
  Map<String, dynamic>? rawJson;

  SafetyQuestionModel(
      {this.id,
      this.orgId,
      this.projectId,
      this.category,
      this.categoryName,
      this.title,
      this.description,
      this.templateCode,
      this.horizontalFormat,
      this.headerFields,
      this.sections,
      this.version,
      this.isLatest,
      this.status,
      this.sourceExcelKey,
      this.reportTemplateKey,
      this.reportTemplateType,
      this.templateEngine,
      this.reportLogo,
      this.reportLogoRight,
      this.reportHeaderMeta,
      this.reportNumberConfig,
      this.reportLayout,
      this.workflowConfig,
      this.createdById,
      this.publishedAt,
      this.createdAt,
      this.updatedAt,
      this.questions,
      this.specialSections,
      this.rawJson});

  SafetyQuestionModel.fromJson(Map<String, dynamic> json) {
    rawJson = json;

    Map<String, dynamic>? templateMap;
    if (json['checklist_template'] is Map) {
      templateMap = Map<String, dynamic>.from(json['checklist_template']);
    } else if (json['template'] is Map) {
      templateMap = Map<String, dynamic>.from(json['template']);
    }

    id = json['id'] is int
        ? json['id']
        : int.tryParse(json['id']?.toString() ?? '') ??
            (templateMap != null ? _parseInt(templateMap['id']) : null);
    orgId = json['org_id'] ?? templateMap?['org_id'];
    projectId = json['project_id'] ?? templateMap?['project_id'];
    category = json['category'] ?? templateMap?['category'];
    categoryName = json['category_name'] ?? templateMap?['category_name'];
    title = (json['title'] ??
            json['name'] ??
            json['template_name'] ??
            templateMap?['title'] ??
            templateMap?['name'] ??
            templateMap?['template_name'])
        ?.toString();
    description = (json['description'] ??
            json['permit_description'] ??
            json['definition'] ??
            json['instruction_text'] ??
            json['help_text'] ??
            json['sop_description'] ??
            json['summary'] ??
            templateMap?['description'] ??
            templateMap?['permit_description'] ??
            templateMap?['definition'] ??
            templateMap?['instruction_text'] ??
            templateMap?['help_text'] ??
            templateMap?['sop_description'] ??
            templateMap?['summary'])
        ?.toString();
    templateCode = json['template_code'] ?? templateMap?['template_code'];
    horizontalFormat = json['horizontal_format'] ??
        json['report_layout']?['horizontal_format'] ??
        templateMap?['horizontal_format'] ??
        templateMap?['report_layout']?['horizontal_format'];

    final headerFieldsRaw =
        json['header_fields'] ?? templateMap?['header_fields'];
    if (headerFieldsRaw != null && headerFieldsRaw is List) {
      headerFields = <HeaderFields>[];
      for (final v in headerFieldsRaw) {
        if (v is Map<String, dynamic>) {
          headerFields!.add(HeaderFields.fromJson(v));
        } else if (v is Map) {
          headerFields!
              .add(HeaderFields.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }

    final sectionsRaw = json['sections'] ?? templateMap?['sections'];
    if (sectionsRaw != null && sectionsRaw is List) {
      sections = <TemplateSection>[];
      for (final v in sectionsRaw) {
        if (v is Map<String, dynamic>) {
          sections!.add(TemplateSection.fromJson(v));
        } else if (v is Map) {
          sections!.add(TemplateSection.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }

    version = json['version'] ?? templateMap?['version'];
    isLatest = json['is_latest'] ?? templateMap?['is_latest'];
    status = json['status'] ?? templateMap?['status'];
    sourceExcelKey =
        json['source_excel_key'] ?? templateMap?['source_excel_key'];
    reportTemplateKey =
        json['report_template_key'] ?? templateMap?['report_template_key'];
    reportTemplateType =
        json['report_template_type'] ?? templateMap?['report_template_type'];
    templateEngine = json['template_engine'] ?? templateMap?['template_engine'];
    reportLogo = json['report_logo'] ??
        json['right_logo_url'] ??
        json['right_logo'] ??
        templateMap?['report_logo'];
    reportLogoRight = json['report_logo_right'] ??
        json['left_logo_url'] ??
        json['left_logo'] ??
        templateMap?['report_logo_right'];

    final headerMetaRaw = json['report_header_meta'] ??
        json['header_config'] ??
        templateMap?['report_header_meta'] ??
        templateMap?['header_config'];
    reportHeaderMeta = headerMetaRaw != null && headerMetaRaw is Map
        ? ReportHeaderMeta.fromJson(Map<String, dynamic>.from(headerMetaRaw))
        : null;

    final numberConfigRaw =
        json['report_number_config'] ?? templateMap?['report_number_config'];
    reportNumberConfig = numberConfigRaw != null && numberConfigRaw is Map
        ? ReportNumberConfig.fromJson(
            Map<String, dynamic>.from(numberConfigRaw))
        : null;

    final layoutRaw = json['report_layout'] ??
        json['layout_config'] ??
        templateMap?['report_layout'] ??
        templateMap?['layout_config'];
    reportLayout = layoutRaw != null && layoutRaw is Map
        ? ReportLayout.fromJson(Map<String, dynamic>.from(layoutRaw))
        : null;

    final workflowRaw =
        json['workflow_config'] ?? templateMap?['workflow_config'];
    if (workflowRaw != null && workflowRaw is List) {
      workflowConfig = <WorkflowConfig>[];
      for (final v in workflowRaw) {
        if (v is Map) {
          workflowConfig!
              .add(WorkflowConfig.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
    createdById = json['created_by_id'] ?? templateMap?['created_by_id'];
    publishedAt = json['published_at'] ?? templateMap?['published_at'];
    createdAt = json['created_at'] ?? templateMap?['created_at'];
    updatedAt = json['updated_at'] ?? templateMap?['updated_at'];

    // Check questions in questions or checklist_items or data.questions or templateMap.questions
    dynamic rawQuestions = json['questions'] ?? json['checklist_items'];
    if (rawQuestions == null && json['data'] is Map) {
      rawQuestions = (json['data'] as Map)['questions'];
    }
    if (rawQuestions == null && templateMap != null) {
      rawQuestions = templateMap['questions'] ?? templateMap['checklist_items'];
      if (rawQuestions == null && templateMap['data'] is Map) {
        rawQuestions = (templateMap['data'] as Map)['questions'];
      }
    }

    if (rawQuestions != null && rawQuestions is List) {
      questions = <Questions>[];
      for (final v in rawQuestions) {
        if (v is Map<String, dynamic>) {
          questions!.add(Questions.fromJson(v));
        } else if (v is Map) {
          questions!.add(Questions.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }

    // Parse special_sections from root or templateMap or data
    dynamic rawSpecialSections = json['special_sections'] ??
        json['specialSections'] ??
        templateMap?['special_sections'] ??
        templateMap?['specialSections'];
    if (rawSpecialSections == null && json['data'] is Map) {
      rawSpecialSections = (json['data'] as Map)['special_sections'] ??
          (json['data'] as Map)['specialSections'];
    }

    if (rawSpecialSections != null && rawSpecialSections is List) {
      specialSections = <SpecialSection>[];
      for (final v in rawSpecialSections) {
        if (v is Map<String, dynamic>) {
          specialSections!.add(SpecialSection.fromJson(v));
        } else if (v is Map) {
          specialSections!
              .add(SpecialSection.fromJson(Map<String, dynamic>.from(v)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['org_id'] = orgId;
    data['project_id'] = projectId;
    data['category'] = category;
    data['category_name'] = categoryName;
    data['title'] = title;
    data['template_code'] = templateCode;
    data['horizontal_format'] = horizontalFormat;
    if (headerFields != null) {
      data['header_fields'] = headerFields!.map((v) => v.toJson()).toList();
    }
    data['version'] = version;
    data['is_latest'] = isLatest;
    data['status'] = status;
    data['source_excel_key'] = sourceExcelKey;
    data['report_template_key'] = reportTemplateKey;
    data['report_template_type'] = reportTemplateType;
    data['template_engine'] = templateEngine;
    data['report_logo'] = reportLogo;
    data['report_logo_right'] = reportLogoRight;
    if (reportHeaderMeta != null) {
      data['report_header_meta'] = reportHeaderMeta!.toJson();
    }
    if (reportNumberConfig != null) {
      data['report_number_config'] = reportNumberConfig!.toJson();
    }
    if (reportLayout != null) {
      data['report_layout'] = reportLayout!.toJson();
    }
    if (workflowConfig != null) {
      data['workflow_config'] = workflowConfig!.map((v) => v.toJson()).toList();
    }
    data['created_by_id'] = createdById;
    data['published_at'] = publishedAt;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (questions != null) {
      data['questions'] = questions!.map((v) => v.toJson()).toList();
    }
    if (specialSections != null) {
      data['special_sections'] =
          specialSections!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class HeaderFields {
  int? id;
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

  HeaderFields(
      {this.id,
      this.key,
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
      this.validationConfig});

  HeaderFields.fromJson(Map<String, dynamic> json) {
    id = json['id'];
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
        ? new ValidationConfig.fromJson(json['validation_config'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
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
    return data;
  }
}

class ValidationConfig {
  int? id;
  String? key;
  String? label;

  ValidationConfig({this.id, this.key, this.label});

  ValidationConfig.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    key = json['key'];
    label = json['label'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['key'] = key;
    data['label'] = label;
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
  String? customField13;
  String? customField14;
  String? customField15;
  String? inspectionReportPrefix;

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
      this.customField13,
      this.customField14,
      this.customField15,
      this.inspectionReportPrefix});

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
    customField13 = json['custom_field_13'];
    customField14 = json['custom_field_14'];
    customField15 = json['custom_field_15'];
    inspectionReportPrefix = json['inspection_report_prefix'];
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
    data['custom_field_13'] = customField13;
    data['custom_field_14'] = customField14;
    data['custom_field_15'] = customField15;
    data['inspection_report_prefix'] = inspectionReportPrefix;
    return data;
  }
}

class ReportNumberConfig {
  String? prefix;
  int? padding;

  ReportNumberConfig({this.prefix, this.padding});

  ReportNumberConfig.fromJson(Map<String, dynamic> json) {
    prefix = json['prefix'];
    padding = json['padding'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['prefix'] = prefix;
    data['padding'] = padding;
    return data;
  }
}

class ReportLayout {
  bool? showRemark;
  String? horizontalFormat;
  RepeatConfig? repeatConfig;

  ReportLayout({this.showRemark, this.horizontalFormat, this.repeatConfig});

  ReportLayout.fromJson(Map<String, dynamic> json) {
    showRemark = json['show_remark'];
    horizontalFormat = json['horizontal_format'];
    repeatConfig = json['repeat_config'] != null
        ? new RepeatConfig.fromJson(json['repeat_config'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['show_remark'] = showRemark;
    data['horizontal_format'] = horizontalFormat;
    if (repeatConfig != null) {
      data['repeat_config'] = repeatConfig!.toJson();
    }
    return data;
  }
}

class RepeatConfig {
  String? mode;
  int? count;

  RepeatConfig({this.mode, this.count});

  RepeatConfig.fromJson(Map<String, dynamic> json) {
    mode = json['mode'];
    count = json['count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mode'] = mode;
    data['count'] = count;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_index'] = orderIndex;
    data['role'] = role;
    return data;
  }
}

bool _parseBool(dynamic value, {bool defaultValue = false}) {
  if (value == null) return defaultValue;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final s = value.toString().trim().toLowerCase();
  if (s == 'true' || s == '1' || s == 'yes') return true;
  if (s == 'false' || s == '0' || s == 'no') return false;
  return defaultValue;
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

class TemplateSection {
  int? id;
  String? title;
  String? name;
  String? description;
  int? sortOrder;
  int? orderIndex;

  TemplateSection({
    this.id,
    this.title,
    this.name,
    this.description,
    this.sortOrder,
    this.orderIndex,
  });

  TemplateSection.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    title =
        (json['title'] ?? json['name'] ?? json['section_name'] ?? json['label'])
            ?.toString();
    name = title;
    description = json['description']?.toString();
    sortOrder =
        _parseInt(json['sort_order'] ?? json['order_index'] ?? json['order']);
    orderIndex = sortOrder;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['name'] = name;
    data['description'] = description;
    data['sort_order'] = sortOrder;
    data['order_index'] = orderIndex;
    return data;
  }
}

class Questions {
  int? id;
  String? key;
  int? orderIndex;
  int? sortOrder;
  String? text;
  String? question;
  String? description;
  String? helpText;
  String? quantityValue;
  String? type;
  String? inputType;
  String? referenceImage;
  List<String>? options;
  bool? required;
  bool? isRequired;
  bool? photoRequired;
  bool? requiresAttachment;
  bool? requiresRemark;
  dynamic section;
  int? sectionId;
  String? sectionName;
  bool? isActive;
  Map<String, dynamic>? rawJson;
  List<dynamic>? discussions;
  String? makerComment;
  String? checkerComment;

  Questions({
    this.id,
    this.key,
    this.orderIndex,
    this.sortOrder,
    this.text,
    this.question,
    this.description,
    this.helpText,
    this.quantityValue,
    this.type,
    this.inputType,
    this.referenceImage,
    this.options,
    this.required,
    this.isRequired,
    this.photoRequired,
    this.requiresAttachment,
    this.requiresRemark,
    this.section,
    this.sectionId,
    this.sectionName,
    this.isActive,
    this.rawJson,
    this.discussions,
    this.makerComment,
    this.checkerComment,
  });

  Questions.fromJson(Map<String, dynamic> json) {
    rawJson = json;
    id = _parseInt(json['id']);
    key = json['key']?.toString();
    orderIndex =
        _parseInt(json['order_index'] ?? json['sort_order'] ?? json['order']);
    sortOrder =
        _parseInt(json['sort_order'] ?? json['order_index'] ?? json['order']);

    text = (json['question'] ?? json['text'] ?? json['title'] ?? json['name'])
        ?.toString();
    question = text;

    description = (json['description'] ?? json['help_text'])?.toString();
    helpText = description;
    quantityValue =
        json['quantity_value']?.toString() ?? json['quantity']?.toString();
    type = (json['type'] ?? json['input_type'])?.toString();
    inputType = type;
    referenceImage = json['reference_image']?.toString();

    // Safely parse options array from [{"value": "YES"}, ...] or ["YES", "NO"]
    if (json['options'] != null && json['options'] is List) {
      options = (json['options'] as List)
          .map<String>((e) {
            if (e is Map) {
              return (e['value'] ??
                      e['name'] ??
                      e['label'] ??
                      e['title'] ??
                      e['text'] ??
                      '')
                  .toString()
                  .trim();
            }
            return e.toString().trim();
          })
          .where((element) => element.isNotEmpty)
          .toList();
    }
    if (options == null || options!.isEmpty) {
      options = ['YES', 'NO', 'N/A'];
    }

    required = _parseBool(json['required'] ?? json['is_required']);
    isRequired = required;
    photoRequired = _parseBool(json['photo_required']);
    requiresAttachment = _parseBool(json['requires_attachment']);
    requiresRemark = _parseBool(json['requires_remark']);

    section = json['section'];
    if (section is int) {
      sectionId = section as int;
    } else if (section is String) {
      sectionId = int.tryParse(section as String);
      sectionName = section as String;
    } else if (section is Map) {
      sectionId = _parseInt(section['id']);
      sectionName =
          (section['title'] ?? section['name'] ?? section['section_name'])
              ?.toString();
    }

    isActive = _parseBool(json['is_active'], defaultValue: true);
    makerComment = (json['maker_comment'] ??
            json['maker_remarks'] ??
            json['comment'] ??
            json['remark'])
        ?.toString();
    checkerComment =
        (json['checker_comment'] ?? json['checker_remarks'])?.toString();

    if (json['discussions'] != null && json['discussions'] is List) {
      discussions = json['discussions'];
    } else if (json['logs'] != null && json['logs'] is List) {
      discussions = json['logs'];
    } else if (json['discussion_logs'] != null &&
        json['discussion_logs'] is List) {
      discussions = json['discussion_logs'];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['key'] = key;
    data['order_index'] = orderIndex;
    data['sort_order'] = sortOrder;
    data['text'] = text;
    data['question'] = question;
    data['description'] = description;
    data['help_text'] = helpText;
    data['quantity_value'] = quantityValue;
    data['type'] = type;
    data['input_type'] = inputType;
    data['reference_image'] = referenceImage;
    data['options'] = options;
    data['required'] = required;
    data['is_required'] = isRequired;
    data['photo_required'] = photoRequired;
    data['requires_attachment'] = requiresAttachment;
    data['requires_remark'] = requiresRemark;
    data['section'] = section;
    data['is_active'] = isActive;
    return data;
  }
}

class SpecialSection {
  int? id;
  String? key;
  String? title;
  String? name;
  String? sectionType;
  String? description;
  String? instruction;
  List<SpecialSectionField>? fields;
  List<dynamic>? columns;
  List<dynamic>? headers;
  List<Map<String, dynamic>>? rows;
  List<dynamic>? items;
  List<Questions>? questions;
  Map<String, dynamic>? rawJson;

  SpecialSection({
    this.id,
    this.key,
    this.title,
    this.name,
    this.sectionType,
    this.description,
    this.instruction,
    this.fields,
    this.columns,
    this.headers,
    this.rows,
    this.items,
    this.questions,
    this.rawJson,
  });

  SpecialSection.fromJson(Map<String, dynamic> json) {
    rawJson = json;
    id = _parseInt(json['id']);
    key = json['key']?.toString();
    title = (json['title'] ??
            json['name'] ??
            json['section_name'] ??
            json['label'] ??
            json['header'])
        ?.toString();
    name = title;
    sectionType =
        (json['section_type'] ?? json['type'] ?? json['category'])?.toString();
    description = (json['description'] ??
            json['instruction'] ??
            json['help_text'] ??
            json['notes'] ??
            json['subtitle'])
        ?.toString();
    instruction = description;

    final rawFields = json['fields'] ?? json['parameters'] ?? json['inputs'];
    if (rawFields != null && rawFields is List) {
      fields = <SpecialSectionField>[];
      for (final f in rawFields) {
        if (f is Map<String, dynamic>) {
          fields!.add(SpecialSectionField.fromJson(f));
        } else if (f is Map) {
          fields!
              .add(SpecialSectionField.fromJson(Map<String, dynamic>.from(f)));
        }
      }
    }

    if (json['columns'] != null && json['columns'] is List) {
      columns = json['columns'];
    } else if (json['headers'] != null && json['headers'] is List) {
      columns = json['headers'];
    }

    final rawRows = json['rows'] ?? json['data'] ?? json['records'];
    if (rawRows != null && rawRows is List) {
      rows = [];
      for (final r in rawRows) {
        if (r is Map) {
          rows!.add(Map<String, dynamic>.from(r));
        }
      }
    }

    if (json['items'] != null && json['items'] is List) {
      items = json['items'];
    }

    final rawQuestions = json['questions'] ?? json['checklist_items'];
    if (rawQuestions != null && rawQuestions is List) {
      questions = <Questions>[];
      for (final q in rawQuestions) {
        if (q is Map<String, dynamic>) {
          questions!.add(Questions.fromJson(q));
        } else if (q is Map) {
          questions!.add(Questions.fromJson(Map<String, dynamic>.from(q)));
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['key'] = key;
    data['title'] = title;
    data['name'] = name;
    data['section_type'] = sectionType;
    data['description'] = description;
    if (fields != null) {
      data['fields'] = fields!.map((v) => v.toJson()).toList();
    }
    data['columns'] = columns;
    data['rows'] = rows;
    data['items'] = items;
    return data;
  }
}

class SpecialSectionField {
  int? id;
  String? key;
  String? label;
  String? title;
  String? type;
  String? inputType;
  String? unit;
  String? acceptableRange;
  String? standardValue;
  String? defaultValue;
  String? placeholder;
  bool? required;
  List<String>? options;
  Map<String, dynamic>? rawJson;

  SpecialSectionField({
    this.id,
    this.key,
    this.label,
    this.title,
    this.type,
    this.inputType,
    this.unit,
    this.acceptableRange,
    this.standardValue,
    this.defaultValue,
    this.placeholder,
    this.required,
    this.options,
    this.rawJson,
  });

  SpecialSectionField.fromJson(Map<String, dynamic> json) {
    rawJson = json;
    id = _parseInt(json['id']);
    key = (json['key'] ?? json['code'] ?? json['name'] ?? json['field_key'])
        ?.toString();
    label = (json['label'] ??
            json['gas_test_result'] ??
            json['Gas Test Result'] ??
            json['gas_name'] ??
            json['Gas Name'] ??
            json['test_name'] ??
            json['parameter_name'] ??
            json['title'] ??
            json['name'] ??
            json['parameter'] ??
            json['header'])
        ?.toString();
    title = label;
    type = (json['type'] ?? json['input_type'] ?? 'text')?.toString();
    inputType = type;
    unit = (json['unit'] ?? json['uom'] ?? json['unit_of_measure'])?.toString();
    acceptableRange = (json['acceptable_range'] ??
            json['permissible_limit_without_ba'] ??
            json['Permissible Limit (Without BA)'] ??
            json['permissible_limit'] ??
            json['Permissible Limit'] ??
            json['standard_value'] ??
            json['limit'] ??
            json['standard'])
        ?.toString();
    standardValue = acceptableRange;
    defaultValue =
        (json['default_value'] ?? json['value'] ?? json['initial_value'])
            ?.toString();
    placeholder = (json['placeholder'] ?? json['hint'])?.toString();
    required = _parseBool(json['required'] ?? json['is_required']);

    if (json['options'] != null && json['options'] is List) {
      options = (json['options'] as List)
          .map<String>((e) {
            if (e is Map) {
              return (e['value'] ?? e['name'] ?? e['label'] ?? e['title'] ?? '')
                  .toString()
                  .trim();
            }
            return e.toString().trim();
          })
          .where((element) => element.isNotEmpty)
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['key'] = key;
    data['label'] = label;
    data['type'] = type;
    data['unit'] = unit;
    data['acceptable_range'] = acceptableRange;
    data['default_value'] = defaultValue;
    data['required'] = required;
    data['options'] = options;
    return data;
  }
}
