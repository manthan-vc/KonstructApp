class ObservationDetailModel {
  final int id;
  final String observationName;
  final ObservationHeader header;
  final int itemCount;
  final String overallStatus;
  final List<ObservationItemModel> items;

  ObservationDetailModel({
    required this.id,
    required this.observationName,
    required this.header,
    required this.itemCount,
    required this.overallStatus,
    required this.items,
  });

  factory ObservationDetailModel.fromJson(Map<String, dynamic> json) {
    final header = ObservationHeader.fromJson(json);
    final List<ObservationItemModel> parsedItems = [];

    if (json.containsKey('items') && json['items'] is List) {
      final itemsList = json['items'] as List;
      for (final it in itemsList) {
        if (it is Map<String, dynamic>) {
          parsedItems.add(ObservationItemModel.fromItemJson(it, header));
        }
      }
    } else if (json.containsKey('id')) {
      // Top level is a single item
      parsedItems.add(ObservationItemModel.fromItemJson(json, header));
    }

    final idVal = json['id'] is int
        ? json['id'] as int
        : int.tryParse(json['id']?.toString() ?? '0') ?? 0;

    final obsName = json['observation_name']?.toString() ??
        json['checklist_name']?.toString() ??
        json['name']?.toString() ??
        header.checklistName;

    final countVal = json['item_count'] is int
        ? json['item_count'] as int
        : (json['item_count'] != null
            ? int.tryParse(json['item_count'].toString()) ?? parsedItems.length
            : parsedItems.length);

    final statusVal = json['overall_status']?.toString() ??
        json['status']?.toString() ??
        (parsedItems.isNotEmpty ? parsedItems.first.status : 'pending');

    return ObservationDetailModel(
      id: idVal,
      observationName: obsName,
      header: header,
      itemCount: countVal,
      overallStatus: statusVal,
      items: parsedItems,
    );
  }
}

class ObservationItemModel {
  final int id;
  final int observation;
  final ObservationHeader observationHeader;
  final String? gapType;
  final String? gapTypeName;
  final String? observationRemark;
  final String? actionTaken;
  final String status;
  final String createdAt;
  final String updatedAt;
  final int? currentActorId;
  final String? currentActorName;
  final String? currentActorRoleName;
  final List<ObservationAttachment> attachments;
  final List<ObservationAssignment> assignments;
  final List<ObservationActionLog> actionLogs;
  final List<ObservationStatusHistory> statusHistory;

  ObservationItemModel({
    required this.id,
    required this.observation,
    required this.observationHeader,
    this.gapType,
    this.gapTypeName,
    this.observationRemark,
    this.actionTaken,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.currentActorId,
    this.currentActorName,
    this.currentActorRoleName,
    required this.attachments,
    required this.assignments,
    required this.actionLogs,
    required this.statusHistory,
  });

