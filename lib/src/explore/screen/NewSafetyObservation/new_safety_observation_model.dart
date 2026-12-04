class SafetyObservationSummaryModel {
  final int totalRaisedObservations;
  final int openObservations;
  final int pendingRectification;
  final int pendingReRectification;
  final int totalPendingRectification;
  final int pendingReview;
  final int approvedObservations;
  final int rejectedObservations;
  final int closedObservations;
  final int unsafeActObservations;
  final int unsafeConditionObservations;
  final int lowRisk;
  final int mediumRisk;
  final int highRisk;
  final int overdueObservations;
  final int onTimeClosures;

  SafetyObservationSummaryModel({
    this.totalRaisedObservations = 0,
    this.openObservations = 0,
    this.pendingRectification = 0,
    this.pendingReRectification = 0,
    this.totalPendingRectification = 0,
    this.pendingReview = 0,
    this.approvedObservations = 0,
    this.rejectedObservations = 0,
    this.closedObservations = 0,
    this.unsafeActObservations = 0,
    this.unsafeConditionObservations = 0,
    this.lowRisk = 0,
    this.mediumRisk = 0,
    this.highRisk = 0,
    this.overdueObservations = 0,
    this.onTimeClosures = 0,
  });

  factory SafetyObservationSummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SafetyObservationSummaryModel();
    return SafetyObservationSummaryModel(
      totalRaisedObservations: json['total_raised_observations'] ?? 0,
      openObservations: json['open_observations'] ?? 0,
      pendingRectification: json['pending_rectification'] ?? 0,
      pendingReRectification: json['pending_re_rectification'] ?? 0,
      totalPendingRectification: json['total_pending_rectification'] ?? 0,
      pendingReview: json['pending_review'] ?? 0,
      approvedObservations: json['approved_observations'] ?? 0,
      rejectedObservations: json['rejected_observations'] ?? 0,
      closedObservations: json['closed_observations'] ?? 0,
      unsafeActObservations: json['unsafe_act_observations'] ?? 0,
      unsafeConditionObservations: json['unsafe_condition_observations'] ?? 0,
      lowRisk: json['low_risk'] ?? 0,
      mediumRisk: json['medium_risk'] ?? 0,
      highRisk: json['high_risk'] ?? 0,
      overdueObservations: json['overdue_observations'] ?? 0,
      onTimeClosures: json['on_time_closures'] ?? 0,
    );
  }
}

class SafetyObservationPaginationModel {
  final int count;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final String? next;
  final String? previous;

  SafetyObservationPaginationModel({
    this.count = 0,
    this.totalPages = 1,
    this.currentPage = 1,
    this.pageSize = 10,
    this.next,
    this.previous,
  });

  factory SafetyObservationPaginationModel.fromJson(
      Map<String, dynamic>? json) {
    if (json == null) return SafetyObservationPaginationModel();
    return SafetyObservationPaginationModel(
      count: json['count'] ?? 0,
      totalPages: json['total_pages'] ?? 1,
      currentPage: json['current_page'] ?? 1,
      pageSize: json['page_size'] ?? 10,
      next: json['next']?.toString(),
      previous: json['previous']?.toString(),
    );
  }
}

class SafetyObservationResponseModel {
  final SafetyObservationSummaryModel summary;
  final SafetyObservationPaginationModel pagination;
  final List<SafetyObservationItemModel> results;

  SafetyObservationResponseModel({
    SafetyObservationSummaryModel? summary,
    SafetyObservationPaginationModel? pagination,
    this.results = const [],
  })  : summary = summary ?? SafetyObservationSummaryModel(),
        pagination = pagination ?? SafetyObservationPaginationModel();

  factory SafetyObservationResponseModel.fromJson(Map<String, dynamic> json) {
    final List<SafetyObservationItemModel> items = [];
    if (json['results'] is List) {
      for (final r in json['results']) {
        if (r is Map<String, dynamic>) {
          items.add(SafetyObservationItemModel.fromJson(r));
        }
      }
    }

    return SafetyObservationResponseModel(
      summary: SafetyObservationSummaryModel.fromJson(
          json['summary'] as Map<String, dynamic>?),
      pagination: SafetyObservationPaginationModel.fromJson(
          json['pagination'] as Map<String, dynamic>?),
      results: items,
    );
  }
}

class ObservationViewerModel {
  final bool hasParticipated;
  final String? currentAssignmentRole;
  final String? currentAssignmentStatus;
  final bool canRectify;
  final bool canReview;
  final bool isCreator;
  final bool isCheckerOwner;
  final bool isMakerOwner;
  final bool isAssignedChecker;
  final bool isAssignedMaker;

  ObservationViewerModel({
    this.hasParticipated = false,
    this.currentAssignmentRole,
    this.currentAssignmentStatus,
    this.canRectify = false,
    this.canReview = false,
    this.isCreator = false,
    this.isCheckerOwner = false,
    this.isMakerOwner = false,
    this.isAssignedChecker = false,
    this.isAssignedMaker = false,
  });

