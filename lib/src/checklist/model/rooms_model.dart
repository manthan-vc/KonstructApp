class RoomsModel {
  int? id;
  String? rooms;
  int? project;

  RoomsModel({this.id, this.rooms, this.project});

  RoomsModel.fromJson(Map<String, dynamic> json) {
    // Safely parse id to handle both int and String
    if (json['id'] != null) {
      if (json['id'] is int) {
        id = json['id'];
      } else if (json['id'] is String) {
        id = int.tryParse(json['id']);
      } else {
        id = null;
      }
    }

    rooms = json['rooms'];

    // Safely parse project
    if (json['Project'] != null) {
      if (json['Project'] is int) {
        project = json['Project'];
      } else if (json['Project'] is String) {
        project = int.tryParse(json['Project']);
      } else {
        project = null;
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rooms'] = rooms;
    data['Project'] = project;
    return data;
  }
}
