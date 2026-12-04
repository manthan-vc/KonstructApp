class AssignUserRoleModel {
  int? userId;
  String? firstName;
  String? lastName;
  String? role;

  AssignUserRoleModel({
    this.userId,
    this.firstName,
    this.lastName,
    this.role,
  });

  String get displayName {
    return "${firstName ?? ""} ${lastName ?? ""} - ${role ?? ""}";
  }
}
