// Project imports:
import 'package:konstruct/src/project/model/flat_level_model.dart';

class UnitArgument {
  String projectID;
  String towerName;
  FlatLevelModel floor;

  UnitArgument({
    required this.projectID,
    required this.towerName,
    required this.floor,
  });
}
