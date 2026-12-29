// lib/src/explore/myMIRs/mir_model.dart

class MirModel {
  final int id;
  final int projectId;
  final String projectName;
  final String createdAt;
  final String updatedAt;
  final String mirNumber;
  final String? date;
  final String location;
  final String? logo;
  final String imsTitle;
  final String reportTitle;
  final String companyName;
  final String sourceType;
  final int createdBy;
  final String createdByName;
  final int? currentAssignee;
  final String? currentAssigneeName;
  final String status;
  final String manufacturerName;
  final String certificateNo;
  final String? certificateDate;
  final String materialId;
  final String materialName;
  final String materialSpecification;
  final String materialDescription;
  final String materialUniqueId;

  // QC Report fields
  final String supplierQcReportNo;
  final String? supplierQcReportDate;
  final String detailsOfInspection;

  // Quantity fields
  final String? totalQty;
  final String? totalQtyTxt;
  final String? minQty;
  final String? maxQty;
  final String? acceptedQty;
  final String? acceptedQtyTxt;
  final String? rejectedQty;
  final String? rejectedQtyTxt;
  final String rejectionReason;

  // Test result fields
  final String visualTestResult;
  final String criteriaTestResult;

  // STC fields
  final String? stcMinLimit;
  final String? stcMinLimitTxt;
  final String? stcMaxLimit;
  final String? stcMaxLimitTxt;
  final String stcDocReference;

  // Inspection fields
  final String? inspectionMinLimit;
  final String? inspectionMinLimitTxt;
  final String? inspectionMaxLimit;
  final String? inspectionMaxLimitTxt;
  final String? inspectionActualValue;
  final String? inspectionActualValueTxt;
  final String inspectionDocReference;

  // Additional test fields
  final String processCompatibilityTest;
  final String otherRequiredTests;

  // Team signature fields
  final String storeTeamName;
  final String? storeTeamSign;
  final String? storeTeamSignDate;
  final String qcTeamName;
  final String? qcTeamSign;
  final String? qcTeamSignDate;
  final String projectInchargeName;
  final String? projectInchargeSign;
  final String? projectInchargeSignDate;

  // Extra data and nested objects
  final Map<String, dynamic> extraData;
  final List<MaterialImage> materialImages;
  final List<Attachment> attachments;
  final List<MirAction> actions;

  MirModel({
    required this.id,
    required this.projectId,
    this.projectName = '',
    required this.createdAt,
    required this.updatedAt,
    required this.mirNumber,
    this.date,
    required this.location,
    this.logo,
    required this.imsTitle,
    required this.reportTitle,
    required this.companyName,
    required this.sourceType,
    required this.createdBy,
    required this.createdByName,
    this.currentAssignee,
    this.currentAssigneeName,
    required this.status,
    required this.manufacturerName,
    required this.certificateNo,
    this.certificateDate,
    required this.materialId,
    required this.materialName,
    required this.materialSpecification,
    required this.materialDescription,
    required this.materialUniqueId,
    required this.supplierQcReportNo,
    this.supplierQcReportDate,
    required this.detailsOfInspection,
    this.totalQty,
    this.totalQtyTxt,
    this.minQty,
    this.maxQty,
    this.acceptedQty,
    this.acceptedQtyTxt,
    this.rejectedQty,
    this.rejectedQtyTxt,
    required this.rejectionReason,
    required this.visualTestResult,
    required this.criteriaTestResult,
    this.stcMinLimit,
    this.stcMinLimitTxt,
    this.stcMaxLimit,
    this.stcMaxLimitTxt,
    required this.stcDocReference,
    this.inspectionMinLimit,
    this.inspectionMinLimitTxt,
    this.inspectionMaxLimit,
    this.inspectionMaxLimitTxt,
    this.inspectionActualValue,
    this.inspectionActualValueTxt,
    required this.inspectionDocReference,
    required this.processCompatibilityTest,
    required this.otherRequiredTests,
    required this.storeTeamName,
    this.storeTeamSign,
    this.storeTeamSignDate,
    required this.qcTeamName,
    this.qcTeamSign,
    this.qcTeamSignDate,
    required this.projectInchargeName,
    this.projectInchargeSign,
    this.projectInchargeSignDate,
    required this.extraData,
    required this.materialImages,
    required this.attachments,
    required this.actions,
  });