  factory ObservationItemModel.fromItemJson(
      Map<String, dynamic> itemJson, ObservationHeader header) {
    final rawAttachments = itemJson['attachments'] ??
        itemJson['photos'] ??
        itemJson['images'] ??
        itemJson['item_attachments'];

    final rawAssignments = itemJson['assignments'] ??
        itemJson['assigned_users'] ??
        itemJson['assigned_to_users'];

    final rawActionLogs = itemJson['action_logs'] ?? itemJson['logs'];
    final rawStatusHistory = itemJson['status_history'] ?? itemJson['history'];

    final itemId = itemJson['id'] is int
        ? itemJson['id'] as int
        : int.tryParse(itemJson['id']?.toString() ?? '0') ?? 0;

    final obsId = itemJson['observation'] is int
        ? itemJson['observation'] as int
        : int.tryParse(itemJson['observation']?.toString() ?? '0') ?? header.id;

    return ObservationItemModel(
      id: itemId,
      observation: obsId,
      observationHeader: header,
      gapType: itemJson['gap_type']?.toString(),
      gapTypeName: itemJson['gap_type_name']?.toString() ??
          itemJson['gap_type_title']?.toString() ??
          itemJson['gap_type']?.toString(),
      observationRemark: itemJson['observation_remark']?.toString() ??
          itemJson['description']?.toString() ??
          itemJson['remark']?.toString() ??
          itemJson['observation_name']?.toString(),
      actionTaken: itemJson['action_taken']?.toString(),
      status: itemJson['status']?.toString() ?? 'OPEN',
      createdAt: itemJson['created_at']?.toString() ?? '',
      updatedAt: itemJson['updated_at']?.toString() ?? '',
      currentActorId: itemJson['current_actor_id'] is int
          ? itemJson['current_actor_id'] as int
          : int.tryParse(itemJson['current_actor_id']?.toString() ?? ''),
      currentActorName: itemJson['current_actor_name']?.toString() ??
          itemJson['assigned_to_name']?.toString() ??
          itemJson['assignee_name']?.toString() ??
          itemJson['assigned_to']?.toString(),
      currentActorRoleName: itemJson['current_actor_role_name']?.toString() ??
          itemJson['assigned_to_role_name']?.toString() ??
          itemJson['assignee_role_name']?.toString(),
      attachments: (rawAttachments is List)
          ? rawAttachments
              .whereType<Map<String, dynamic>>()
              .map((e) => ObservationAttachment.fromJson(e))
              .toList()
          : [],
      assignments: (rawAssignments is List)
          ? rawAssignments
              .whereType<Map<String, dynamic>>()
              .map((e) => ObservationAssignment.fromJson(e))
              .toList()
          : [],
      actionLogs: (rawActionLogs is List)
          ? rawActionLogs
              .whereType<Map<String, dynamic>>()
              .map((e) => ObservationActionLog.fromJson(e))
              .toList()
          : [],
      statusHistory: (rawStatusHistory is List)
          ? rawStatusHistory
              .whereType<Map<String, dynamic>>()
              .map((e) => ObservationStatusHistory.fromJson(e))
              .toList()
          : [],
    );
  }

  factory ObservationItemModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> itemJson = json;
    if (json.containsKey('items') &&
        json['items'] is List &&
        (json['items'] as List).isNotEmpty) {
      final firstItem = (json['items'] as List).first;
      if (firstItem is Map<String, dynamic>) {
        itemJson = firstItem;
      }
    }

    final headerJson = (json['observation_header'] is Map<String, dynamic>)
        ? json['observation_header'] as Map<String, dynamic>
        : json;

    final header = ObservationHeader.fromJson(headerJson);
    return ObservationItemModel.fromItemJson(itemJson, header);
  }

  static List<ObservationItemModel> parseItemsList(Map<String, dynamic> json) {
    final detail = ObservationDetailModel.fromJson(json);
    return detail.items;
  }
}

class ObservationHeader {
  final int id;
  final String checklistName;
  final int? project;
  final String? projectName;
  final int? phase;
  final String? phaseName;
  final int? stage;
  final String? stageName;
  final int? category;
  final String? categoryName;
  final int? subCategory;
  final String? subCategoryName;
  final int? tower;
  final String? towerName;
  final int? floor;
  final String? floorName;
  final String? customLocation;
  final int? createdById;
  final String? createdByName;
  final String? createdByRoleName;
  final String? createdAt;
  final int? itemCount;
  final String? overallStatus;

  ObservationHeader({
    required this.id,
    required this.checklistName,
    this.project,
    this.projectName,
    this.phase,
    this.phaseName,
    this.stage,
    this.stageName,
    this.category,
    this.categoryName,
    this.subCategory,
    this.subCategoryName,
    this.tower,
    this.towerName,
    this.floor,
    this.floorName,
    this.customLocation,
    this.createdById,
    this.createdByName,
    this.createdByRoleName,
    this.createdAt,
    this.itemCount,
    this.overallStatus,
  });

