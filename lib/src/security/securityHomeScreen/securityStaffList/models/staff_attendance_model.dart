class AttendanceRecord {
  final int id;
  final int userId;
  final int projectId;
  final String checkInAt;
  final String? checkOutAt;
  final double? latIn;
  final double? lonIn;
  final double? latOut;
  final double? lonOut;
  final double? faceDistanceIn;
  final double? faceDistanceOut;
  final bool isMatchIn;
  final bool isMatchOut;
  final String createdAt;

  AttendanceRecord({
    required this.id,
    required this.userId,
    required this.projectId,
    required this.checkInAt,
    this.checkOutAt,
    this.latIn,
    this.lonIn,
    this.latOut,
    this.lonOut,
    this.faceDistanceIn,
    this.faceDistanceOut,
    required this.isMatchIn,
    required this.isMatchOut,
    required this.createdAt,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      projectId: json['project_id'] ?? 0,
      checkInAt: json['check_in_at'] ?? '',
      checkOutAt: json['check_out_at'],
      latIn: _parseDouble(json['lat_in']),
      lonIn: _parseDouble(json['lon_in']),
      latOut: _parseDouble(json['lat_out']),
      lonOut: _parseDouble(json['lon_out']),
      faceDistanceIn: _parseDouble(json['face_distance_in']),
      faceDistanceOut: _parseDouble(json['face_distance_out']),
      isMatchIn: json['is_match_in'] ?? false,
      isMatchOut: json['is_match_out'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      if (value.isEmpty) return null;
      return double.tryParse(value);
    }
    return null;
  }

  bool get hasCheckIn => checkInAt.isNotEmpty;
  bool get hasCheckOut => checkOutAt != null && checkOutAt!.isNotEmpty;

  String get checkInTime {
    if (checkInAt.isEmpty) return 'N/A';
    try {
      final dateTime = DateTime.parse(checkInAt).toLocal();
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'N/A';
    }
  }

  String get checkOutTime {
    if (checkOutAt == null || checkOutAt!.isEmpty) return 'N/A';
    try {
      final dateTime = DateTime.parse(checkOutAt!).toLocal();
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'N/A';
    }
  }

  DateTime get date {
    try {
      return DateTime.parse(checkInAt);
    } catch (e) {
      return DateTime.now();
    }
  }

  String get dateString {
    try {
      final dateTime = DateTime.parse(checkInAt);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
  }
}
