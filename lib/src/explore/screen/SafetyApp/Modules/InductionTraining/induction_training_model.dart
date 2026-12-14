class InductionTrainingModel {
  final String id;
  final String name;
  final String role;
  final DateTime scheduledTime;
  final String date;
  final String? profileImage;
  final String status;

  InductionTrainingModel({
    required this.id,
    required this.name,
    required this.role,
    required this.scheduledTime,
    required this.date,
    this.profileImage,
    this.status = 'Scheduled',
  });

  factory InductionTrainingModel.fromJson(Map<String, dynamic> json) {
    return InductionTrainingModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      scheduledTime: DateTime.parse(json['scheduledTime']),
      date: json['date'] ?? '',
      profileImage: json['profileImage'],
      status: json['status'] ?? 'Scheduled',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'scheduledTime': scheduledTime.toIso8601String(),
      'date': date,
      'profileImage': profileImage,
      'status': status,
    };
  }

  String get formattedTime {
    final hour = scheduledTime.hour > 12
        ? scheduledTime.hour - 12
        : scheduledTime.hour == 0
            ? 12
            : scheduledTime.hour;
    final minute = scheduledTime.minute.toString().padLeft(2, '0');
    final period = scheduledTime.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  InductionTrainingModel copyWith({
    String? id,
    String? name,
    String? role,
    DateTime? scheduledTime,
    String? date,
    String? profileImage,
    String? status,
  }) {
    return InductionTrainingModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      date: date ?? this.date,
      profileImage: profileImage ?? this.profileImage,
      status: status ?? this.status,
    );
  }
}