  factory ObservationViewerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ObservationViewerModel();
    return ObservationViewerModel(
      hasParticipated: json['has_participated'] ?? false,
      currentAssignmentRole: json['current_assignment_role']?.toString(),
      currentAssignmentStatus: json['current_assignment_status']?.toString(),
      canRectify: json['can_rectify'] ?? false,
      canReview: json['can_review'] ?? false,
      isCreator: json['is_creator'] ?? false,
      isCheckerOwner: json['is_checker_owner'] ?? false,
      isMakerOwner: json['is_maker_owner'] ?? false,
      isAssignedChecker: json['is_assigned_checker'] ?? false,
      isAssignedMaker: json['is_assigned_maker'] ?? false,
    );
  }
}

class SafetyObservationItemModel {
  final int id;
  final int? observationNo;
  final int? reportBatchId;
  final String reportNumber;
  final String? reportDate;
  final int? creatorId;
  final String creatorName;
  final String? creatorType;
  final int? template;
  final int? orgId;
  final String orgName;
  final int? projectId;
  final String projectName;
  final int? towerId;
  final String towerName;
  final String wing;
  final int? floorId;
  final String floorName;
  final String locationExtra;
  final String locationCombined;
  final String unsafeActConditionCategory;
  final String unsafeActConditionDescription;
  final int? contractorId;
  final String contractorName;
  final String? targetDate;
  final String risk;
  final String status;
  final int? makerId;
  final String makerName;
  final int? checkerId;
  final String checkerName;
  final String currentlyWith;
  final int currentAttemptNo;
  final String? createdAt;
  final String? updatedAt;
  final ObservationViewerModel viewer;

  SafetyObservationItemModel({
    this.id = 0,
    this.observationNo,
    this.reportBatchId,
    this.reportNumber = '',
    this.reportDate,
    this.creatorId,
    this.creatorName = '',
    this.creatorType,
    this.template,
    this.orgId,
    this.orgName = '',
    this.projectId,
    this.projectName = '',
    this.towerId,
    this.towerName = '',
    this.wing = '',
    this.floorId,
    this.floorName = '',
    this.locationExtra = '',
    this.locationCombined = '',
    this.unsafeActConditionCategory = '',
    this.unsafeActConditionDescription = '',
    this.contractorId,
    this.contractorName = '',
    this.targetDate,
    this.risk = '',
    this.status = '',
    this.makerId,
    this.makerName = '',
    this.checkerId,
    this.checkerName = '',
    this.currentlyWith = '',
    this.currentAttemptNo = 1,
    this.createdAt,
    this.updatedAt,
    ObservationViewerModel? viewer,
  }) : viewer = viewer ?? ObservationViewerModel();

  factory SafetyObservationItemModel.fromJson(Map<String, dynamic> json) {
    return SafetyObservationItemModel(
      id: json['id'] ?? 0,
      observationNo: json['observation_no'],
      reportBatchId: json['report_batch_id'],
      reportNumber: json['report_number']?.toString() ?? '',
      reportDate: json['report_date']?.toString(),
      creatorId: json['creator_id'],
      creatorName: json['creator_name']?.toString() ?? '',
      creatorType: json['creator_type']?.toString(),
      template: json['template'],
      orgId: json['org_id'],
      orgName: json['org_name']?.toString() ?? '',
      projectId: json['project_id'],
      projectName: json['project_name']?.toString() ?? '',
      towerId: json['tower_id'],
      towerName: json['tower_name']?.toString() ?? '',
      wing: json['wing']?.toString() ?? '',
      floorId: json['floor_id'],
      floorName: json['floor_name']?.toString() ?? '',
      locationExtra: json['location_extra']?.toString() ?? '',
      locationCombined: json['location_combined']?.toString() ?? '',
      unsafeActConditionCategory:
          json['unsafe_act_condition_category']?.toString() ?? '',
      unsafeActConditionDescription:
          json['unsafe_act_condition_description']?.toString() ?? '',
      contractorId: json['contractor_id'],
      contractorName: json['contractor_name']?.toString() ?? '',
      targetDate: json['target_date']?.toString(),
      risk: json['risk']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      makerId: json['maker_id'],
      makerName: json['maker_name']?.toString() ?? '',
      checkerId: json['checker_id'],
      checkerName: json['checker_name']?.toString() ?? '',
      currentlyWith: json['currently_with']?.toString() ?? '',
      currentAttemptNo: json['current_attempt_no'] ?? 1,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      viewer: ObservationViewerModel.fromJson(
          json['viewer'] as Map<String, dynamic>?),
    );
  }

  bool get isPendingRectification =>
      status == 'PENDING_MAKER' ||
      status == 'PENDING_RECTIFICATION' ||
      status == 'PENDING_RE_RECTIFICATION';

  bool get isPendingReview =>
      status == 'PENDING_CHECKER' ||
      status == 'PENDING_REVIEW' ||
      status == 'SUBMITTED_FOR_REVIEW';

  bool get isClosed => status == 'APPROVED' || status == 'CLOSED';
}
