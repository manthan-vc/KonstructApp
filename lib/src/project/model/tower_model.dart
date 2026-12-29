// class TowerModel {
//   int? id;
//   String? name;
//   int? project;
//   List<Zones>? zones;
//
//   TowerModel({this.id, this.name, this.project, this.zones});
//
//   TowerModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     project = json['project'];
//     if (json['zones'] != null) {
//       zones = <Zones>[];
//       json['zones'].forEach((v) {
//         zones!.add(new Zones.fromJson(v));
//       });
//     }
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['name'] = name;
//     data['project'] = project;
//     if (zones != null) {
//       data['zones'] = zones!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }
//
// class Zones {
//   int? id;
//   String? name;
//
//   Zones({this.id, this.name});
//
//   Zones.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['name'] = name;
//     return data;
//   }
// }

// Package imports:
import 'package:hive/hive.dart';

part 'tower_model.g.dart';

@HiveType(typeId: 0)
class TowerModel extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  int? project;

  @HiveField(3)
  List<Zones>? zones;

  TowerModel({this.id, this.name, this.project, this.zones});

  factory TowerModel.fromJson(Map<String, dynamic> json) {
    return TowerModel(
      id: json['id'],
      name: json['name'],
      project: json['project'],
      zones: (json['zones'] as List<dynamic>?)
          ?.map((e) => Zones.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'project': project,
        'zones': zones?.map((e) => e.toJson()).toList(),
      };
}

@HiveType(typeId: 1)
class Zones extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  Zones({this.id, this.name});

  factory Zones.fromJson(Map<String, dynamic> json) {
    return Zones(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}
