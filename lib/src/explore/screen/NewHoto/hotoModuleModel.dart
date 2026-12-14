// ignore_for_file: file_names

// Package imports:
import 'package:equatable/equatable.dart';

export 'genericInfoModel.dart';

// ─── HotoModuleModel ─────────────────────────────────────────────────────────

class HotoModuleModel extends Equatable {
  final int totalEntries;
  final int totalPages;
  final int currentPage;
  final List<HotoChecklist> checklists;

  const HotoModuleModel({
    required this.totalEntries,
    required this.totalPages,
    required this.currentPage,
    required this.checklists,
  });

  factory HotoModuleModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoModuleModel(
        totalEntries: 0,
        totalPages: 0,
        currentPage: 0,
        checklists: [],
      );
    }
    final rawList =
        (json['activities'] as List?) ?? (json['checklists'] as List?) ?? [];
    return HotoModuleModel(
      totalEntries: (json['total_count'] as num?)?.toInt() ??
          (json['total_entries'] as num?)?.toInt() ??
          0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 0,
      checklists: rawList
          .map((e) => HotoChecklist.fromJson(e as Map<String, dynamic>?))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_entries': totalEntries,
      'total_pages': totalPages,
      'current_page': currentPage,
      'checklists': checklists.map((e) => e.toJson()).toList(),
    };
  }

  HotoModuleModel copyWith({
    int? totalEntries,
    int? totalPages,
    int? currentPage,
    List<HotoChecklist>? checklists,
  }) {
    return HotoModuleModel(
      totalEntries: totalEntries ?? this.totalEntries,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      checklists: checklists ?? this.checklists,
    );
  }

  @override
  List<Object?> get props => [
        totalEntries,
        totalPages,
        currentPage,
        checklists,
      ];
}

// ─── HotoChecklist ───────────────────────────────────────────────────────────

class HotoChecklist extends Equatable {
  final int id;
  final int checklistId;
  final int siteId;
  final String frequency;
  final String startDate;
  final String endDate;
  final int userId;
  final String gracePeriodUnit;
  final int gracePeriodValue;
  final String createdAt;
  final String updatedAt;
  final String name;
  final String occurs;
  final String ctype;
  final String priorityLevel;
  final int gracePeriod;
  final bool isApproved;
  final int groupId;
  final int subGroupId;
  final int supplierId;
  final bool lockOverdue;
  final bool weightageEnabled;
  final double totalWeightage;
  final bool active;
  final List<String> supervisors;
  final String groupName;
  final HotoChecklistCron? checklistCron;
  final HotoDisabledSummary? disabledSummary;
  final List<HotoGroup> groups;
  final String url;
  final String status;
  final String location;
  final String assetName;
  final String softServiceName;
  final String assignedToName;
  final int assetId;
  final int softServiceId;
  final String startTime;
  final String endTime;

  const HotoChecklist({
    required this.id,
    this.checklistId = 0,
    required this.siteId,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.userId,
    required this.gracePeriodUnit,
    required this.gracePeriodValue,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.occurs,
    required this.ctype,
    required this.priorityLevel,
    required this.gracePeriod,
    required this.isApproved,
    required this.groupId,
    required this.subGroupId,
    required this.supplierId,
    required this.lockOverdue,
    required this.weightageEnabled,
    required this.totalWeightage,
    required this.active,
    required this.supervisors,
    required this.groupName,
    required this.checklistCron,
    required this.disabledSummary,
    required this.groups,
    required this.url,
    this.status = '',
    this.location = '',
    this.assetName = '',
    this.softServiceName = '',
    this.assignedToName = '',
    this.assetId = 0,
    this.softServiceId = 0,
    this.startTime = '',
    this.endTime = '',
  });

  List<HotoQuestion> get allQuestions {
    final list = <HotoQuestion>[];
    for (final group in groups) {
      list.addAll(group.questions);
    }
    return list;
  }

  int get totalQuestionsCount => allQuestions.length;

