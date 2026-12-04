class ManualPhaseModel {
  int? phaseId;
  String? phaseName;
  int? purposeId;
  String? purposeName;

  ManualPhaseModel(
      {this.phaseId, this.phaseName, this.purposeId, this.purposeName});

  ManualPhaseModel.fromJson(Map<String, dynamic> json) {
    phaseId = json['phase_id'];
    phaseName = json['phase_name'];
    purposeId = json['purpose_id'];
    purposeName = json['purpose_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phase_id'] = phaseId;
    data['phase_name'] = phaseName;
    data['purpose_id'] = purposeId;
    data['purpose_name'] = purposeName;
    return data;
  }
}
