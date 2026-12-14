class ExcelMeta {
  int? minCol;
  int? maxCol;
  int? minRow;
  int? maxRow;
  double? totalWidthUnits;
  List<double>? colWidths;

  ExcelMeta({
    this.minCol,
    this.maxCol,
    this.minRow,
    this.maxRow,
    this.totalWidthUnits,
    this.colWidths,
  });

  ExcelMeta.fromJson(Map<String, dynamic> json) {
    minCol = json['min_col'];
    maxCol = json['max_col'];
    minRow = json['min_row'];
    maxRow = json['max_row'];
    totalWidthUnits = json['total_width_units']?.toDouble();
    if (json['col_widths'] != null) {
      colWidths = (json['col_widths'] as List)
          .map((v) => (v as num).toDouble())
          .toList();
    }
  }
}

class FormSchema {
  String? title;
  List<FormSection>? sections;
  ExcelMeta? excelMeta;

  FormSchema({this.title, this.sections, this.excelMeta});

  FormSchema.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    if (json['sections'] != null) {
      sections = <FormSection>[];
      json['sections'].forEach((v) {
        sections!.add(FormSection.fromJson(v));
      });
    }
    if (json['excel_meta'] != null &&
        json['excel_meta'] is Map<String, dynamic>) {
      excelMeta = ExcelMeta.fromJson(json['excel_meta']);
    }
  }
}

class FormSection {
  String? id;
  String? title;
  List<FormRow>? rows;

  FormSection({this.id, this.title, this.rows});

  FormSection.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    if (json['rows'] != null) {
      rows = <FormRow>[];
      json['rows'].forEach((v) {
        rows!.add(FormRow.fromJson(v));
      });
    }
  }
}

class FormRow {
  String? id;
  double? height;
  List<FormColumn>? columns;
  int? excelRow;

  FormRow({this.id, this.height, this.columns, this.excelRow});

  FormRow.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    height = json['height']?.toDouble();
    excelRow = json['excel_row'];
    if (json['columns'] != null) {
      columns = <FormColumn>[];
      json['columns'].forEach((v) {
        columns!.add(FormColumn.fromJson(v));
      });
    }
  }
}

class FormColumn {
  double? width;
  List<FormBlock>? blocks;
  MergeInfo? merge;
  int? excelRow;
  int? excelCol;

  FormColumn(
      {this.width, this.blocks, this.merge, this.excelRow, this.excelCol});

  FormColumn.fromJson(Map<String, dynamic> json) {
    try {
      width = json['width']?.toDouble();
      excelRow = json['excel_row'];
      excelCol = json['excel_col'];

      if (json['blocks'] != null && json['blocks'] is List) {
        blocks = <FormBlock>[];
        for (var blockJson in json['blocks']) {
          if (blockJson != null && blockJson is Map<String, dynamic>) {
            blocks!.add(FormBlock.fromJson(blockJson));
          }
        }
      }

      if (json['merge'] != null && json['merge'] is Map<String, dynamic>) {
        merge = MergeInfo.fromJson(json['merge']);
      }
    } catch (e) {
      print('Error parsing FormColumn: $e');
      rethrow;
    }
  }
}

class FormBlock {
  String? blockType;
  String? subtype;
  String? text;
  String? style;
  String? align;
  int? maxWidth;
  String? assetId;
  FormField? field;

  FormBlock({
    this.blockType,
    this.subtype,
    this.text,
    this.style,
    this.align,
    this.maxWidth,
    this.assetId,
    this.field,
  });

  FormBlock.fromJson(Map<String, dynamic> json) {
    try {
      blockType = json['block_type'];
      subtype = json['subtype'];
      text = json['text'];
      style = json['style'];
      align = json['align'];
      maxWidth = json['max_width'];
      assetId = json['asset_id'];

      if (json['field'] != null && json['field'] is Map<String, dynamic>) {
        field = FormField.fromJson(json['field']);
      }
    } catch (e) {
      print('Error parsing FormBlock: $e');
      rethrow;
    }
  }
}

class FormField {
  String? key;
  String? label;
  String? type;
  bool? required;
  FieldConfig? config;
  List<String>? options;

  FormField({
    this.key,
    this.label,
    this.type,
    this.required,
    this.config,
    this.options,
  });

