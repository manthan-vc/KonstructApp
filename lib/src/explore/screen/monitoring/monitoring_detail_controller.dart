// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../../apiservices/core_http.dart';
import '../../../../constant/application_url.dart';
import '../../../project/model/flat_level_model.dart';
import '../../MIRForm/projects_model.dart';

class FloorStats {
  final int delayDays;
  final double pendingPercent;
  final String nextMilestone;

  const FloorStats({
    required this.delayDays,
    required this.pendingPercent,
    required this.nextMilestone,
  });
}

class MonitoringDetailController extends GetxController {
  final String projectName;
  final List<Building> buildings;

  MonitoringDetailController({
    required this.projectName,
    required this.buildings,
  });

  final levels = <FlatLevelModel>[].obs;
  final isLoading = false.obs;
  final selectedBuilding = Rx<Building?>(null);
  final expandedIndex = RxnInt();

  // Static floor stats — replace with API data when available
  static const Map<int, FloorStats> _staticFloorStats = {
    1: FloorStats(delayDays: 3, pendingPercent: 0.60, nextMilestone: '22 Jun'),
    2: FloorStats(delayDays: 0, pendingPercent: 0.10, nextMilestone: '15 Jun'),
    3: FloorStats(delayDays: 5, pendingPercent: 0.45, nextMilestone: '30 Jun'),
    4: FloorStats(delayDays: 2, pendingPercent: 0.75, nextMilestone: '10 Jul'),
    5: FloorStats(delayDays: 8, pendingPercent: 0.30, nextMilestone: '25 Jul'),
    6: FloorStats(delayDays: 0, pendingPercent: 0.90, nextMilestone: '05 Aug'),
  };

  static final List<FlatLevelModel> _staticFallbackLevels = [
    FlatLevelModel(
      id: 1,
      name: 'Basement',
      flats: [
        Flats(
            id: 1,
            number: 'B-01',
            flattype: Flattype(id: 1, typeName: 'Parking')),
        Flats(
            id: 2,
            number: 'B-02',
            flattype: Flattype(id: 1, typeName: 'Parking')),
      ],
    ),
    FlatLevelModel(
      id: 2,
      name: 'Entrance Lobby',
      flats: [],
    ),
    FlatLevelModel(
      id: 3,
      name: 'First Floor',
      flats: [
        Flats(
            id: 3, number: '101', flattype: Flattype(id: 2, typeName: '2 BHK')),
        Flats(
            id: 4, number: '102', flattype: Flattype(id: 3, typeName: '3 BHK')),
        Flats(
            id: 5, number: '103', flattype: Flattype(id: 4, typeName: '1 BHK')),
        Flats(
            id: 6, number: '104', flattype: Flattype(id: 2, typeName: '2 BHK')),
      ],
    ),
    FlatLevelModel(
      id: 4,
      name: 'Second Floor',
      flats: [
        Flats(
            id: 7, number: '201', flattype: Flattype(id: 2, typeName: '2 BHK')),
        Flats(
            id: 8, number: '202', flattype: Flattype(id: 3, typeName: '3 BHK')),
        Flats(
            id: 9, number: '203', flattype: Flattype(id: 4, typeName: '1 BHK')),
        Flats(
            id: 10,
            number: '204',
            flattype: Flattype(id: 2, typeName: '2 BHK')),
      ],
    ),
    FlatLevelModel(
      id: 5,
      name: 'Third Floor',
      flats: [
        Flats(
            id: 11,
            number: '301',
            flattype: Flattype(id: 2, typeName: '2 BHK')),
        Flats(
            id: 12,
            number: '302',
            flattype: Flattype(id: 3, typeName: '3 BHK')),
      ],
    ),
    FlatLevelModel(
      id: 6,
      name: 'Terrace',
      flats: [],
    ),
  ];

  FloorStats statsForLevel(int levelId) {
    return _staticFloorStats[levelId] ??
        const FloorStats(
            delayDays: 0, pendingPercent: 0.0, nextMilestone: '--');
  }

  void toggleExpanded(int index) {
    expandedIndex.value = expandedIndex.value == index ? null : index;
  }

  @override
  void onInit() {
    super.onInit();
    if (buildings.isNotEmpty) {
      selectedBuilding.value = buildings.first;
      fetchLevels(buildings.first.id);
    } else {
      _useFallbackLevels();
    }
  }

  Future<void> fetchLevels(int buildingId) async {
    try {
      isLoading.value = true;
      expandedIndex.value = null;
      final url = '${ApplicationUrl.levelByFlat}$buildingId/';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        final parsed = data.map((e) => FlatLevelModel.fromJson(e)).toList();
        levels.value =
            parsed.isEmpty ? List.from(_staticFallbackLevels) : parsed;
      } else {
        _useFallbackLevels();
        Fluttertoast.showToast(
          msg: 'Failed to load floors',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      _useFallbackLevels();
      Fluttertoast.showToast(
        msg: 'Error loading floors: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void onBuildingChanged(Building building) {
    selectedBuilding.value = building;
    fetchLevels(building.id);
  }

  void _useFallbackLevels() {
    levels.value = List.from(_staticFallbackLevels);
  }
}
