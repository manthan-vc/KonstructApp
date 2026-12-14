// lib/src/explore/my_wirs/wir_model.dart

// Dart imports:
import 'dart:convert';

class WirModel {
  final int id;
  final int projectId;
  final int? clientId;
  final String createdAt;
  final String updatedAt;
  final String dateOfSubmission;
  final String inspectionRequestNo;
  final String? dateOfInspection;
  final String timeOfInspection;
  final String descriptionOfWork;
  final List<String> workTypes;
  final String locationGridlines;
  final String zoneArea;
  final String approvedWmsRefNo;
  final String element;
  final bool attKeyPlan;
  final bool attChecklist;
  final bool attClearance;
  final bool attDrawing;
  final bool attOther;
  final String attOtherText;
  final int createdBy;
  final String createdByName;
  final int currentAssignee;
  final String currentAssigneeName;
  final String status;
  final String decision;
  final String decisionLabel;
  final String decisionDisplay;
  final String consultantComments;
  final String contractorRepName;
  final String contractorRepSign;
  final String? contractorRepSignDate;
  final String inspectorName;
  final String? inspectorSign;
  final String? inspectorSignDate;
  final String projectDisplayName;
  final String wirTitle;
  final String? clientLogo;
  final String? pmcLogo;
  final String? contractorLogo;
  final String clientName;
  final String clientSubtitle;
  final Map<String, dynamic> extraData;
  final List<Attachment> attachments;
  final List<WirAction> actions;

  WirModel({
    required this.id,
    required this.projectId,
    this.clientId,
    required this.createdAt,
    required this.updatedAt,
    required this.dateOfSubmission,
    required this.inspectionRequestNo,
    this.dateOfInspection,
    required this.timeOfInspection,
    required this.descriptionOfWork,
    required this.workTypes,
    required this.locationGridlines,
    required this.zoneArea,
    required this.approvedWmsRefNo,
    required this.element,
    required this.attKeyPlan,
    required this.attChecklist,
    required this.attClearance,
    required this.attDrawing,
    required this.attOther,
    required this.attOtherText,
    required this.createdBy,
    required this.createdByName,
    required this.currentAssignee,
    required this.currentAssigneeName,
    required this.status,
    required this.decision,
    required this.decisionLabel,
    required this.decisionDisplay,
    required this.consultantComments,
    required this.contractorRepName,
    required this.contractorRepSign,
    this.contractorRepSignDate,
    required this.inspectorName,
    this.inspectorSign,
    this.inspectorSignDate,
    required this.projectDisplayName,
    required this.wirTitle,
    this.clientLogo,
    this.pmcLogo,
    this.contractorLogo,
    required this.clientName,
    required this.clientSubtitle,
    required this.extraData,
    required this.attachments,
    required this.actions,
  });

