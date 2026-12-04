class ManualStageModel {
  int? phaseId;
  String? phaseName;
  int? stageId;
  String? stageName;

  ManualStageModel(
      {this.phaseId, this.phaseName, this.stageId, this.stageName});

  ManualStageModel.fromJson(Map<String, dynamic> json) {
    phaseId = json['phase_id'];
    phaseName = json['phase_name'];
    stageId = json['stage_id'];
    stageName = json['stage_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['phase_id'] = phaseId;
    data['phase_name'] = phaseName;
    data['stage_id'] = stageId;
    data['stage_name'] = stageName;
    return data;
  }
}
