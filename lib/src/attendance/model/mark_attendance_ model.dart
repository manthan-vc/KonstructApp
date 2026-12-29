class MarkAttendanceModel {
  final String action;
  final int? attendanceId;
  final String? checkInAt;
  final String? checkOutAt;
  final double distance;

  MarkAttendanceModel({
    required this.action,
    this.attendanceId,
    this.checkInAt,
    this.checkOutAt,
    required this.distance,
  });

  // Factory constructor for creating a new instance from a JSON map
  factory MarkAttendanceModel.fromJson(Map<String, dynamic> json) {
    return MarkAttendanceModel(
      action: json['action'] as String,
      attendanceId: json['attendance_id'] as int?,
      checkInAt: json['check_in_at'] as String?,
      checkOutAt: json['check_out_at'] as String?,
      distance: (json['distance'] as num).toDouble(),
    );
  }

  // Method for converting the instance to a JSON map
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'action': action,
      'distance': distance,
    };

    // Add optional fields only if they're not null
    if (attendanceId != null) {
      data['attendance_id'] = attendanceId;
    }
    if (checkInAt != null) {
      data['check_in_at'] = checkInAt;
    }
    if (checkOutAt != null) {
      data['check_out_at'] = checkOutAt;
    }

    return data;
  }

  // Factory constructor for creating a check-in instance
  factory MarkAttendanceModel.checkIn({
    required String checkInAt,
    required double distance,
  }) {
    return MarkAttendanceModel(
      action: 'IN',
      checkInAt: checkInAt,
      distance: distance,
    );
  }

  // Factory constructor for creating a check-out instance
  factory MarkAttendanceModel.checkOut({
    required int attendanceId,
    required String checkOutAt,
    required double distance,
  }) {
    return MarkAttendanceModel(
      action: 'OUT',
      attendanceId: attendanceId,
      checkOutAt: checkOutAt,
      distance: distance,
    );
  }

  // Copy with method for creating a modified copy
  MarkAttendanceModel copyWith({
    String? action,
    int? attendanceId,
    String? checkInAt,
    String? checkOutAt,
    double? distance,
  }) {
    return MarkAttendanceModel(
      action: action ?? this.action,
      attendanceId: attendanceId ?? this.attendanceId,
      checkInAt: checkInAt ?? this.checkInAt,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      distance: distance ?? this.distance,
    );
  }

  // Helper method to check if this is a check-in action
  bool get isCheckIn => action == 'IN';

  // Helper method to check if this is a check-out action
  bool get isCheckOut => action == 'OUT';

  // Helper method to get formatted date time
  DateTime? get checkInDateTime {
    if (checkInAt != null) {
      return DateTime.parse(checkInAt!);
    }
    return null;
  }

  DateTime? get checkOutDateTime {
    if (checkOutAt != null) {
      return DateTime.parse(checkOutAt!);
    }
    return null;
  }

  @override
  String toString() {
    return 'MarkAttendanceModel(action: $action, attendanceId: $attendanceId, checkInAt: $checkInAt, checkOutAt: $checkOutAt, distance: $distance)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MarkAttendanceModel &&
        other.action == action &&
        other.attendanceId == attendanceId &&
        other.checkInAt == checkInAt &&
        other.checkOutAt == checkOutAt &&
        other.distance == distance;
  }

  @override
  int get hashCode {
    return action.hashCode ^
        attendanceId.hashCode ^
        checkInAt.hashCode ^
        checkOutAt.hashCode ^
        distance.hashCode;
  }
}
