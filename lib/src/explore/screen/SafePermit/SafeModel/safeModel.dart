class PtwModel {
  final int? id;
  final String? ptwNo;
  final String? ptwDisplayNo;
  final int? templateId;
  final String? templateName;
  final int? selectedFlowId;
  final int? templateVersion;
  final String? currentStatus;
  final String? currentStage;
  final int? currentStageConfigId;
  final int? currentAssignedGroupId;
  final String? currentAssignedGroupCode;
  final String? currentAssignedGroupName;
  final dynamic nextStageConfig;

  final String? lastRejectionRemarks;
  final int? lastRejectedById;
  final DateTime? lastRejectedAt;

  final DateTime? closedAt;
  final String? closedAtDisplay;

  final DateTime? issuedAt;
  final String? issuedAtDisplay;

  final DateTime? cancelledAt;
  final String? cancelledAtDisplay;

  final DateTime? rejectedAt;
  final String? rejectedAtDisplay;

  final DateTime? workflowMovedAt;
  final String? workflowMovedAtDisplay;

  final ActionTimestamps? actionTimestamps;

  final int? issueRejectionCount;
  final int? closureRejectionCount;
  final int? cancelCount;

  final String? latestCancelReason;
  final String? latestCancelledByName;
  final DateTime? latestCancelledAt;
  final String? latestCancelledAtDisplay;

  final bool? isCancelResubmissionReview;
  final bool? isFinalRejected;
  final bool? isFinalCancelled;

  final List<dynamic>? cancelledQuestionIds;
  final List<dynamic>? latestCancelQuestionComments;

  final WorkflowPermissions? workflowPermissions;
  final WorkflowSummary? workflowSummary;

  final int? projectId;
  final int? organizationId;
  final int? createdById;
  final String? createdByName;
  final String? contractorName;
  final String? createdByUserType;
  final String? lastActionByName;
  final DateTime? lastActionAt;
  final DateTime? submittedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PtwModel({
    this.id,
    this.ptwNo,
    this.ptwDisplayNo,
    this.templateId,
    this.templateName,
    this.selectedFlowId,
    this.templateVersion,
    this.currentStatus,
    this.currentStage,
    this.currentStageConfigId,
    this.currentAssignedGroupId,
    this.currentAssignedGroupCode,
    this.currentAssignedGroupName,
    this.nextStageConfig,
    this.lastRejectionRemarks,
    this.lastRejectedById,
    this.lastRejectedAt,
    this.closedAt,
    this.closedAtDisplay,
    this.issuedAt,
    this.issuedAtDisplay,
    this.cancelledAt,
    this.cancelledAtDisplay,
    this.rejectedAt,
    this.rejectedAtDisplay,
    this.workflowMovedAt,
    this.workflowMovedAtDisplay,
    this.actionTimestamps,
    this.issueRejectionCount,
    this.closureRejectionCount,
    this.cancelCount,
    this.latestCancelReason,
    this.latestCancelledByName,
    this.latestCancelledAt,
    this.latestCancelledAtDisplay,
    this.isCancelResubmissionReview,
    this.isFinalRejected,
    this.isFinalCancelled,
    this.cancelledQuestionIds,
    this.latestCancelQuestionComments,
    this.workflowPermissions,
    this.workflowSummary,
    this.projectId,
    this.organizationId,
    this.createdById,
    this.createdByName,
    this.contractorName,
    this.createdByUserType,
    this.lastActionByName,
    this.lastActionAt,
    this.submittedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory PtwModel.fromJson(Map<String, dynamic> json) {
    return PtwModel(
      id: json['id'],
      ptwNo: json['ptw_no'],
      ptwDisplayNo: json['ptw_display_no'],
      templateId: json['template_id'],
      templateName: json['template_name'],
      selectedFlowId: json['selected_flow_id'],
      templateVersion: json['template_version'],
      currentStatus: json['current_status'],
      currentStage: json['current_stage'],
      currentStageConfigId: json['current_stage_config_id'],
      currentAssignedGroupId: json['current_assigned_group_id'],
      currentAssignedGroupCode: json['current_assigned_group_code'],
      currentAssignedGroupName: json['current_assigned_group_name'],
      nextStageConfig: json['next_stage_config'],
      lastRejectionRemarks: json['last_rejection_remarks'],
      lastRejectedById: json['last_rejected_by_id'],
      lastRejectedAt: _parseDate(json['last_rejected_at']),
      closedAt: _parseDate(json['closed_at']),
      closedAtDisplay: json['closed_at_display'],
      issuedAt: _parseDate(json['issued_at']),
      issuedAtDisplay: json['issued_at_display'],
      cancelledAt: _parseDate(json['cancelled_at']),
      cancelledAtDisplay: json['cancelled_at_display'],
      rejectedAt: _parseDate(json['rejected_at']),
      rejectedAtDisplay: json['rejected_at_display'],
      workflowMovedAt: _parseDate(json['workflow_moved_at']),
      workflowMovedAtDisplay: json['workflow_moved_at_display'],
      actionTimestamps: json['action_timestamps'] != null
          ? ActionTimestamps.fromJson(json['action_timestamps'])
          : null,
      issueRejectionCount: json['issue_rejection_count'],
      closureRejectionCount: json['closure_rejection_count'],
      cancelCount: json['cancel_count'],
      latestCancelReason: json['latest_cancel_reason'],
      latestCancelledByName: json['latest_cancelled_by_name'],
      latestCancelledAt: _parseDate(json['latest_cancelled_at']),
      latestCancelledAtDisplay: json['latest_cancelled_at_display'],
      isCancelResubmissionReview: json['is_cancel_resubmission_review'],
      isFinalRejected: json['is_final_rejected'],
      isFinalCancelled: json['is_final_cancelled'],
      cancelledQuestionIds: json['cancelled_question_ids'] != null
          ? List<dynamic>.from(json['cancelled_question_ids'])
          : null,
      latestCancelQuestionComments:
          json['latest_cancel_question_comments'] != null
              ? List<dynamic>.from(
                  json['latest_cancel_question_comments'],
                )
              : null,
      workflowPermissions: json['workflow_permissions'] != null
          ? WorkflowPermissions.fromJson(json['workflow_permissions'])
          : null,
      workflowSummary: json['workflow_summary'] != null
          ? WorkflowSummary.fromJson(json['workflow_summary'])
          : null,
      projectId: json['project_id'],
      organizationId: json['organization_id'],
      createdById: json['created_by_id'],
      createdByName: json['created_by_name'],
      contractorName: json['contractor_name'],
      createdByUserType: json['created_by_user_type'],
      lastActionByName: json['last_action_by_name'],
      lastActionAt: _parseDate(json['last_action_at']),
      submittedAt: _parseDate(json['submitted_at']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ptw_no': ptwNo,
      'ptw_display_no': ptwDisplayNo,
      'template_id': templateId,
      'template_name': templateName,
      'selected_flow_id': selectedFlowId,
      'template_version': templateVersion,
      'current_status': currentStatus,
      'current_stage': currentStage,
      'current_stage_config_id': currentStageConfigId,
      'current_assigned_group_id': currentAssignedGroupId,
      'current_assigned_group_code': currentAssignedGroupCode,
      'current_assigned_group_name': currentAssignedGroupName,
      'next_stage_config': nextStageConfig,
      'last_rejection_remarks': lastRejectionRemarks,
      'last_rejected_by_id': lastRejectedById,
      'last_rejected_at': lastRejectedAt?.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'closed_at_display': closedAtDisplay,
      'issued_at': issuedAt?.toIso8601String(),
      'issued_at_display': issuedAtDisplay,
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancelled_at_display': cancelledAtDisplay,
      'rejected_at': rejectedAt?.toIso8601String(),
      'rejected_at_display': rejectedAtDisplay,
      'workflow_moved_at': workflowMovedAt?.toIso8601String(),
      'workflow_moved_at_display': workflowMovedAtDisplay,
      'action_timestamps': actionTimestamps?.toJson(),
      'issue_rejection_count': issueRejectionCount,
      'closure_rejection_count': closureRejectionCount,
      'cancel_count': cancelCount,
      'latest_cancel_reason': latestCancelReason,
      'latest_cancelled_by_name': latestCancelledByName,
      'latest_cancelled_at': latestCancelledAt?.toIso8601String(),
      'latest_cancelled_at_display': latestCancelledAtDisplay,
      'is_cancel_resubmission_review': isCancelResubmissionReview,
      'is_final_rejected': isFinalRejected,
      'is_final_cancelled': isFinalCancelled,
      'cancelled_question_ids': cancelledQuestionIds,
      'latest_cancel_question_comments': latestCancelQuestionComments,
      'workflow_permissions': workflowPermissions?.toJson(),
      'workflow_summary': workflowSummary?.toJson(),
      'project_id': projectId,
      'organization_id': organizationId,
      'created_by_id': createdById,
      'created_by_name': createdByName,
      'contractor_name': contractorName,
      'created_by_user_type': createdByUserType,
      'last_action_by_name': lastActionByName,
      'last_action_at': lastActionAt?.toIso8601String(),
      'submitted_at': submittedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}

// ============================================================
// ACTION TIMESTAMPS
// ============================================================

class ActionTimestamps {
  final DateTime? raisedAt;
  final String? raisedAtDisplay;

  final DateTime? workflowMovedAt;
  final String? workflowMovedAtDisplay;

  final DateTime? issuedAt;
  final String? issuedAtDisplay;

  final DateTime? closedAt;
  final String? closedAtDisplay;

  final DateTime? cancelledAt;
  final String? cancelledAtDisplay;

  final DateTime? rejectedAt;
  final String? rejectedAtDisplay;

  ActionTimestamps({
    this.raisedAt,
    this.raisedAtDisplay,
    this.workflowMovedAt,
    this.workflowMovedAtDisplay,
    this.issuedAt,
    this.issuedAtDisplay,
    this.closedAt,
    this.closedAtDisplay,
    this.cancelledAt,
    this.cancelledAtDisplay,
    this.rejectedAt,
    this.rejectedAtDisplay,
  });

  factory ActionTimestamps.fromJson(Map<String, dynamic> json) {
    return ActionTimestamps(
      raisedAt: _parseDate(json['raised_at']),
      raisedAtDisplay: json['raised_at_display'],
      workflowMovedAt: _parseDate(json['workflow_moved_at']),
      workflowMovedAtDisplay: json['workflow_moved_at_display'],
      issuedAt: _parseDate(json['issued_at']),
      issuedAtDisplay: json['issued_at_display'],
      closedAt: _parseDate(json['closed_at']),
      closedAtDisplay: json['closed_at_display'],
      cancelledAt: _parseDate(json['cancelled_at']),
      cancelledAtDisplay: json['cancelled_at_display'],
      rejectedAt: _parseDate(json['rejected_at']),
      rejectedAtDisplay: json['rejected_at_display'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'raised_at': raisedAt?.toIso8601String(),
      'raised_at_display': raisedAtDisplay,
      'workflow_moved_at': workflowMovedAt?.toIso8601String(),
      'workflow_moved_at_display': workflowMovedAtDisplay,
      'issued_at': issuedAt?.toIso8601String(),
      'issued_at_display': issuedAtDisplay,
      'closed_at': closedAt?.toIso8601String(),
      'closed_at_display': closedAtDisplay,
      'cancelled_at': cancelledAt?.toIso8601String(),
      'cancelled_at_display': cancelledAtDisplay,
      'rejected_at': rejectedAt?.toIso8601String(),
      'rejected_at_display': rejectedAtDisplay,
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}

// ============================================================
// WORKFLOW PERMISSIONS
// ============================================================

class WorkflowPermissions {
  final bool? canEdit;
  final bool? canSubmit;
  final bool? canForward;
  final bool? canApprove;
  final bool? canReject;
  final bool? canHold;
  final bool? canStop;
  final bool? canCancel;
  final bool? canRequestClosure;

  WorkflowPermissions({
    this.canEdit,
    this.canSubmit,
    this.canForward,
    this.canApprove,
    this.canReject,
    this.canHold,
    this.canStop,
    this.canCancel,
    this.canRequestClosure,
  });

  factory WorkflowPermissions.fromJson(Map<String, dynamic> json) {
    return WorkflowPermissions(
      canEdit: json['can_edit'],
      canSubmit: json['can_submit'],
      canForward: json['can_forward'],
      canApprove: json['can_approve'],
      canReject: json['can_reject'],
      canHold: json['can_hold'],
      canStop: json['can_stop'],
      canCancel: json['can_cancel'],
      canRequestClosure: json['can_request_closure'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'can_edit': canEdit,
      'can_submit': canSubmit,
      'can_forward': canForward,
      'can_approve': canApprove,
      'can_reject': canReject,
      'can_hold': canHold,
      'can_stop': canStop,
      'can_cancel': canCancel,
      'can_request_closure': canRequestClosure,
    };
  }
}

// ============================================================
// WORKFLOW SUMMARY
// ============================================================

class WorkflowSummary {
  final int? workflowVersion;
  final String? currentStatus;
  final int? currentGroupId;
  final String? currentGroupCode;
  final String? currentGroupName;
  final int? createdById;
  final int? lastActionById;
  final String? lastActionByName;
  final DateTime? lastActionAt;
  final DateTime? updatedAt;

  WorkflowSummary({
    this.workflowVersion,
    this.currentStatus,
    this.currentGroupId,
    this.currentGroupCode,
    this.currentGroupName,
    this.createdById,
    this.lastActionById,
    this.lastActionByName,
    this.lastActionAt,
    this.updatedAt,
  });

  factory WorkflowSummary.fromJson(Map<String, dynamic> json) {
    return WorkflowSummary(
      workflowVersion: json['workflow_version'],
      currentStatus: json['current_status'],
      currentGroupId: json['current_group_id'],
      currentGroupCode: json['current_group_code'],
      currentGroupName: json['current_group_name'],
      createdById: json['created_by_id'],
      lastActionById: json['last_action_by_id'],
      lastActionByName: json['last_action_by_name'],
      lastActionAt: _parseDate(json['last_action_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'workflow_version': workflowVersion,
      'current_status': currentStatus,
      'current_group_id': currentGroupId,
      'current_group_code': currentGroupCode,
      'current_group_name': currentGroupName,
      'created_by_id': createdById,
      'last_action_by_id': lastActionById,
      'last_action_by_name': lastActionByName,
      'last_action_at': lastActionAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
