class ChecklistDetailsModel {
  Meta? meta;
  Summary? summary;
  List<Tower>? tree;

  ChecklistDetailsModel({
    this.meta,
    this.summary,
    this.tree,
  });

  factory ChecklistDetailsModel.fromJson(Map<String, dynamic> json) {
    return ChecklistDetailsModel(
      meta: json['meta'] != null ? Meta.fromJson(json['meta']) : null,
      summary:
          json['summary'] != null ? Summary.fromJson(json['summary']) : null,
      tree: json['tree'] != null
          ? List<Tower>.from(json['tree'].map((x) => Tower.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'meta': meta?.toJson(),
      'summary': summary?.toJson(),
      'tree': tree?.map((x) => x.toJson()).toList(),
    };
  }
}

class Meta {
  String? asOf;
  List<int>? projectIds;
  List<int>? stageIds;
  List<int>? buildingIds;
  List<int>? unitIds;
  List<int>? checklistIds;
  String? role;
  bool? detail;
  String? note;
  Legend? legend;
  bool? resolveLabels;
  int? totalUnitsInScope;

  Meta({
    this.asOf,
    this.projectIds,
    this.stageIds,
    this.buildingIds,
    this.unitIds,
    this.checklistIds,
    this.role,
    this.detail,
    this.note,
    this.legend,
    this.resolveLabels,
    this.totalUnitsInScope,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      asOf: json['as_of'],
      projectIds: json['project_ids'] != null
          ? List<int>.from(json['project_ids'])
          : null,
      stageIds:
          json['stage_ids'] != null ? List<int>.from(json['stage_ids']) : null,
      buildingIds: json['building_ids'] != null
          ? List<int>.from(json['building_ids'])
          : null,
      unitIds:
          json['unit_ids'] != null ? List<int>.from(json['unit_ids']) : null,
      checklistIds: json['checklist_ids'] != null
          ? List<int>.from(json['checklist_ids'])
          : null,
      role: json['role'],
      detail: json['detail'],
      note: json['note'],
      legend: json['legend'] != null ? Legend.fromJson(json['legend']) : null,
      resolveLabels: json['resolve_labels'],
      totalUnitsInScope: json['total_units_in_scope'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'as_of': asOf,
      'project_ids': projectIds,
      'stage_ids': stageIds,
      'building_ids': buildingIds,
      'unit_ids': unitIds,
      'checklist_ids': checklistIds,
      'role': role,
      'detail': detail,
      'note': note,
      'legend': legend?.toJson(),
      'resolve_labels': resolveLabels,
      'total_units_in_scope': totalUnitsInScope,
    };
  }
}

class Summary {
  int? totalUnits;
  int? pendingUnits;
  int? wipUnits;
  int? doneUnits;
  int? naUnits;

  Summary({
    this.totalUnits,
    this.pendingUnits,
    this.wipUnits,
    this.doneUnits,
    this.naUnits,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      totalUnits: json['total_units'],
      pendingUnits: json['pending_units'],
      wipUnits: json['wip_units'],
      doneUnits: json['done_units'],
      naUnits: json['na_units'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_units': totalUnits,
      'pending_units': pendingUnits,
      'wip_units': wipUnits,
      'done_units': doneUnits,
      'na_units': naUnits,
    };
  }
}

class Legend {
  String? p;
  String? wip;
  String? wd;
  String? na;

  Legend({
    this.p,
    this.wip,
    this.wd,
    this.na,
  });

  factory Legend.fromJson(Map<String, dynamic> json) {
    return Legend(
      p: json['P'],
      wip: json['WIP'],
      wd: json['WD'],
      na: json['NA'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'P': p,
      'WIP': wip,
      'WD': wd,
      'NA': na,
    };
  }
}

class Tower {
  int? towerId;
  String? tower;
  Counts? counts;
  List<Floor>? floors;

  Tower({
    this.towerId,
    this.tower,
    this.counts,
    this.floors,
  });

  factory Tower.fromJson(Map<String, dynamic> json) {
    return Tower(
      towerId: json['tower_id'],
      tower: json['tower'],
      counts: json['counts'] != null ? Counts.fromJson(json['counts']) : null,
      floors: json['floors'] != null
          ? List<Floor>.from(json['floors'].map((x) => Floor.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tower_id': towerId,
      'tower': tower,
      'counts': counts?.toJson(),
      'floors': floors?.map((x) => x.toJson()).toList(),
    };
  }
}

class Floor {
  int? floorId;
  String? floor;
  Counts? counts;
  List<Unit>? units;

  Floor({
    this.floorId,
    this.floor,
    this.counts,
    this.units,
  });

  factory Floor.fromJson(Map<String, dynamic> json) {
    return Floor(
      floorId: json['floor_id'],
      floor: json['floor_name'],
      counts: json['counts'] != null ? Counts.fromJson(json['counts']) : null,
      units: json['units'] != null
          ? List<Unit>.from(json['units'].map((x) => Unit.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'floor_id': floorId,
      'floor_name': floor,
      'counts': counts?.toJson(),
      'units': units?.map((x) => x.toJson()).toList(),
    };
  }
}

class Unit {
  int? unitId;
  String? unitNo;
  String? status;
  int? stageId;
  String? stageName;
  int? pendingItems;
  int? doneItems;
  int? relevantTotal;

  Unit({
    this.unitId,
    this.unitNo,
    this.status,
    this.stageId,
    this.stageName,
    this.pendingItems,
    this.doneItems,
    this.relevantTotal,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      unitId: json['unit_id'],
      unitNo: json['unit_no'],
      status: json['status'],
      stageId: json['stage_id'],
      stageName: json['stage_name'],
      pendingItems: json['pending_items'],
      doneItems: json['done_items'],
      relevantTotal: json['relevant_total'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'unit_id': unitId,
      'unit_no': unitNo,
      'status': status,
      'stage_id': stageId,
      'stage_name': stageName,
      'pending_items': pendingItems,
      'done_items': doneItems,
      'relevant_total': relevantTotal,
    };
  }
}

class Counts {
  int? total;
  int? pending;
  int? wip;
  int? done;
  int? na;

  Counts({
    this.total,
    this.pending,
    this.wip,
    this.done,
    this.na,
  });

  factory Counts.fromJson(Map<String, dynamic> json) {
    return Counts(
      total: json['total'],
      pending: json['pending'],
      wip: json['wip'],
      done: json['done'],
      na: json['na'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'pending': pending,
      'wip': wip,
      'done': done,
      'na': na,
    };
  }
}

// Filter Models
class StageFilter {
  int? stageId;
  String? stageName;

  StageFilter({this.stageId, this.stageName});

  factory StageFilter.fromJson(Map<String, dynamic> json) {
    return StageFilter(
      stageId: json['stage_id'],
      stageName: json['stage_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stage_id': stageId,
      'stage_name': stageName,
    };
  }
}

class StatusFilter {
  String? code;
  String? label;

  StatusFilter({this.code, this.label});

  factory StatusFilter.fromJson(Map<String, dynamic> json) {
    return StatusFilter(
      code: json['code'],
      label: json['label'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'label': label,
    };
  }
}

class ActivityFilter {
  int? activityId;
  String? activityName;

  ActivityFilter({this.activityId, this.activityName});

  factory ActivityFilter.fromJson(Map<String, dynamic> json) {
    return ActivityFilter(
      activityId: json['activity_id'],
      activityName: json['activity_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'activity_id': activityId,
      'activity_name': activityName,
    };
  }
}