  factory HotoChecklist.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoChecklist(
        id: 0,
        checklistId: 0,
        siteId: 0,
        frequency: '',
        startDate: '',
        endDate: '',
        userId: 0,
        gracePeriodUnit: '',
        gracePeriodValue: 0,
        createdAt: '',
        updatedAt: '',
        name: '',
        occurs: '',
        ctype: '',
        priorityLevel: '',
        gracePeriod: 0,
        isApproved: false,
        groupId: 0,
        subGroupId: 0,
        supplierId: 0,
        lockOverdue: false,
        weightageEnabled: false,
        totalWeightage: 0.0,
        active: false,
        supervisors: [],
        groupName: '',
        checklistCron: null,
        disabledSummary: null,
        groups: [],
        url: '',
        status: '',
        location: '',
        assetName: '',
        softServiceName: '',
        assignedToName: '',
        assetId: 0,
        softServiceId: 0,
        startTime: '',
        endTime: '',
      );
    }

    final name = (json['checklist_name'] ?? json['name'] ?? '').toString();
    final freq =
        (json['checklist_frequency'] ?? json['frequency'] ?? '').toString();
    final status = (json['status'] ?? '').toString();
    final active = json['active'] as bool? ??
        (status.isNotEmpty ? status.toLowerCase() != 'inactive' : false);

    final groupName = (json['group_name'] ??
            json['soft_service_name'] ??
            json['asset_name'] ??
            json['location'] ??
            '')
        .toString();

    List<String> supervisors = [];
    if (json['supervisors'] is List &&
        (json['supervisors'] as List).isNotEmpty) {
      supervisors =
          (json['supervisors'] as List).map((e) => e.toString()).toList();
    } else if (json['assigned_to_name'] != null &&
        json['assigned_to_name'].toString().isNotEmpty) {
      supervisors = json['assigned_to_name']
          .toString()
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    HotoDisabledSummary? disabledSummary;
    if (json['disabled_summary'] is Map<String, dynamic>) {
      disabledSummary = HotoDisabledSummary.fromJson(
          json['disabled_summary'] as Map<String, dynamic>?);
    } else if (status.toLowerCase() == 'overdue') {
      disabledSummary = const HotoDisabledSummary(
        total: 1,
        overdue: 1,
        upcoming: 0,
        minDate: '',
        maxDate: '',
      );
    }

    return HotoChecklist(
      id: (json['id'] as num?)?.toInt() ?? 0,
      checklistId: (json['checklist_id'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      siteId: (json['site_id'] as num?)?.toInt() ?? 0,
      frequency: freq,
      startDate: (json['start_date'] ?? json['start_time'] ?? '').toString(),
      endDate: (json['end_date'] ?? json['end_time'] ?? '').toString(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      gracePeriodUnit: json['grace_period_unit']?.toString() ?? '',
      gracePeriodValue: (json['grace_period_value'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      name: name,
      occurs: json['occurs']?.toString() ?? '',
      ctype: json['ctype']?.toString() ??
          (json['soft_service_name'] != null ? 'soft_service' : 'routine'),
      priorityLevel: json['priority_level']?.toString() ?? '',
      gracePeriod: (json['grace_period'] as num?)?.toInt() ?? 0,
      isApproved: json['is_approved'] as bool? ?? false,
      groupId: (json['group_id'] as num?)?.toInt() ?? 0,
      subGroupId: (json['sub_group_id'] as num?)?.toInt() ?? 0,
      supplierId: (json['supplier_id'] as num?)?.toInt() ?? 0,
      lockOverdue: json['lock_overdue'] as bool? ?? false,
      weightageEnabled: json['weightage_enabled'] as bool? ?? false,
      totalWeightage: (json['total_weightage'] as num?)?.toDouble() ?? 0.0,
      active: active,
      supervisors: supervisors,
      groupName: groupName,
      checklistCron: json['checklist_cron'] != null
          ? HotoChecklistCron.fromJson(
              json['checklist_cron'] as Map<String, dynamic>?)
          : null,
      disabledSummary: disabledSummary,
      groups: (json['groups'] as List? ?? [])
          .map((e) => HotoGroup.fromJson(e as Map<String, dynamic>?))
          .toList(),
      url: json['url']?.toString() ?? '',
      status: status,
      location: json['location']?.toString() ?? '',
      assetName: json['asset_name']?.toString() ?? '',
      softServiceName: json['soft_service_name']?.toString() ?? '',
      assignedToName: json['assigned_to_name']?.toString() ?? '',
      assetId: (json['asset_id'] as num?)?.toInt() ?? 0,
      softServiceId: (json['soft_service_id'] as num?)?.toInt() ?? 0,
      startTime: json['start_time']?.toString() ?? '',
      endTime: json['end_time']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'site_id': siteId,
      'frequency': frequency,
      'start_date': startDate,
      'end_date': endDate,
      'user_id': userId,
      'grace_period_unit': gracePeriodUnit,
      'grace_period_value': gracePeriodValue,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'name': name,
      'occurs': occurs,
      'ctype': ctype,
      'priority_level': priorityLevel,
      'grace_period': gracePeriod,
      'is_approved': isApproved,
      'group_id': groupId,
      'sub_group_id': subGroupId,
      'supplier_id': supplierId,
      'lock_overdue': lockOverdue,
      'weightage_enabled': weightageEnabled,
      'total_weightage': totalWeightage,
      'active': active,
      'supervisors': supervisors,
      'group_name': groupName,
      'checklist_cron': checklistCron?.toJson(),
      'disabled_summary': disabledSummary?.toJson(),
      'groups': groups.map((e) => e.toJson()).toList(),
      'url': url,
      'status': status,
      'location': location,
      'asset_name': assetName,
      'soft_service_name': softServiceName,
      'assigned_to_name': assignedToName,
      'asset_id': assetId,
      'soft_service_id': softServiceId,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  HotoChecklist copyWith({
    int? id,
    int? checklistId,
    int? siteId,
    String? frequency,
    String? startDate,
    String? endDate,
    int? userId,
    String? gracePeriodUnit,
    int? gracePeriodValue,
    String? createdAt,
    String? updatedAt,
    String? name,
    String? occurs,
    String? ctype,
    String? priorityLevel,
    int? gracePeriod,
    bool? isApproved,
    int? groupId,
    int? subGroupId,
    int? supplierId,
    bool? lockOverdue,
    bool? weightageEnabled,
    double? totalWeightage,
    bool? active,
    List<String>? supervisors,
    String? groupName,
    HotoChecklistCron? checklistCron,
    HotoDisabledSummary? disabledSummary,
    List<HotoGroup>? groups,
    String? url,
    String? status,
    String? location,
    String? assetName,
    String? softServiceName,
    String? assignedToName,
    int? assetId,
    int? softServiceId,
    String? startTime,
    String? endTime,
  }) {
    return HotoChecklist(
      id: id ?? this.id,
      checklistId: checklistId ?? this.checklistId,
      siteId: siteId ?? this.siteId,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      userId: userId ?? this.userId,
      gracePeriodUnit: gracePeriodUnit ?? this.gracePeriodUnit,
      gracePeriodValue: gracePeriodValue ?? this.gracePeriodValue,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      occurs: occurs ?? this.occurs,
      ctype: ctype ?? this.ctype,
      priorityLevel: priorityLevel ?? this.priorityLevel,
      gracePeriod: gracePeriod ?? this.gracePeriod,
      isApproved: isApproved ?? this.isApproved,
      groupId: groupId ?? this.groupId,
      subGroupId: subGroupId ?? this.subGroupId,
      supplierId: supplierId ?? this.supplierId,
      lockOverdue: lockOverdue ?? this.lockOverdue,
      weightageEnabled: weightageEnabled ?? this.weightageEnabled,
      totalWeightage: totalWeightage ?? this.totalWeightage,
      active: active ?? this.active,
      supervisors: supervisors ?? this.supervisors,
      groupName: groupName ?? this.groupName,
      checklistCron: checklistCron ?? this.checklistCron,
      disabledSummary: disabledSummary ?? this.disabledSummary,
      groups: groups ?? this.groups,
      url: url ?? this.url,
      status: status ?? this.status,
      location: location ?? this.location,
      assetName: assetName ?? this.assetName,
      softServiceName: softServiceName ?? this.softServiceName,
      assignedToName: assignedToName ?? this.assignedToName,
      assetId: assetId ?? this.assetId,
      softServiceId: softServiceId ?? this.softServiceId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  List<Object?> get props => [
        id,
        checklistId,
        siteId,
        frequency,
        startDate,
        endDate,
        userId,
        gracePeriodUnit,
        gracePeriodValue,
        createdAt,
        updatedAt,
        name,
        occurs,
        ctype,
        priorityLevel,
        gracePeriod,
        isApproved,
        groupId,
        subGroupId,
        supplierId,
        lockOverdue,
        weightageEnabled,
        totalWeightage,
        active,
        supervisors,
        groupName,
        checklistCron,
        disabledSummary,
        groups,
        url,
        status,
        location,
        assetName,
        softServiceName,
        assignedToName,
        assetId,
        softServiceId,
        startTime,
        endTime,
      ];
}

// ─── HotoChecklistCron ───────────────────────────────────────────────────────

class HotoChecklistCron extends Equatable {
  final int id;
  final int checklistId;
  final String expression;
  final String createdAt;
  final String updatedAt;

  const HotoChecklistCron({
    required this.id,
    required this.checklistId,
    required this.expression,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HotoChecklistCron.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoChecklistCron(
        id: 0,
        checklistId: 0,
        expression: '',
        createdAt: '',
        updatedAt: '',
      );
    }
    return HotoChecklistCron(
      id: (json['id'] as num?)?.toInt() ?? 0,
      checklistId: (json['checklist_id'] as num?)?.toInt() ?? 0,
      expression: json['expression']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'expression': expression,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  HotoChecklistCron copyWith({
    int? id,
    int? checklistId,
    String? expression,
    String? createdAt,
    String? updatedAt,
  }) {
    return HotoChecklistCron(
      id: id ?? this.id,
      checklistId: checklistId ?? this.checklistId,
      expression: expression ?? this.expression,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        checklistId,
        expression,
        createdAt,
        updatedAt,
      ];
}

// ─── HotoDisabledSummary ─────────────────────────────────────────────────────

class HotoDisabledSummary extends Equatable {
  final int total;
  final int overdue;
  final int upcoming;
  final String minDate;
  final String maxDate;

  const HotoDisabledSummary({
    required this.total,
    required this.overdue,
    required this.upcoming,
    required this.minDate,
    required this.maxDate,
  });

  factory HotoDisabledSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoDisabledSummary(
        total: 0,
        overdue: 0,
        upcoming: 0,
        minDate: '',
        maxDate: '',
      );
    }
    return HotoDisabledSummary(
      total: (json['total'] as num?)?.toInt() ?? 0,
      overdue: (json['overdue'] as num?)?.toInt() ?? 0,
      upcoming: (json['upcoming'] as num?)?.toInt() ?? 0,
      minDate: json['min_date']?.toString() ?? '',
      maxDate: json['max_date']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'overdue': overdue,
      'upcoming': upcoming,
      'min_date': minDate,
      'max_date': maxDate,
    };
  }

  HotoDisabledSummary copyWith({
    int? total,
    int? overdue,
    int? upcoming,
    String? minDate,
    String? maxDate,
  }) {
    return HotoDisabledSummary(
      total: total ?? this.total,
      overdue: overdue ?? this.overdue,
      upcoming: upcoming ?? this.upcoming,
      minDate: minDate ?? this.minDate,
      maxDate: maxDate ?? this.maxDate,
    );
  }

  @override
  List<Object?> get props => [
        total,
        overdue,
        upcoming,
        minDate,
        maxDate,
      ];
}

// ─── HotoGroup ───────────────────────────────────────────────────────────────

class HotoGroup extends Equatable {
  final int groupId;
  final List<HotoQuestion> questions;

  const HotoGroup({
    required this.groupId,
    required this.questions,
  });

  factory HotoGroup.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoGroup(
        groupId: 0,
        questions: [],
      );
    }
    return HotoGroup(
      groupId: (json['group_id'] as num?)?.toInt() ?? 0,
      questions: (json['questions'] as List? ?? [])
          .map((e) => HotoQuestion.fromJson(e as Map<String, dynamic>?))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'questions': questions.map((e) => e.toJson()).toList(),
    };
  }

  HotoGroup copyWith({
    int? groupId,
    List<HotoQuestion>? questions,
  }) {
    return HotoGroup(
      groupId: groupId ?? this.groupId,
      questions: questions ?? this.questions,
    );
  }

  @override
  List<Object?> get props => [
        groupId,
        questions,
      ];
}

// ─── HotoQuestion ────────────────────────────────────────────────────────────

class HotoQuestion extends Equatable {
  final int id;
  final int checklistId;
  final String name;
  final String qtype;
  final String option1;
  final String valueType1;
  final String option2;
  final String valueType2;
  final String option3;
  final String valueType3;
  final String option4;
  final String valueType4;
  final bool questionMandatory;
  final bool imageMandatory;
  final String createdAt;
  final String updatedAt;
  final String helpText;
  final String weightage;
  final bool helpTextEnabled;
  final bool rating;
  final bool reading;
  final int groupId;
  final String fieldType;
  final String kpiKey;
  final String aggregationType;
  final String categoryTag;
  final String unitLabel;
  final String minValue;
  final String maxValue;
  final String group;

  const HotoQuestion({
    required this.id,
    required this.checklistId,
    required this.name,
    required this.qtype,
    required this.option1,
    required this.valueType1,
    required this.option2,
    required this.valueType2,
    required this.option3,
    required this.valueType3,
    required this.option4,
    required this.valueType4,
    required this.questionMandatory,
    required this.imageMandatory,
    required this.createdAt,
    required this.updatedAt,
    required this.helpText,
    required this.weightage,
    required this.helpTextEnabled,
    required this.rating,
    required this.reading,
    required this.groupId,
    required this.fieldType,
    required this.kpiKey,
    required this.aggregationType,
    required this.categoryTag,
    required this.unitLabel,
    required this.minValue,
    required this.maxValue,
    required this.group,
  });

  factory HotoQuestion.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const HotoQuestion(
        id: 0,
        checklistId: 0,
        name: '',
        qtype: '',
        option1: '',
        valueType1: '',
        option2: '',
        valueType2: '',
        option3: '',
        valueType3: '',
        option4: '',
        valueType4: '',
        questionMandatory: false,
        imageMandatory: false,
        createdAt: '',
        updatedAt: '',
        helpText: '',
        weightage: '',
        helpTextEnabled: false,
        rating: false,
        reading: false,
        groupId: 0,
        fieldType: '',
        kpiKey: '',
        aggregationType: '',
        categoryTag: '',
        unitLabel: '',
        minValue: '',
        maxValue: '',
        group: '',
      );
    }
    return HotoQuestion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      checklistId: (json['checklist_id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      qtype: json['qtype']?.toString() ?? '',
      option1: json['option1']?.toString() ?? '',
      valueType1: json['value_type1']?.toString() ?? '',
      option2: json['option2']?.toString() ?? '',
      valueType2: json['value_type2']?.toString() ?? '',
      option3: json['option3']?.toString() ?? '',
      valueType3: json['value_type3']?.toString() ?? '',
      option4: json['option4']?.toString() ?? '',
      valueType4: json['value_type4']?.toString() ?? '',
      questionMandatory: json['question_mandatory'] as bool? ?? false,
      imageMandatory: json['image_mandatory'] as bool? ?? false,
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      helpText: json['help_text']?.toString() ?? '',
      weightage: json['weightage']?.toString() ?? '',
      helpTextEnabled:
          (json['help_text_enabled'] ?? json['help_text_enbled']) as bool? ??
              false,
      rating: json['rating'] as bool? ?? false,
      reading: json['reading'] as bool? ?? false,
      groupId: (json['group_id'] as num?)?.toInt() ?? 0,
      fieldType: json['field_type']?.toString() ?? '',
      kpiKey: json['kpi_key']?.toString() ?? '',
      aggregationType: json['aggregation_type']?.toString() ?? '',
      categoryTag: json['category_tag']?.toString() ?? '',
      unitLabel: json['unit_label']?.toString() ?? '',
      minValue: json['min_value']?.toString() ?? '',
      maxValue: json['max_value']?.toString() ?? '',
      group: json['group']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'name': name,
      'qtype': qtype,
      'option1': option1,
      'value_type1': valueType1,
      'option2': option2,
      'value_type2': valueType2,
      'option3': option3,
      'value_type3': valueType3,
      'option4': option4,
      'value_type4': valueType4,
      'question_mandatory': questionMandatory,
      'image_mandatory': imageMandatory,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'help_text': helpText,
      'weightage': weightage,
      'help_text_enbled': helpTextEnabled,
      'help_text_enabled': helpTextEnabled,
      'rating': rating,
      'reading': reading,
      'group_id': groupId,
      'field_type': fieldType,
      'kpi_key': kpiKey,
      'aggregation_type': aggregationType,
      'category_tag': categoryTag,
      'unit_label': unitLabel,
      'min_value': minValue,
      'max_value': maxValue,
      'group': group,
    };
  }

  HotoQuestion copyWith({
    int? id,
    int? checklistId,
    String? name,
    String? qtype,
    String? option1,
    String? valueType1,
    String? option2,
    String? valueType2,
    String? option3,
    String? valueType3,
    String? option4,
    String? valueType4,
    bool? questionMandatory,
    bool? imageMandatory,
    String? createdAt,
    String? updatedAt,
    String? helpText,
    String? weightage,
    bool? helpTextEnabled,
    bool? rating,
    bool? reading,
    int? groupId,
    String? fieldType,
    String? kpiKey,
    String? aggregationType,
    String? categoryTag,
    String? unitLabel,
    String? minValue,
    String? maxValue,
    String? group,
  }) {
    return HotoQuestion(
      id: id ?? this.id,
      checklistId: checklistId ?? this.checklistId,
      name: name ?? this.name,
      qtype: qtype ?? this.qtype,
      option1: option1 ?? this.option1,
      valueType1: valueType1 ?? this.valueType1,
      option2: option2 ?? this.option2,
      valueType2: valueType2 ?? this.valueType2,
      option3: option3 ?? this.option3,
      valueType3: valueType3 ?? this.valueType3,
      option4: option4 ?? this.option4,
      valueType4: valueType4 ?? this.valueType4,
      questionMandatory: questionMandatory ?? this.questionMandatory,
      imageMandatory: imageMandatory ?? this.imageMandatory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      helpText: helpText ?? this.helpText,
      weightage: weightage ?? this.weightage,
      helpTextEnabled: helpTextEnabled ?? this.helpTextEnabled,
      rating: rating ?? this.rating,
      reading: reading ?? this.reading,
      groupId: groupId ?? this.groupId,
      fieldType: fieldType ?? this.fieldType,
      kpiKey: kpiKey ?? this.kpiKey,
      aggregationType: aggregationType ?? this.aggregationType,
      categoryTag: categoryTag ?? this.categoryTag,
      unitLabel: unitLabel ?? this.unitLabel,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      group: group ?? this.group,
    );
  }

  @override
  List<Object?> get props => [
        id,
        checklistId,
        name,
        qtype,
        option1,
        valueType1,
        option2,
        valueType2,
        option3,
        valueType3,
        option4,
        valueType4,
        questionMandatory,
        imageMandatory,
        createdAt,
        updatedAt,
        helpText,
        weightage,
        helpTextEnabled,
        rating,
        reading,
        groupId,
        fieldType,
        kpiKey,
        aggregationType,
        categoryTag,
        unitLabel,
        minValue,
        maxValue,
        group,
      ];
}
