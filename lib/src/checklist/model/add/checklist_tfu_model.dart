class ChecklistTFUModel {
  int? id;
  String? name;
  int? organizationId;
  dynamic companyId;
  dynamic entityId;
  String? image;
  int? createdBy;
  List<Buildings>? buildings;

  ChecklistTFUModel(
      {this.id,
        this.name,
        this.organizationId,
        this.companyId,
        this.entityId,
        this.image,
        this.createdBy,
        this.buildings});

  ChecklistTFUModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    organizationId = json['organization_id'];
    companyId = json['company_id'];
    entityId = json['entity_id'];
    image = json['image'];
    createdBy = json['created_by'];
    if (json['buildings'] != null) {
      buildings = <Buildings>[];
      json['buildings'].forEach((v) {
        buildings!.add(Buildings.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['organization_id'] = organizationId;
    data['company_id'] = companyId;
    data['entity_id'] = entityId;
    data['image'] = image;
    data['created_by'] = createdBy;
    if (buildings != null) {
      data['buildings'] = buildings!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Buildings {
  int? id;
  String? name;
  List<Levels>? levels;

  Buildings({this.id, this.name, this.levels});

  Buildings.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['levels'] != null) {
      levels = <Levels>[];
      json['levels'].forEach((v) {
        levels!.add(Levels.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (levels != null) {
      data['levels'] = levels!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Levels {
  int? id;
  String? name;
  List<Zones>? zones;
  List<Flats>? flats;

  Levels({this.id, this.name, this.zones, this.flats});

  Levels.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['zones'] != null) {
      zones = <Zones>[];
      json['zones'].forEach((v) {
        zones!.add(Zones.fromJson(v));
      });
    }
    if (json['flats'] != null) {
      flats = <Flats>[];
      json['flats'].forEach((v) {
        flats!.add(Flats.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (zones != null) {
      data['zones'] = zones!.map((v) => v.toJson()).toList();
    }
    if (flats != null) {
      data['flats'] = flats!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Zones {
  int? id;
  String? zones;

  Zones({this.id, this.zones});

  Zones.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    zones = json['zones'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['zones'] = zones;
    return data;
  }
}

class Flats {
  int? id;
  String? number;
  Flattype? flattype;

  Flats({this.id, this.number, this.flattype});

  Flats.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    number = json['number'];
    flattype = json['flattype'] != null
        ? Flattype.fromJson(json['flattype'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['number'] = number;
    if (flattype != null) {
      data['flattype'] = flattype!.toJson();
    }
    return data;
  }
}

class Flattype {
  int? id;
  String? typeName;

  Flattype({this.id, this.typeName});

  Flattype.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    typeName = json['type_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type_name'] = typeName;
    return data;
  }
}
