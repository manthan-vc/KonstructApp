class ManualTowerModel {
  int? buildingId;
  String? buildingName;

  ManualTowerModel({this.buildingId, this.buildingName});

  ManualTowerModel.fromJson(Map<String, dynamic> json) {
    buildingId = json['building_id'] ?? json['id'];
    buildingName = json['building_name'] ?? json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['building_id'] = buildingId;
    data['building_name'] = buildingName;
    return data;
  }
}