  factory WirModel.fromJson(Map<String, dynamic> json) {
    return WirModel(
      id: json['id'] ?? 0,
      projectId: json['project_id'] ?? 0,
      clientId: json['client_id'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      dateOfSubmission: json['date_of_submission'] ?? '',
      inspectionRequestNo: json['inspection_request_no'] ?? '',
      dateOfInspection: json['date_of_inspection'],
      timeOfInspection: json['time_of_inspection'] ?? '',
      descriptionOfWork: json['description_of_work'] ?? '',
      workTypes: List<String>.from(json['work_types'] ?? []),
      locationGridlines: json['location_gridlines'] ?? '',
      zoneArea: json['zone_area'] ?? '',
      approvedWmsRefNo: json['approved_wms_ref_no'] ?? '',
      element: json['element'] ?? '',
      attKeyPlan: json['att_key_plan'] ?? false,
      attChecklist: json['att_checklist'] ?? false,
      attClearance: json['att_clearance'] ?? false,
      attDrawing: json['att_drawing'] ?? false,
      attOther: json['att_other'] ?? false,
      attOtherText: json['att_other_text'] ?? '',
      createdBy: json['created_by'] ?? 0,
      createdByName: json['created_by_name'] ?? '',
      currentAssignee: json['current_assignee'] ?? 0,
      currentAssigneeName: json['current_assignee_name'] ?? '',
      status: json['status'] ?? '',
      decision: json['decision'] ?? '',
      decisionLabel: json['decision_label'] ?? '',
      decisionDisplay: json['decision_display'] ?? '',
      consultantComments: json['consultant_comments'] ?? '',
      contractorRepName: json['contractor_rep_name'] ?? '',
      contractorRepSign: json['contractor_rep_sign'] ?? '',
      contractorRepSignDate: json['contractor_rep_sign_date'],
      inspectorName: json['inspector_name'] ?? '',
      inspectorSign: json['inspector_sign'],
      inspectorSignDate: json['inspector_sign_date'],
      projectDisplayName: json['project_display_name'] ?? '',
      wirTitle: json['wir_title'] ?? '',
      clientLogo: json['client_logo'],
      pmcLogo: json['pmc_logo'],
      contractorLogo: json['contractor_logo'],
      clientName: json['client_name'] ?? '',
      clientSubtitle: json['client_subtitle'] ?? '',
      extraData: json['extra_data'] ?? {},
      attachments: (json['attachments'] as List?)
              ?.map((attachment) => Attachment.fromJson(attachment))
              .toList() ??
          [],
      actions: (json['actions'] as List?)
              ?.map((action) => WirAction.fromJson(action))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'client_id': clientId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'date_of_submission': dateOfSubmission,
      'inspection_request_no': inspectionRequestNo,
      'date_of_inspection': dateOfInspection,
      'time_of_inspection': timeOfInspection,
      'description_of_work': descriptionOfWork,
      'work_types': workTypes,
      'location_gridlines': locationGridlines,
      'zone_area': zoneArea,
      'approved_wms_ref_no': approvedWmsRefNo,
      'element': element,
      'att_key_plan': attKeyPlan,
      'att_checklist': attChecklist,
      'att_clearance': attClearance,
      'att_drawing': attDrawing,
      'att_other': attOther,
      'att_other_text': attOtherText,
      'created_by': createdBy,
      'created_by_name': createdByName,
      'current_assignee': currentAssignee,
      'current_assignee_name': currentAssigneeName,
      'status': status,
      'decision': decision,
      'decision_label': decisionLabel,
      'decision_display': decisionDisplay,
      'consultant_comments': consultantComments,
      'contractor_rep_name': contractorRepName,
      'contractor_rep_sign': contractorRepSign,
      'contractor_rep_sign_date': contractorRepSignDate,
      'inspector_name': inspectorName,
      'inspector_sign': inspectorSign,
      'inspector_sign_date': inspectorSignDate,
      'project_display_name': projectDisplayName,
      'wir_title': wirTitle,
      'client_logo': clientLogo,
      'pmc_logo': pmcLogo,
      'contractor_logo': contractorLogo,
      'client_name': clientName,
      'client_subtitle': clientSubtitle,
      'extra_data': extraData,
      'attachments':
          attachments.map((attachment) => attachment.toJson()).toList(),
      'actions': actions.map((action) => action.toJson()).toList(),
    };
  }
}

class Attachment {
  final int id;
  final String category;
  final String file;
  final String name;
  final String description;
  final String createdAt;

  Attachment({
    required this.id,
    required this.category,
    required this.file,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? 0,
      category: json['category'] ?? '',
      file: json['file'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'file': file,
      'name': name,
      'description': description,
      'created_at': createdAt,
    };
  }
}

class WirAction {
  final int id;
  final String action;
  final int fromUser;
  final String fromUserName;
  final int toUser;
  final String toUserName;
  final String previousStatus;
  final String newStatus;
  final String previousDecision;
  final String newDecision;
  final String previousDecisionLabel;
  final String newDecisionLabel;
  final String previousDecisionDisplay;
  final String newDecisionDisplay;
  final String comment;
  final String createdAt;

  WirAction({
    required this.id,
    required this.action,
    required this.fromUser,
    required this.fromUserName,
    required this.toUser,
    required this.toUserName,
    required this.previousStatus,
    required this.newStatus,
    required this.previousDecision,
    required this.newDecision,
    required this.previousDecisionLabel,
    required this.newDecisionLabel,
    required this.previousDecisionDisplay,
    required this.newDecisionDisplay,
    required this.comment,
    required this.createdAt,
  });

  factory WirAction.fromJson(Map<String, dynamic> json) {
    return WirAction(
      id: json['id'] ?? 0,
      action: json['action'] ?? '',
      fromUser: json['from_user'] ?? 0,
      fromUserName: json['from_user_name'] ?? '',
      toUser: json['to_user'] ?? 0,
      toUserName: json['to_user_name'] ?? '',
      previousStatus: json['previous_status'] ?? '',
      newStatus: json['new_status'] ?? '',
      previousDecision: json['previous_decision'] ?? '',
      newDecision: json['new_decision'] ?? '',
      previousDecisionLabel: json['previous_decision_label'] ?? '',
      newDecisionLabel: json['new_decision_label'] ?? '',
      previousDecisionDisplay: json['previous_decision_display'] ?? '',
      newDecisionDisplay: json['new_decision_display'] ?? '',
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'from_user': fromUser,
      'from_user_name': fromUserName,
      'to_user': toUser,
      'to_user_name': toUserName,
      'previous_status': previousStatus,
      'new_status': newStatus,
      'previous_decision': previousDecision,
      'new_decision': newDecision,
      'previous_decision_label': previousDecisionLabel,
      'new_decision_label': newDecisionLabel,
      'previous_decision_display': previousDecisionDisplay,
      'new_decision_display': newDecisionDisplay,
      'comment': comment,
      'created_at': createdAt,
    };
  }
}
