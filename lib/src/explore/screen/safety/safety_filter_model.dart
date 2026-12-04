// safety_filter_model.dart
class SafetyFilterModel {
  DateTime? fromDate;
  DateTime? toDate;
  String? status;
  String? contractorName;
  String? templateTitle;

  SafetyFilterModel({
    this.fromDate,
    this.toDate,
    this.status,
    this.contractorName,
    this.templateTitle,
  });

  bool get hasActiveFilters =>
      fromDate != null ||
          toDate != null ||
          (status != null && status!.isNotEmpty) ||
          (contractorName != null && contractorName!.isNotEmpty) ||
          (templateTitle != null && templateTitle!.isNotEmpty);

  SafetyFilterModel copyWith({
    DateTime? fromDate,
    DateTime? toDate,
    String? status,
    String? contractorName,
    String? templateTitle,
    bool clearFromDate = false,
    bool clearToDate = false,
    bool clearStatus = false,
    bool clearContractor = false,
    bool clearTemplate = false,
  }) {
    return SafetyFilterModel(
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      status: clearStatus ? null : (status ?? this.status),
      contractorName:
      clearContractor ? null : (contractorName ?? this.contractorName),
      templateTitle:
      clearTemplate ? null : (templateTitle ?? this.templateTitle),
    );
  }

  void reset() {
    fromDate = null;
    toDate = null;
    status = null;
    contractorName = null;
    templateTitle = null;
  }
}