  factory ObservationHeader.fromJson(Map<String, dynamic> json) {
    return ObservationHeader(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      checklistName: json['checklist_name']?.toString() ??
          json['observation_name']?.toString() ??
          json['name']?.toString() ??
          '',
      project: json['project'] is int
          ? json['project'] as int
          : int.tryParse(json['project']?.toString() ?? ''),
      projectName: json['project_name']?.toString(),
      phase: json['phase'] is int
          ? json['phase'] as int
          : int.tryParse(json['phase']?.toString() ?? ''),
      phaseName: json['phase_name']?.toString(),
      stage: json['stage'] is int
          ? json['stage'] as int
          : int.tryParse(json['stage']?.toString() ?? ''),
      stageName: json['stage_name']?.toString(),
      category: json['category'] is int
          ? json['category'] as int
          : int.tryParse(json['category']?.toString() ?? ''),
      categoryName: json['category_name']?.toString(),
      subCategory: json['sub_category'] is int
          ? json['sub_category'] as int
          : int.tryParse(json['sub_category']?.toString() ?? ''),
      subCategoryName: json['sub_category_name']?.toString(),
      tower: json['tower'] is int
          ? json['tower'] as int
          : int.tryParse(json['tower']?.toString() ?? ''),
      towerName: json['tower_name']?.toString(),
      floor: json['floor'] is int
          ? json['floor'] as int
          : int.tryParse(json['floor']?.toString() ?? ''),
      floorName: json['floor_name']?.toString(),
      customLocation: json['custom_location']?.toString() ??
          json['location_text']?.toString() ??
          json['location']?.toString(),
      createdById: json['created_by_id'] is int
          ? json['created_by_id'] as int
          : int.tryParse(json['created_by_id']?.toString() ??
              json['created_by']?.toString() ??
              ''),
      createdByName: json['created_by_name']?.toString() ??
          json['created_by_username']?.toString(),
      createdByRoleName: json['created_by_role_name']?.toString() ??
          json['created_by_role']?.toString(),
      createdAt: json['created_at']?.toString(),
      itemCount: json['item_count'] is int
          ? json['item_count'] as int
          : int.tryParse(json['item_count']?.toString() ?? ''),
      overallStatus:
          json['overall_status']?.toString() ?? json['status']?.toString(),
    );
  }
}

class ObservationAttachment {
  final int id;
  final int observationItem;
  final String file;
  final String type;
  final int? uploadedById;
  final String? uploadedByName;
  final String? uploadedAt;

  ObservationAttachment({
    required this.id,
    required this.observationItem,
    required this.file,
    required this.type,
    this.uploadedById,
    this.uploadedByName,
    this.uploadedAt,
  });

  factory ObservationAttachment.fromJson(Map<String, dynamic> json) {
    final rawFile = json['file']?.toString() ??
        json['image']?.toString() ??
        json['url']?.toString() ??
        json['photo']?.toString() ??
        json['attachment']?.toString() ??
        json['file_url']?.toString() ??
        json['image_url']?.toString() ??
        '';

    return ObservationAttachment(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      observationItem: json['observation_item'] is int
          ? json['observation_item'] as int
          : int.tryParse(json['observation_item']?.toString() ?? '0') ?? 0,
      file: rawFile,
      type: json['type']?.toString() ??
          json['attachment_type']?.toString() ??
          'observation',
      uploadedById: json['uploaded_by_id'] is int
          ? json['uploaded_by_id'] as int
          : int.tryParse(json['uploaded_by_id']?.toString() ?? ''),
      uploadedByName: json['uploaded_by_name']?.toString() ??
          json['uploaded_by']?.toString() ??
          json['user_name']?.toString() ??
          json['created_by_name']?.toString(),
      uploadedAt:
          json['uploaded_at']?.toString() ?? json['created_at']?.toString(),
    );
  }
}

class ObservationAssignment {
  final int id;
  final int observationItem;
  final int? userId;
  final String? userName;
  final String? roleName;
  final int? assignedById;
  final String? assignedByName;
  final String? assignedAt;
  final bool isActive;
  final bool isSkipped;
  final String? skippedAt;

