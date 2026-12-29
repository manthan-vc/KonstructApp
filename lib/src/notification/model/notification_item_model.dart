// Dart imports:
import 'dart:convert';

class NotificationItemModel {
  final dynamic id;
  final String title;
  final String message;
  final String notificationType;
  final bool isRead;
  final String? createdAt;
  final Map<String, dynamic>? data;

  NotificationItemModel({
    this.id,
    this.title = '',
    this.message = '',
    this.notificationType = '',
    this.isRead = false,
    this.createdAt,
    this.data,
  });

  factory NotificationItemModel.fromJson(Map<String, dynamic> json) {
    // Extract title from potential key variants
    String extractedTitle = json['title'] ??
        json['notification_title'] ??
        json['subject'] ??
        json['header'] ??
        '';

    // Extract message/body from potential key variants
    String extractedMessage = json['message'] ??
        json['body'] ??
        json['description'] ??
        json['content'] ??
        json['text'] ??
        '';

    // Extract type
    String extractedType = json['notification_type'] ??
        json['type'] ??
        json['action_type'] ??
        json['category'] ??
        'GENERAL';

    // If title was empty but type is present, provide a sensible title
    if (extractedTitle.isEmpty &&
        extractedType.isNotEmpty &&
        extractedType != 'GENERAL') {
      extractedTitle = extractedType.replaceAll('_', ' ').toLowerCase();
      extractedTitle = extractedTitle.isNotEmpty
          ? '${extractedTitle[0].toUpperCase()}${extractedTitle.substring(1)}'
          : '';
    }

    // Extract isRead boolean
    bool extractedIsRead = json['is_read'] ??
        json['read'] ??
        json['is_seen'] ??
        json['seen'] ??
        false;

    // Extract timestamp
    String? extractedCreatedAt = json['created_at'] ??
        json['timestamp'] ??
        json['created_date'] ??
        json['date'] ??
        json['created'];

    // Extract nested data payload if available
    Map<String, dynamic>? extractedData;
    if (json['data'] is Map<String, dynamic>) {
      extractedData = Map<String, dynamic>.from(json['data']);
    } else if (json['data'] is String) {
      try {
        final decoded = jsonDecode(json['data']);
        if (decoded is Map) extractedData = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    } else if (json['payload'] is Map<String, dynamic>) {
      extractedData = Map<String, dynamic>.from(json['payload']);
    } else if (json['payload'] is String) {
      try {
        final decoded = jsonDecode(json['payload']);
        if (decoded is Map) extractedData = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    } else if (json['meta'] is Map<String, dynamic>) {
      extractedData = Map<String, dynamic>.from(json['meta']);
    }

    // Fallback: Populate data map from top-level fields so deep linking always works
    extractedData ??= <String, dynamic>{};
    extractedData['module'] ??= json['module'] ?? extractedType;

    final dynamic specificEntityId = json['form_id'] ??
        json['formId'] ??
        json['manual_checklist_id'] ??
        json['manualChecklistId'] ??
        json['checklist_id'] ??
        json['checklistId'] ??
        json['permit_id'] ??
        json['permitId'] ??
        json['observation_id'] ??
        json['observationId'] ??
        json['item_id'] ??
        json['itemId'] ??
        json['ncr_id'] ??
        json['ncrId'] ??
        json['record_id'] ??
        json['target_id'];

    if (json['form_id'] != null) extractedData['form_id'] = json['form_id'];
    if (json['formId'] != null) extractedData['formId'] = json['formId'];
    if (json['manual_checklist_id'] != null) {
      extractedData['manual_checklist_id'] = json['manual_checklist_id'];
    }
    if (json['manualChecklistId'] != null) {
      extractedData['manualChecklistId'] = json['manualChecklistId'];
    }
    if (json['checklist_id'] != null)
      extractedData['checklist_id'] = json['checklist_id'];
    if (json['checklistId'] != null)
      extractedData['checklistId'] = json['checklistId'];
    if (json['permit_id'] != null)
      extractedData['permit_id'] = json['permit_id'];
    if (json['permitId'] != null) extractedData['permitId'] = json['permitId'];
    if (json['observation_id'] != null)
      extractedData['observation_id'] = json['observation_id'];
    if (json['observationId'] != null)
      extractedData['observationId'] = json['observationId'];
    if (json['ncr_id'] != null) extractedData['ncr_id'] = json['ncr_id'];
    if (json['ncrId'] != null) extractedData['ncrId'] = json['ncrId'];

    extractedData['notification_id'] ??=
        json['id'] ?? json['notification_id'] ?? json['pk'];
    extractedData['id'] ??= specificEntityId ?? json['id'] ?? json['pk'];

    return NotificationItemModel(
      id: json['id'] ?? json['notification_id'] ?? json['pk'],
      title: extractedTitle,
      message: extractedMessage,
      notificationType: extractedType,
      isRead: extractedIsRead,
      createdAt: extractedCreatedAt,
      data: extractedData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'notification_type': notificationType,
      'is_read': isRead,
      'created_at': createdAt,
      'data': data,
    };
  }

  NotificationItemModel copyWith({
    dynamic id,
    String? title,
    String? message,
    String? notificationType,
    bool? isRead,
    String? createdAt,
    Map<String, dynamic>? data,
  }) {
    return NotificationItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      notificationType: notificationType ?? this.notificationType,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      data: data ?? this.data,
    );
  }
}
