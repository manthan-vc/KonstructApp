import 'check_list_model_csm.dart';

String? _normalizeMediaUrl(String? url) {
  if (url == null) return null;
  // Insert '/checklists' before '/media' if missing
  if (url.contains('/media/') && !url.contains('/checklists/media/')) {
    return url.replaceFirst('/media/', '/checklists/media/');
  }
  return url;
}

List<String>? _normalizeMediaList(dynamic list) {
  if (list == null) return null;
  try {
    final asList = List<String>.from(list.map((e) => e.toString()));
    return asList.map((e) => _normalizeMediaUrl(e) ?? e).toList();
  } catch (_) {
    return null;
  }
}

class Submissions {
  int? id;
  ChecklistItem? checklistItem;
  dynamic makerMedia;
  dynamic reviewerPhoto;
  dynamic inspectorPhoto;
  // Media multi from server
  List<String>? sendMakerMediaMulti;
  List<String>? sendSupervisorMediaMulti;
  List<String>? sendCheckerMediaMulti;
  int? attempts;
  String? status;
  dynamic makerId;
  dynamic makerRemarks;
  dynamic makerAt;

  dynamic supervisorId;
  dynamic supervisorRemarks;
  dynamic supervisedAt;
  int? checkerId;
  String? checkedAt;
  String? checkerRemarks;
  dynamic remarks;
  String? createdAt;

  Submissions(
      {this.id,
        this.checklistItem,
        this.makerMedia,
        this.reviewerPhoto,
        this.inspectorPhoto,
        this.sendMakerMediaMulti,
        this.sendSupervisorMediaMulti,
        this.sendCheckerMediaMulti,
        this.attempts,
        this.status,
        this.makerId,
        this.makerRemarks,
        this.makerAt,
        this.supervisorId,
        this.supervisorRemarks,
        this.supervisedAt,
        this.checkerId,
        this.checkedAt,
        this.checkerRemarks,
        this.remarks,
        this.createdAt});

  Submissions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistItem = json['checklist_item'] != null
        ? ChecklistItem.fromJson(json['checklist_item'])
        : null;
    makerMedia = _normalizeMediaUrl(json['maker_media']);
    reviewerPhoto = _normalizeMediaUrl(json['reviewer_photo']);
    inspectorPhoto = _normalizeMediaUrl(json['inspector_photo']);
    // Normalize media-multi lists (keys based on API response)
    sendMakerMediaMulti = _normalizeMediaList(json['send_maker_media_multi']);
    sendSupervisorMediaMulti = _normalizeMediaList(json['send_supervisor_media_multi']);
    sendCheckerMediaMulti = _normalizeMediaList(json['send_checker_media_multi']);

    attempts = json['attempts'];
    status = json['status'];
    makerId = json['maker_id'];
    makerRemarks = json['maker_remarks'];
    makerAt = json['maker_at'];
    supervisorId = json['supervisor_id'];
    supervisorRemarks = json['supervisor_remarks'];
    supervisedAt = json['supervised_at'];
    checkerId = json['checker_id'];
    checkedAt = json['checked_at'];
    checkerRemarks = json['checker_remarks'];
    remarks = json['remarks'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (checklistItem != null) {
      data['checklist_item'] = checklistItem!.toJson();
    }
    data['maker_media'] = makerMedia;
    data['reviewer_photo'] = reviewerPhoto;
    data['inspector_photo'] = inspectorPhoto;
    if (sendMakerMediaMulti != null) data['send_maker_media_multi'] = sendMakerMediaMulti;
    if (sendSupervisorMediaMulti != null) data['send_supervisor_media_multi'] = sendSupervisorMediaMulti;
    if (sendCheckerMediaMulti != null) data['send_checker_media_multi'] = sendCheckerMediaMulti;

    data['attempts'] = attempts;
    data['status'] = status;
    data['maker_id'] = makerId;
    data['maker_remarks'] = makerRemarks;
    data['maker_at'] = makerAt;
    data['supervisor_id'] = supervisorId;
    data['supervisor_remarks'] = supervisorRemarks;
    data['supervised_at'] = supervisedAt;
    data['checker_id'] = checkerId;
    data['checked_at'] = checkedAt;
    data['checker_remarks'] = checkerRemarks;
    data['remarks'] = remarks;
    data['created_at'] = createdAt;
    return data;
  }
}

class ChecklistItem {
  int? id;
  List<Options>? options;
  int? roomId;
  String? title;
  String? description;
  String? status;
  bool? ignoreNow;
  bool? photoRequired;
  int? checklist;

  ChecklistItem(
      {this.id,
        this.options,
        this.roomId,
        this.title,
        this.description,
        this.status,
        this.ignoreNow,
        this.photoRequired,
        this.checklist});

  ChecklistItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['options'] != null) {
      options = <Options>[];
      json['options'].forEach((v) {
        options!.add(Options.fromJson(v));
      });
    }
    roomId = json['room_id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    ignoreNow = json['ignore_now'];
    photoRequired = json['photo_required'];
    checklist = json['checklist'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    if (options != null) {
      data['options'] = options!.map((v) => v.toJson()).toList();
    }
    data['room_id'] = roomId;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['ignore_now'] = ignoreNow;
    data['photo_required'] = photoRequired;
    data['checklist'] = checklist;
    return data;
  }
}