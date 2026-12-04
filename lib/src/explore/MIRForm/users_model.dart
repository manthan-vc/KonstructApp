class UserModel {
  int? id;
  String? username;
  String? firstName;
  String? lastName;
  String? email;
  String? displayName;
  List<String>? roles;
  String? role;

  UserModel(
      {this.id,
        this.username,
        this.firstName,
        this.lastName,
        this.email,
        this.displayName,
        this.roles,
        this.role});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    username = json['username'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    displayName = json['display_name'];
    roles = json['roles'].cast<String>();
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['username'] = username;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['display_name'] = displayName;
    data['roles'] = roles;
    data['role'] = role;
    return data;
  }
}
