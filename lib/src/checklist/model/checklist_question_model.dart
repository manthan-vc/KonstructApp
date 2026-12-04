class ChecklistQuestionModel {
  int? id;
  List<Options>? options;
  int? roomId;
  String? title;
  String? description;
  String? status;
  bool? ignoreNow;
  bool? photoRequired;
  int? checklist;

  ChecklistQuestionModel(
      {this.id,
        this.options,
        this.roomId,
        this.title,
        this.description,
        this.status,
        this.ignoreNow,
        this.photoRequired,
        this.checklist});

  ChecklistQuestionModel.fromJson(Map<String, dynamic> json) {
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

class Options {
  int? id;
  String? name;
  String? choice;
  int? checklistItem;

  Options({this.id, this.name, this.choice, this.checklistItem});

  Options.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    choice = json['choice'];
    checklistItem = json['checklist_item'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['choice'] = choice;
    data['checklist_item'] = checklistItem;
    return data;
  }
}
