class ChecklistCategoryModel {
  int? id;
  String? name;
  List<Level1>? level1;

  ChecklistCategoryModel({this.id, this.name, this.level1});

  ChecklistCategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level1'] != null) {
      level1 = <Level1>[];
      json['level1'].forEach((v) {
        level1!.add(Level1.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level1 != null) {
      data['level1'] = level1!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level1 {
  int? id;
  String? name;
  List<Level2>? level2;

  Level1({this.id, this.name, this.level2});

  Level1.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level2'] != null) {
      level2 = <Level2>[];
      json['level2'].forEach((v) {
        level2!.add(Level2.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level2 != null) {
      data['level2'] = level2!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level2 {
  int? id;
  String? name;
  List<Level3>? level3;

  Level2({this.id, this.name, this.level3});

  Level2.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level3'] != null) {
      level3 = <Level3>[];
      json['level3'].forEach((v) {
        level3!.add(Level3.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level3 != null) {
      data['level3'] = level3!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level3 {
  int? id;
  String? name;
  List<Level4>? level4;

  Level3({this.id, this.name, this.level4});

  Level3.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level4'] != null) {
      level4 = <Level4>[];
      json['level4'].forEach((v) {
        level4!.add(Level4.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level4 != null) {
      data['level4'] = level4!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level4 {
  int? id;
  String? name;
  List<Level5>? level5;

  Level4({this.id, this.name, this.level5});

  Level4.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level5'] != null) {
      level5 = <Level5>[];
      json['level5'].forEach((v) {
        level5!.add(Level5.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level5 != null) {
      data['level5'] = level5!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level5 {
  int? id;
  String? name;
  List<Level6>? level6;

  Level5({this.id, this.name, this.level6});

  Level5.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    if (json['level6'] != null) {
      level6 = <Level6>[];
      json['level6'].forEach((v) {
        level6!.add(Level6.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    if (level6 != null) {
      data['level6'] = level6!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Level6 {
  int? id;
  String? name;

  Level6({this.id, this.name});

  Level6.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
