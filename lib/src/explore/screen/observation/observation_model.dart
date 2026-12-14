enum ObservationType { positive, negative, unsafe }

enum ObservationStatus { pending, reopened, verified, completed }

enum ObservationPriority { p1, p2, p3 }

class ObservationModel {
  final String id;
  final String title;
  final ObservationType type;
  final String location;
  final DateTime date;
  final ObservationStatus status;
  final ObservationPriority priority;
  final String activity;
  final String groupOfAssets;
  final String category;
  final String assetSubCategory;
  final String? contractor;
  final String? siteEngineer;
  final String tag;
  final bool complianceRequired;
  final List<String>? photos;
  final String? assignedTo;
  final String? comments;

  ObservationModel({
    required this.id,
    required this.title,
    required this.type,
    required this.location,
    required this.date,
    required this.status,
    required this.priority,
    required this.activity,
    required this.groupOfAssets,
    required this.category,
    required this.assetSubCategory,
    this.contractor,
    this.siteEngineer,
    required this.tag,
    required this.complianceRequired,
    this.photos,
    this.assignedTo,
    this.comments,
  });

  String get typeString {
    switch (type) {
      case ObservationType.positive:
        return 'Positive';
      case ObservationType.negative:
        return 'Negative';
      case ObservationType.unsafe:
        return 'Unsafe';
    }
  }

  String get statusString {
    switch (status) {
      case ObservationStatus.pending:
        return 'Pending';
      case ObservationStatus.reopened:
        return 'Reopened';
      case ObservationStatus.verified:
        return 'Verified';
      case ObservationStatus.completed:
        return 'Completed';
    }
  }

  String get priorityString {
    switch (priority) {
      case ObservationPriority.p1:
        return 'P1';
      case ObservationPriority.p2:
        return 'P2';
      case ObservationPriority.p3:
        return 'P3';
    }
  }
}

class LocationObservationCount {
  final String locationName;
  final int pendingCount;
  final int completedCount;
  final int verifiedCount;
  final int reopenedCount;

  LocationObservationCount({
    required this.locationName,
    required this.pendingCount,
    required this.completedCount,
    required this.verifiedCount,
    required this.reopenedCount,
  });

  int get totalCount =>
      pendingCount + completedCount + verifiedCount + reopenedCount;
}
