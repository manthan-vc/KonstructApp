class ManualFloorModel {
  int? id;
  String? name;
  int? building;

  ManualFloorModel({this.id, this.name, this.building});

  ManualFloorModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    building = json['building'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['building'] = building;
    return data;
  }
}
