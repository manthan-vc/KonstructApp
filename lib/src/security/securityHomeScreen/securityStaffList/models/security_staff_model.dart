class SecurityStaffResponse {
  final int count;
  final List<SecurityStaff> results;

  SecurityStaffResponse({
    required this.count,
    required this.results,
  });

  factory SecurityStaffResponse.fromJson(Map<String, dynamic> json) {
    return SecurityStaffResponse(
      count: json['count'] ?? 0,
      results: (json['results'] as List?)
              ?.map((item) => SecurityStaff.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class SecurityStaff {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String photo;
  final List<String> roles;

  SecurityStaff({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.photo,
    required this.roles,
  });

  factory SecurityStaff.fromJson(Map<String, dynamic> json) {
    return SecurityStaff(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      photo: json['photo'] ?? '',
      roles: (json['roles'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  String get fullName => '$firstName $lastName'.trim();
}
