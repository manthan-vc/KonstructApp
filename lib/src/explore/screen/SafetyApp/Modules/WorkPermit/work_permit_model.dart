enum WorkPermitType {
  hot,
  cold,
  electrical,
  confined,
  heightWork
}

enum WorkPermitStatus {
  pending,
  approved,
  rejected,
  inProgress,
  completed,
  expired
}

class WorkPermitModel {
  final String id;
  final String title;
  final WorkPermitType type;
  final String location;
  final String contractor;
  final DateTime date;
  final int duration; // in hours
  final WorkPermitStatus status;
  final String description;
  final String hazards;
  final List<String> safetyMeasures;
  final String approvedBy;
  final DateTime? approvalDate;
  final String createdBy;
  final DateTime createdDate;

  WorkPermitModel({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.contractor,
    required this.date,
    required this.duration,
    required this.status,
    required this.description,
    required this.hazards,
    required this.safetyMeasures,
    required this.approvedBy,
    this.approvalDate,
    required this.createdBy,
    required this.createdDate,
  });

  String get typeString {
    switch (type) {
      case WorkPermitType.hot:
        return 'Hot Work Permit';
      case WorkPermitType.cold:
        return 'Cold Work Permit';
      case WorkPermitType.electrical:
        return 'Electrical Work Permit';
      case WorkPermitType.confined:
        return 'Confined Space Permit';
      case WorkPermitType.heightWork:
        return 'Height Work Permit';
    }
  }

  String get statusString {
    switch (status) {
      case WorkPermitStatus.pending:
        return 'Pending';
      case WorkPermitStatus.approved:
        return 'Approved';
      case WorkPermitStatus.rejected:
        return 'Rejected';
      case WorkPermitStatus.inProgress:
        return 'In Progress';
      case WorkPermitStatus.completed:
        return 'Completed';
      case WorkPermitStatus.expired:
        return 'Expired';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.toString(),
      'location': location,
      'contractor': contractor,
      'date': date.toIso8601String(),
      'duration': duration,
      'status': status.toString(),
      'description': description,
      'hazards': hazards,
      'safetyMeasures': safetyMeasures,
      'approvedBy': approvedBy,
      'approvalDate': approvalDate?.toIso8601String(),
      'createdBy': createdBy,
      'createdDate': createdDate.toIso8601String(),
    };
  }

  factory WorkPermitModel.fromJson(Map<String, dynamic> json) {
    return WorkPermitModel(
      id: json['id'],
      title: json['title'],
      type: WorkPermitType.values.firstWhere(
            (e) => e.toString() == json['type'],
      ),
      location: json['location'],
      contractor: json['contractor'],
      date: DateTime.parse(json['date']),
      duration: json['duration'],
      status: WorkPermitStatus.values.firstWhere(
            (e) => e.toString() == json['status'],
      ),
      description: json['description'],
      hazards: json['hazards'],
      safetyMeasures: List<String>.from(json['safetyMeasures']),
      approvedBy: json['approvedBy'],
      approvalDate: json['approvalDate'] != null
          ? DateTime.parse(json['approvalDate'])
          : null,
      createdBy: json['createdBy'],
      createdDate: DateTime.parse(json['createdDate']),
    );
  }
}
