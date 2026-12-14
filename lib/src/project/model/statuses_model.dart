class ChecklistStatusResponse {
  final int projectId;
  final String role;
  final List<String> allowedItemStatuses;
  final List<FlatChecklistStatus> results;

  ChecklistStatusResponse({
    required this.projectId,
    required this.role,
    required this.allowedItemStatuses,
    required this.results,
  });

  factory ChecklistStatusResponse.fromJson(Map<String, dynamic> json) {
    return ChecklistStatusResponse(
      projectId: json['project_id'],
      role: json['role'],
      allowedItemStatuses:
          List<String>.from(json['allowed_item_statuses'] ?? []),
      results: (json['results'] as List<dynamic>)
          .map((e) => FlatChecklistStatus.fromJson(e))
          .toList(),
    );
  }
}

class FlatChecklistStatus {
  final int projectId;
  final int flatId;
  final int stageId;
  final int totalItems;
  final int startedItems;
  final bool startedForRole;
  final List<ChecklistItem> checklists;

  FlatChecklistStatus({
    required this.projectId,
    required this.flatId,
    required this.stageId,
    required this.totalItems,
    required this.startedItems,
    required this.checklists,
    required this.startedForRole,
  });

  factory FlatChecklistStatus.fromJson(Map<String, dynamic> json) {
    return FlatChecklistStatus(
      projectId: json['project_id'],
      flatId: json['flat_id'],
      stageId: json['stage_id'],
      totalItems: json['total_items'],
      startedItems: json['started_items'],
      startedForRole: json['started_for_role'] ?? false,
      checklists: (json['checklists'] as List<dynamic>)
          .map((e) => ChecklistItem.fromJson(e))
          .toList(),
    );
  }
}

class ChecklistItem {
  final int id;
  final String name;
  final String status;
  final int totalItems;
  final int startedItems;

  ChecklistItem({
    required this.id,
    required this.name,
    required this.status,
    required this.totalItems,
    required this.startedItems,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'],
      name: json['name'],
      status: json['status'],
      totalItems: json['total_items'],
      startedItems: json['started_items'],
    );
  }
}
