class AssignUserModel {
  int? userId;
  String? username;
  String? firstName;
  String? lastName;
  int? projectId;
  int? buildingId;
  List<String>? roles;

  AssignUserModel(
      {this.userId,
        this.username,
        this.firstName,
        this.lastName,
        this.projectId,
        this.buildingId,
        this.roles});

  AssignUserModel.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    username = json['username'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    projectId = json['project_id'];
    buildingId = json['building_id'];
    roles = json['roles'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['username'] = username;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['project_id'] = projectId;
    data['building_id'] = buildingId;
    data['roles'] = roles;
    return data;
  }
}
