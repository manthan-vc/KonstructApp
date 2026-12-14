// class FlatLevelModel {
//   int? id;
//   String? name;
//   List<Flats>? flats;
//
//   FlatLevelModel({this.id, this.name, this.flats});
//
//   FlatLevelModel.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     name = json['name'];
//     if (json['flats'] != null) {
//       flats = <Flats>[];
//       json['flats'].forEach((v) {
//         flats!.add(Flats.fromJson(v));
//       });
//     }
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['name'] = name;
//     if (flats != null) {
//       data['flats'] = flats!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }
//
// class Flats {
//   int? id;
//   String? number;
//   Flattype? flattype;
//
//   Flats({this.id, this.number, this.flattype});
//
//   Flats.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     number = json['number'];
//     flattype = json['flattype'] != null
//         ? Flattype.fromJson(json['flattype'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['number'] = number;
//     if (flattype != null) {
//       data['flattype'] = flattype!.toJson();
//     }
//     return data;
//   }
// }
//
// class Flattype {
//   int? id;
//   String? typeName;
//
//   Flattype({this.id, this.typeName});
//
//   Flattype.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     typeName = json['type_name'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = id;
//     data['type_name'] = typeName;
//     return data;
//   }
// }

// Package imports:
import 'package:hive/hive.dart';

part 'flat_level_model.g.dart'; // will be generated

@HiveType(typeId: 10)
class FlatLevelModel {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  List<Flats>? flats;

  FlatLevelModel({this.id, this.name, this.flats});

  factory FlatLevelModel.fromJson(Map<String, dynamic> json) {
    return FlatLevelModel(
      id: json['id'],
      name: json['name'],
      flats: (json['flats'] as List<dynamic>?)
          ?.map((e) => Flats.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'flats': flats?.map((e) => e.toJson()).toList(),
      };
}

@HiveType(typeId: 11)
class Flats {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? number;

  @HiveField(2)
  Flattype? flattype;

  Flats({this.id, this.number, this.flattype});

  factory Flats.fromJson(Map<String, dynamic> json) {
    return Flats(
      id: json['id'],
      number: json['number'],
      flattype:
          json['flattype'] != null ? Flattype.fromJson(json['flattype']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'flattype': flattype?.toJson(),
      };
}

@HiveType(typeId: 12)
class Flattype {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? typeName;

  Flattype({this.id, this.typeName});

  factory Flattype.fromJson(Map<String, dynamic> json) {
    return Flattype(
      id: json['id'],
      typeName: json['type_name'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type_name': typeName,
      };
}