  factory MirModel.fromJson(Map<String, dynamic> json) {
    return MirModel(
      id: json['id'] is num
          ? (json['id'] as num).toInt()
          : (int.tryParse(json['id']?.toString() ?? '') ?? 0),
      projectId: json['project_id'] is num
          ? (json['project_id'] as num).toInt()
          : (int.tryParse(json['project_id']?.toString() ?? '') ?? 0),
      projectName: json['project_name']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      mirNumber: json['mir_number']?.toString() ?? '',
      date: json['date']?.toString(),
      location: json['location']?.toString() ?? '',
      logo: json['logo']?.toString(),
      imsTitle: json['ims_title']?.toString() ?? '',
      reportTitle: json['report_title']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? '',
      sourceType: json['source_type']?.toString() ?? '',
      createdBy: json['created_by'] is num
          ? (json['created_by'] as num).toInt()
          : (int.tryParse(json['created_by']?.toString() ?? '') ?? 0),
      createdByName: json['created_by_name']?.toString() ?? '',
      currentAssignee: json['current_assignee'] is num
          ? (json['current_assignee'] as num).toInt()
          : int.tryParse(json['current_assignee']?.toString() ?? ''),
      currentAssigneeName: json['current_assignee_name']?.toString(),
      status: json['status']?.toString() ?? '',
      manufacturerName: json['manufacturer_name']?.toString() ?? '',
      certificateNo: json['certificate_no']?.toString() ?? '',
      certificateDate: json['certificate_date']?.toString(),
      materialId: json['material_id']?.toString() ?? '',
      materialName: json['material_name']?.toString() ?? '',
      materialSpecification: json['material_specification']?.toString() ?? '',
      materialDescription: json['material_description']?.toString() ?? '',
      materialUniqueId: json['material_unique_id']?.toString() ?? '',
      supplierQcReportNo: json['supplier_qc_report_no']?.toString() ?? '',
      supplierQcReportDate: json['supplier_qc_report_date']?.toString(),
      detailsOfInspection: json['details_of_inspection']?.toString() ?? '',
      totalQty: json['total_qty']?.toString(),
      totalQtyTxt: json['total_qty_txt']?.toString(),
      minQty: json['min_qty']?.toString(),
      maxQty: json['max_qty']?.toString(),
      acceptedQty: json['accepted_qty']?.toString(),
      acceptedQtyTxt: json['accepted_qty_txt']?.toString(),
      rejectedQty: json['rejected_qty']?.toString(),
      rejectedQtyTxt: json['rejected_qty_txt']?.toString(),
      rejectionReason: json['rejection_reason']?.toString() ?? '',
      visualTestResult: json['visual_test_result']?.toString() ?? '',
      criteriaTestResult: json['criteria_test_result']?.toString() ?? '',
      stcMinLimit: json['stc_min_limit']?.toString(),
      stcMinLimitTxt: json['stc_min_limit_txt']?.toString(),
      stcMaxLimit: json['stc_max_limit']?.toString(),
      stcMaxLimitTxt: json['stc_max_limit_txt']?.toString(),
      stcDocReference: json['stc_doc_reference']?.toString() ?? '',
      inspectionMinLimit: json['inspection_min_limit']?.toString(),
      inspectionMinLimitTxt: json['inspection_min_limit_txt']?.toString(),
      inspectionMaxLimit: json['inspection_max_limit']?.toString(),
      inspectionMaxLimitTxt: json['inspection_max_limit_txt']?.toString(),
      inspectionActualValue: json['inspection_actual_value']?.toString(),
      inspectionActualValueTxt: json['inspection_actual_value_txt']?.toString(),
      inspectionDocReference:
          json['inspection_doc_reference']?.toString() ?? '',
      processCompatibilityTest:
          json['process_compatibility_test']?.toString() ?? '',
      otherRequiredTests: json['other_required_tests']?.toString() ?? '',
      storeTeamName: json['store_team_name']?.toString() ?? '',
      storeTeamSign: json['store_team_sign']?.toString(),
      storeTeamSignDate: json['store_team_sign_date']?.toString(),
      qcTeamName: json['qc_team_name']?.toString() ?? '',
      qcTeamSign: json['qc_team_sign']?.toString(),
      qcTeamSignDate: json['qc_team_sign_date']?.toString(),
      projectInchargeName: json['project_incharge_name']?.toString() ?? '',
      projectInchargeSign: json['project_incharge_sign']?.toString(),
      projectInchargeSignDate: json['project_incharge_sign_date']?.toString(),
      extraData: (json['extra_data'] is Map<String, dynamic>)
          ? json['extra_data']
          : {},
      materialImages: (json['material_images'] as List?)
              ?.map((image) =>
                  MaterialImage.fromJson(image as Map<String, dynamic>))
              .toList() ??
          [],
      attachments: (json['attachments'] as List?)
              ?.map((attachment) =>
                  Attachment.fromJson(attachment as Map<String, dynamic>))
              .toList() ??
          [],
      actions: (json['actions'] as List?)
              ?.map((action) =>
                  MirAction.fromJson(action as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'mir_number': mirNumber,
      'date': date,
      'location': location,
      'logo': logo,
      'ims_title': imsTitle,
      'report_title': reportTitle,
      'company_name': companyName,
      'source_type': sourceType,
      'created_by': createdBy,
      'created_by_name': createdByName,
      'current_assignee': currentAssignee,
      'current_assignee_name': currentAssigneeName,
      'status': status,
      'manufacturer_name': manufacturerName,
      'certificate_no': certificateNo,
      'certificate_date': certificateDate,
      'material_id': materialId,
      'material_name': materialName,
      'material_specification': materialSpecification,
      'material_description': materialDescription,
      'material_unique_id': materialUniqueId,
      'supplier_qc_report_no': supplierQcReportNo,
      'supplier_qc_report_date': supplierQcReportDate,
      'details_of_inspection': detailsOfInspection,
      'total_qty': totalQty,
      'total_qty_txt': totalQtyTxt,
      'min_qty': minQty,
      'max_qty': maxQty,
      'accepted_qty': acceptedQty,
      'accepted_qty_txt': acceptedQtyTxt,
      'rejected_qty': rejectedQty,
      'rejected_qty_txt': rejectedQtyTxt,
      'rejection_reason': rejectionReason,
      'visual_test_result': visualTestResult,
      'criteria_test_result': criteriaTestResult,
      'stc_min_limit': stcMinLimit,
      'stc_min_limit_txt': stcMinLimitTxt,
      'stc_max_limit': stcMaxLimit,
      'stc_max_limit_txt': stcMaxLimitTxt,
      'stc_doc_reference': stcDocReference,
      'inspection_min_limit': inspectionMinLimit,
      'inspection_min_limit_txt': inspectionMinLimitTxt,
      'inspection_max_limit': inspectionMaxLimit,
      'inspection_max_limit_txt': inspectionMaxLimitTxt,
      'inspection_actual_value': inspectionActualValue,
      'inspection_actual_value_txt': inspectionActualValueTxt,
      'inspection_doc_reference': inspectionDocReference,
      'process_compatibility_test': processCompatibilityTest,
      'other_required_tests': otherRequiredTests,
      'store_team_name': storeTeamName,
      'store_team_sign': storeTeamSign,
      'store_team_sign_date': storeTeamSignDate,
      'qc_team_name': qcTeamName,
      'qc_team_sign': qcTeamSign,
      'qc_team_sign_date': qcTeamSignDate,
      'project_incharge_name': projectInchargeName,
      'project_incharge_sign': projectInchargeSign,
      'project_incharge_sign_date': projectInchargeSignDate,
      'extra_data': extraData,
      'material_images': materialImages.map((image) => image.toJson()).toList(),
      'attachments':
          attachments.map((attachment) => attachment.toJson()).toList(),
      'actions': actions.map((action) => action.toJson()).toList(),
    };
  }
}

// Material Image Model
class MaterialImage {
  final int id;
  final String image;
  final String caption;
  final String createdAt;

  MaterialImage({
    required this.id,
    required this.image,
    required this.caption,
    required this.createdAt,
  });

  factory MaterialImage.fromJson(Map<String, dynamic> json) {
    return MaterialImage(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
      caption: json['caption'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'caption': caption,
      'created_at': createdAt,
    };
  }
}

// Attachment Model
class Attachment {
  final int id;
  final String file;
  final String name;
  final String description;
  final String createdAt;

  Attachment({
    required this.id,
    required this.file,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? 0,
      file: json['file'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file': file,
      'name': name,
      'description': description,
      'created_at': createdAt,
    };
  }
}

// MIR Action Model
class MirAction {
  final int id;
  final String action;
  final int fromUser;
  final String fromUserName;
  final int toUser;
  final String toUserName;
  final String previousStatus;
  final String newStatus;
  final String comment;
  final String createdAt;

  MirAction({
    required this.id,
    required this.action,
    required this.fromUser,
    required this.fromUserName,
    required this.toUser,
    required this.toUserName,
    required this.previousStatus,
    required this.newStatus,
    required this.comment,
    required this.createdAt,
  });

  factory MirAction.fromJson(Map<String, dynamic> json) {
    return MirAction(
      id: json['id'] ?? 0,
      action: json['action'] ?? '',
      fromUser: json['from_user'] ?? 0,
      fromUserName: json['from_user_name'] ?? '',
      toUser: json['to_user'] ?? 0,
      toUserName: json['to_user_name'] ?? '',
      previousStatus: json['previous_status'] ?? '',
      newStatus: json['new_status'] ?? '',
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
      'comment': comment,
      'created_at': createdAt,
    };
  }
}