  ObservationAssignment({
    required this.id,
    required this.observationItem,
    this.userId,
    this.userName,
    this.roleName,
    this.assignedById,
    this.assignedByName,
    this.assignedAt,
    required this.isActive,
    required this.isSkipped,
    this.skippedAt,
  });

  factory ObservationAssignment.fromJson(Map<String, dynamic> json) {
    return ObservationAssignment(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      observationItem: json['observation_item'] is int
          ? json['observation_item'] as int
          : int.tryParse(json['observation_item']?.toString() ?? '0') ?? 0,
      userId: json['user_id'] is int
          ? json['user_id'] as int
          : int.tryParse(json['user_id']?.toString() ?? ''),
      userName: json['user_name']?.toString() ?? json['name']?.toString(),
      roleName: json['role_name']?.toString() ?? json['role']?.toString(),
      assignedById: json['assigned_by_id'] is int
          ? json['assigned_by_id'] as int
          : int.tryParse(json['assigned_by_id']?.toString() ?? ''),
      assignedByName: json['assigned_by_name']?.toString(),
      assignedAt:
          json['assigned_at']?.toString() ?? json['created_at']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      isSkipped: json['is_skipped'] == true || json['is_skipped'] == 1,
      skippedAt: json['skipped_at']?.toString(),
    );
  }
}

class ObservationActionLog {
  final int id;
  final int observationItem;
  final String action;
  final int? performedById;
  final String? performedByName;
  final String? performedByRoleName;
  final String? remark;
  final String? createdAt;

  ObservationActionLog({
    required this.id,
    required this.observationItem,
    required this.action,
    this.performedById,
    this.performedByName,
    this.performedByRoleName,
    this.remark,
    this.createdAt,
  });

  factory ObservationActionLog.fromJson(Map<String, dynamic> json) {
    return ObservationActionLog(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      observationItem: json['observation_item'] is int
          ? json['observation_item'] as int
          : int.tryParse(json['observation_item']?.toString() ?? '0') ?? 0,
      action: json['action']?.toString() ?? '',
      performedById: json['performed_by_id'] is int
          ? json['performed_by_id'] as int
          : int.tryParse(json['performed_by_id']?.toString() ?? ''),
      performedByName: json['performed_by_name']?.toString() ??
          json['performed_by']?.toString() ??
          json['user_name']?.toString(),
      performedByRoleName: json['performed_by_role_name']?.toString() ??
          json['performed_by_role']?.toString() ??
          json['role_name']?.toString(),
      remark: json['remark']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

class ObservationStatusHistory {
  final int id;
  final int observationItem;
  final String? fromStatus;
  final String? toStatus;
  final int? changedById;
  final String? changedByName;
  final String? changedByRoleName;
  final String? remark;
  final String? createdAt;

  ObservationStatusHistory({
    required this.id,
    required this.observationItem,
    this.fromStatus,
    this.toStatus,
    this.changedById,
    this.changedByName,
    this.changedByRoleName,
    this.remark,
    this.createdAt,
  });

  factory ObservationStatusHistory.fromJson(Map<String, dynamic> json) {
    return ObservationStatusHistory(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      observationItem: json['observation_item'] is int
          ? json['observation_item'] as int
          : int.tryParse(json['observation_item']?.toString() ?? '0') ?? 0,
      fromStatus: json['from_status']?.toString(),
      toStatus: json['to_status']?.toString(),
      changedById: json['changed_by_id'] is int
          ? json['changed_by_id'] as int
          : int.tryParse(json['changed_by_id']?.toString() ?? ''),
      changedByName: json['changed_by_name']?.toString() ??
          json['changed_by']?.toString() ??
          json['user_name']?.toString(),
      changedByRoleName: json['changed_by_role_name']?.toString() ??
          json['changed_by_role']?.toString(),
      remark: json['remark']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