  FormField.fromJson(Map<String, dynamic> json) {
    try {
      key = json['key'];
      label = json['label'];
      type = json['type'];
      required = json['required'];

      if (json['config'] != null && json['config'] is Map<String, dynamic>) {
        config = FieldConfig.fromJson(json['config']);
      }

      if (json['options'] != null && json['options'] is List) {
        options = List<String>.from(json['options']);
      }
    } catch (e) {
      print('Error parsing FormField: $e');
      rethrow;
    }
  }
}

class FieldConfig {
  bool? hideLabel;
  String? placeholder;
  int? maxLength;
  int? minLength;

  FieldConfig({
    this.hideLabel,
    this.placeholder,
    this.maxLength,
    this.minLength,
  });

  FieldConfig.fromJson(Map<String, dynamic> json) {
    hideLabel = json['hideLabel'];
    placeholder = json['placeholder'];
    maxLength = json['maxLength'];
    minLength = json['minLength'];
  }
}

class MergeInfo {
  bool? isMerged;
  bool? isTopLeft;
  int? rowSpan;
  int? colSpan;
  int? topRow;
  int? topCol;

  MergeInfo({
    this.isMerged,
    this.isTopLeft,
    this.rowSpan,
    this.colSpan,
    this.topRow,
    this.topCol,
  });

  MergeInfo.fromJson(Map<String, dynamic> json) {
    isMerged = json['is_merged'];
    isTopLeft = json['is_top_left'];
    rowSpan = json['row_span'];
    colSpan = json['col_span'];
    topRow = json['top_row'];
    topCol = json['top_col'];
  }
}

class FormResponse {
  int? id;
  int? templateVersion;
  TemplateVersionDetail? templateVersionDetail;
  int? sourcePack;
  dynamic clientId;
  int? projectId;
  String? usageType;
  List<dynamic>? visibleToRoles;
  bool? isRequired;
  bool? isActive;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  FormResponse({
    this.id,
    this.templateVersion,
    this.templateVersionDetail,
    this.sourcePack,
    this.clientId,
    this.projectId,
    this.usageType,
    this.visibleToRoles,
    this.isRequired,
    this.isActive,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  FormResponse.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      templateVersion = json['template_version'];
      sourcePack = json['source_pack'];
      clientId = json['client_id'];
      projectId = json['project_id'];
      usageType = json['usage_type'] ?? '';
      isRequired = json['is_required'];
      isActive = json['is_active'];
      status = json['status'];

      if (json['visible_to_roles'] != null) {
        visibleToRoles = json['visible_to_roles'] as List<dynamic>;
      }

      if (json['created_at'] != null) {
        createdAt = DateTime.tryParse(json['created_at']);
      }
      if (json['updated_at'] != null) {
        updatedAt = DateTime.tryParse(json['updated_at']);
      }

      if (json['template_version_detail'] != null &&
          json['template_version_detail'] is Map<String, dynamic>) {
        templateVersionDetail =
            TemplateVersionDetail.fromJson(json['template_version_detail']);
      }
    } catch (e) {
      print('Error parsing FormResponse: $e');
      rethrow;
    }
  }
}

class TemplateVersionDetail {
  int? id;
  int? template;
  int? version;
  TemplateDetail? templateDetail;
  FormSchema? schema;
  String? title;
  bool? isPublished;
  bool? isDefaultForNewResponses;

  TemplateVersionDetail({
    this.id,
    this.template,
    this.version,
    this.templateDetail,
    this.schema,
    this.title,
    this.isPublished,
    this.isDefaultForNewResponses,
  });

  TemplateVersionDetail.fromJson(Map<String, dynamic> json) {
    try {
      id = json['id'];
      template = json['template'];
      version = json['version'];
      title = json['title'];
      isPublished = json['is_published'];
      isDefaultForNewResponses = json['is_default_for_new_responses'];

      if (json['template_detail'] != null &&
          json['template_detail'] is Map<String, dynamic>) {
        templateDetail = TemplateDetail.fromJson(json['template_detail']);
      }

      if (json['schema'] != null && json['schema'] is Map<String, dynamic>) {
        schema = FormSchema.fromJson(json['schema']);
      }
    } catch (e) {
      print('Error parsing TemplateVersionDetail: $e');
      rethrow;
    }
  }
}

class TemplateDetail {
  int? id;
  String? name;
  String? code;
  String? description;

  TemplateDetail({this.id, this.name, this.code, this.description});

  TemplateDetail.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    code = json['code'];
    description = json['description'];
  }
}
