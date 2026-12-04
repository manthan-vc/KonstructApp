enum AttendanceStatus {
  present,
  absent,
  late,
  halfDay,
}

class AttendanceRecord {
  final DateTime date;
  final String? punchInTime;
  final String? punchOutTime;
  final AttendanceStatus status;

  AttendanceRecord({
    required this.date,
    this.punchInTime,
    this.punchOutTime,
    required this.status,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      date: DateTime.parse(json['date']),
      punchInTime: json['punchInTime'],
      punchOutTime: json['punchOutTime'],
      status: AttendanceStatus.values.firstWhere(
        (e) => e.toString() == 'AttendanceStatus.${json['status']}',
        orElse: () => AttendanceStatus.absent,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'punchInTime': punchInTime,
      'punchOutTime': punchOutTime,
      'status': status.toString().split('.').last,
    };
  }
}
