class ChecklistRoomModel {
  int? id;
  String? rooms;
  int? project;

  ChecklistRoomModel({this.id, this.rooms, this.project});

  ChecklistRoomModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rooms = json['rooms'];
    project = json['Project'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rooms'] = rooms;
    data['Project'] = project;
    return data;
  }
}
