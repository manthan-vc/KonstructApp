// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Package imports:
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/project/model/flat_level_model.dart';
import 'package:konstruct/src/project/model/phase_model.dart';
import 'package:konstruct/src/project/model/tower_model.dart';
import '../../../apiservices/core_http.dart';
import '../../../constant/application_url.dart';
import '../../../constant/image_constant.dart';
import '../../../widget/toast_dialog.dart';
import '../../checklist/model/check_list_model_csm.dart';
import '../../checklist/model/init_context_model.dart' hide Items;
import '../model/statuses_model.dart';

class ProjectController extends GetxController {
  List imagesBanner = [
    ImageConstant.project1,
    ImageConstant.project2,
    ImageConstant.project3,
  ];

  var projectList = [].obs;
  RxInt selectedProjectIndex = 0.obs;
  RxInt selectedProjectID = 0.obs;
  var towerList = [].obs;
  var towerFloors = <String, List<FlatLevelModel>>{}.obs;
  var loadingFloors = <String, bool>{}.obs;
  var floorStatusMap = <int, String>{}.obs; // flatId -> status
  var loadingTowers = false.obs;

  var towerChecklistResponse = <String, CheckListModelCSM>{}.obs;
  var towerNotificationCount = <String, int>{}.obs;
  var towerNotificationLoading = <String, bool>{}.obs;
  var towerChecklistPhase = <PhaseModel>[].obs;
  var selectedTowerPhase = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    initializeData();
  }

  Future<void> initializeData() async {
    if (await isOffline()) {
      await _loadAllOfflineData(); // Loads cached Hive data only
    } else {
      await fetchProject(); // Fetches latest from API and updates Hive
    }
  }

  Future<bool> isOffline() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult == ConnectivityResult.none;
  }

  Future<void> _loadAllOfflineData() async {
    try {
      _loadOfflineTowers();
      await _loadAllOfflineFloors();
    } catch (e) {
      log("Error loading offline data: $e");
    }
  }

  Future<void> fetchProject() async {
    try {
      var allProjects = await LocalPreference.getAccessList() ?? [];

      // Filter out projects with N/A or null projectName
      projectList.value = allProjects.where((project) {
        return project.projectName != null &&
            project.projectName != 'N/A' &&
            project.projectName!.trim().isNotEmpty;
      }).toList();

      if (projectList.isNotEmpty) {
        final firstProject = projectList.first;
        selectedProjectID.value = firstProject.projectId ?? 0;

        await fetchTower(firstProject.projectId.toString());
        await fetchPhase(selectedProjectID.value.toString());
        // Fetch project statuses for the first project on page load
        if (firstProject.projectId != null && firstProject.buildingId != null) {
          await fetchProjectStatuses(
            firstProject.projectId!,
            firstProject.buildingId!,
          );
        }
      }
    } catch (e) {
      log("Error fetching project: $e");
    }
  }

  var loadingPhases = false.obs;

  Future<void> fetchPhase(String projectID) async {
    loadingPhases.value = true;
    try {
      String url = "${ApplicationUrl.phaseByProject}$projectID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        towerChecklistPhase.value =
            (parsed as List).map((v) => PhaseModel.fromJson(v)).toList();
      } else {}
    } catch (e) {
    } finally {
      loadingPhases.value = false;
    }
  }

  //Old fetchProjects with Null project also show
  // Future<void> fetchProject() async {
  //   try {
  //     projectList.value = await LocalPreference.getAccessList() ?? [];
  //     if (projectList.isNotEmpty) {
  //       await fetchTower(projectList.first.projectId.toString());
  //       selectedProjectID.value = projectList.first.projectId ?? 0;
  //     }
  //   } catch (e) {
  //     log("Error fetching project: $e");
  //   }
  // }

  Future<void> fetchProjectStatuses(int projectId, int buildingId) async {
    try {
      final userRole = await LocalPreference.getRole();
      final url =
          '${ApplicationUrl.baseUrl}checklists/started-per-flat/?project_id=$projectId&role=$userRole&building_id=$buildingId';

      log('fetchProjectStatuses: Fetching statuses from URL: $url');

      final response = await getHttp(url);

      log('fetchProjectStatuses: HTTP status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        log('fetchProjectStatuses: Raw response: $jsonResponse');

        final statusResponse = ChecklistStatusResponse.fromJson(jsonResponse);

        // Clear previous status map
        floorStatusMap.clear();

        // Process each flat and its checklists
        for (var flatStatus in statusResponse.results) {
          final flatId = flatStatus.flatId;
          if (flatId == null) continue;

          List<String> statuses = [];
          for (var checklist in flatStatus.checklists) {
            statuses.add(checklist.status);
          }

          log('fetchProjectStatuses: Flat $flatId statuses: $statuses');

          // Determine status priority: work_in_progress/in_progress > completed > other
          if (statuses.contains('work_in_progress') ||
              statuses.contains('in_progress')) {
            floorStatusMap[flatId] = 'in_progress';
            log('fetchProjectStatuses: Flat $flatId set to in_progress');
          } else if (statuses.isNotEmpty &&
              statuses.every((status) => status == 'completed')) {
            floorStatusMap[flatId] = 'completed';
            log('fetchProjectStatuses: Flat $flatId set to completed');
          } else {
            floorStatusMap[flatId] = 'other';
            log('fetchProjectStatuses: Flat $flatId set to other');
          }
        }

        log('fetchProjectStatuses: floorStatusMap: $floorStatusMap');
      } else {
        log('Error fetching project statuses: ${response.statusCode}');
      }
    } catch (e, stacktrace) {
      log('Exception in fetchProjectStatuses: $e\n$stacktrace');
    }
  }

  // Get aggregated status for a floor based on all flats in that floor
  String getFloorStatus(dynamic floor) {
    final floorId = floor.id;
    if (floorId == null) return 'other';

    // Check if this floor has any flats with status
    final flatStatus = floorStatusMap[floorId];
    if (flatStatus != null) {
      return flatStatus;
    }

    return 'other';
  }

  Future<void> fetchTower(String projectID) async {
    try {
      loadingTowers.value = true;
      String url =
          "${ApplicationUrl.towerByProject}buildings/by_project/$projectID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final towers =
            (parsed as List).map((v) => TowerModel.fromJson(v)).toList();
        towerList.value = towers;

        // Save to Hive
        final box = Hive.box<TowerModel>('towersBox');
        await box.clear();
        for (var tower in towers) {
          await box.add(tower);
        }

        loadingTowers.value = false;

        for (final t in towerList) {
          final tid = t.id?.toString();
          if (tid == null) continue;
          fetchLevel(tid);
        }
      } else {
        _loadOfflineTowers();
        loadingTowers.value = false;
      }
    } catch (e) {
      _loadOfflineTowers();
      loadingTowers.value = false;
    }
  }

  Future<void> fetchLevel(String towerID) async {
    if ((towerFloors[towerID]?.isNotEmpty ?? false) ||
        loadingFloors[towerID] == true) {
      return;
    }

    loadingFloors[towerID] = true;

    if (await _loadOfflineFloors(towerID)) {
      loadingFloors[towerID] = false;
      return;
    }

    try {
      String url = "${ApplicationUrl.levelByFlat}$towerID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final levels =
            (parsed as List).map((v) => FlatLevelModel.fromJson(v)).toList();
        towerFloors[towerID] = levels;

        // Save to Hive
        final box = Hive.box<List>('towerFloorsBox');
        await box.put(towerID, levels);
        log("Saved ${levels.length} floors for tower $towerID to offline storage");
      } else {
        log("API Error: ${response.statusCode} for tower $towerID");
        if (!towerFloors.containsKey(towerID)) {
          towerFloors[towerID] = [];
        }
      }
    } catch (e) {
      log("Fetch level error for tower $towerID: $e");
      if (!towerFloors.containsKey(towerID)) {
        towerFloors[towerID] = [];
      }
    } finally {
      loadingFloors[towerID] = false;
    }
  }

  void _loadOfflineTowers() {
    try {
      final box =
          Hive.box<TowerModel>('towersBox'); // assume box is already opened!
      towerList.value = box.values.toList();
      log("Loaded ${towerList.length} towers from offline storage");

      for (final t in towerList) {
        final tid = t.id?.toString();
        if (tid == null) continue;
        if (!towerFloors.containsKey(tid)) {
          _loadOfflineFloors(tid);
        }
      }
    } catch (e) {
      log("Error loading offline towers: $e");
      towerList.value = [];
    }
  }

  Future<bool> _loadOfflineFloors(String towerID) async {
    try {
      final box =
          Hive.box<List>('towerFloorsBox'); // assume box is already opened!

      // Direct hit with string key
      if (box.containsKey(towerID)) {
        final floorsRaw = box.get(towerID);
        if (floorsRaw != null) {
          List<FlatLevelModel> floors =
              (floorsRaw as List).map<FlatLevelModel>((item) {
            if (item is FlatLevelModel) {
              return item;
            } else if (item is Map) {
              return FlatLevelModel.fromJson(Map<String, dynamic>.from(item));
            } else {
              throw Exception("Unexpected floor item type ${item.runtimeType}");
            }
          }).toList();

          towerFloors[towerID] = floors;
          log("Loaded ${floors.length} floors for tower $towerID from offline storage");
          return true;
        }
      }

      // Fallback: some older caches may have non-String keys (e.g., int)
      for (final k in box.keys) {
        if (k.toString() == towerID) {
          final floorsRaw = box.get(k);
          if (floorsRaw != null) {
            List<FlatLevelModel> floors =
                (floorsRaw as List).map<FlatLevelModel>((item) {
              if (item is FlatLevelModel) {
                return item;
              } else if (item is Map) {
                return FlatLevelModel.fromJson(Map<String, dynamic>.from(item));
              } else {
                throw Exception(
                    "Unexpected floor item type ${item.runtimeType}");
              }
            }).toList();

            towerFloors[towerID] = floors;
            log("Loaded ${floors.length} floors for tower $towerID from offline storage (normalized key)");
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      log("Error loading offline floors for tower $towerID: $e");
      return false;
    }
  }

  Future<void> _loadAllOfflineFloors() async {
    try {
      final box =
          Hive.box<List>('towerFloorsBox'); // assume box is already opened!
      for (final key in box.keys) {
        final floorsRaw = box.get(key);
        if (floorsRaw != null) {
          List<FlatLevelModel> floors =
              (floorsRaw as List).map<FlatLevelModel>((item) {
            if (item is FlatLevelModel) {
              return item;
            } else if (item is Map) {
              return FlatLevelModel.fromJson(Map<String, dynamic>.from(item));
            } else {
              throw Exception("Unexpected floor item type ${item.runtimeType}");
            }
          }).toList();

          final idStr = key.toString();
          towerFloors[idStr] = floors;

          // Migrate old int keys to string to standardize storage
          if (key is! String) {
            try {
              if (!box.containsKey(idStr)) {
                await box.put(idStr, floors);
              }
              await box.delete(key);
            } catch (_) {
              // ignore migration errors
            }
          }
        }
      }
      log("Loaded offline floors for ${towerFloors.length} towers");
    } catch (e) {
      log("Error loading all offline floors: $e");
    }
  }

  Future<void> clearOfflineData() async {
    try {
      final towersBox =
          Hive.box<TowerModel>('towersBox'); // assume already opened
      final floorsBox =
          Hive.box<List>('towerFloorsBox'); // assume already opened
      await towersBox.clear();
      await floorsBox.clear();
      towerList.clear();
      towerFloors.clear();
      loadingFloors.clear();
    } catch (e) {
      log("Error clearing offline data: $e");
    }
  }

  //Tower Controller

  final RxMap<int, int> selectedOptionIds = <int, int>{}.obs;
  final RxMap<int, String> remarks = <int, String>{}.obs;
  final RxMap<int, bool> loading = <int, bool>{}.obs;
  bool isLoading(int itemId) => loading[itemId] ?? false;
  int? selectedOptionId(int itemId) => selectedOptionIds[itemId];

  void setRemark(int itemId, String value) {
    remarks[itemId] = value;
  }

  final RxMap<int, List<File>> images = <int, List<File>>{}.obs;

  final RxSet<int> submittedItemIds = <int>{}.obs;

  void selectOption({
    required int itemId,
    required int optionId,
  }) {
    selectedOptionIds[itemId] = optionId;
  }

  Future<void> submitAnswer({
    required int itemId,
  }) async {
    final optionId = selectedOptionIds[itemId];
    if (optionId == null) return;

    loading[itemId] = true;
    showToastDialog(msg: "Please wait...");

    // Prepare fields for multipart request
    Map<String, String> fields = {
      "checklist_item_id": itemId.toString(),
      "role": "checker",
      "option_id": optionId.toString(),
      "check_remark": remarks[itemId] ?? "",
    };

    // Prepare files (if any)
    final files = images[itemId] ?? [];
    List<String> fileFieldNames = List.filled(
        files.length, 'checker_media_multi'); // all files use same field name

    try {
      String url = ApplicationUrl.submitSchedule;

      // Use your custom API call for multipart/form-data
      final response = await patchHttpTokenAttachments(
        url,
        fields,
        files,
        fileFieldNames,
      );

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        showToastDialog(msg: "Answer Submitted Successfully!");
        submittedItemIds.add(itemId);
        remarks.remove(itemId);
        images.remove(itemId); // clear uploaded images
      } else {
        showToastDialog(
            msg: "Failed to submit. Status: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error: ${e.toString()}");
    } finally {
      loading[itemId] = false;
    }
  }

  Future<void> submitMakerAnswer({
    required int itemId,
  }) async {
    loading[itemId] = true;
    showToastDialog(msg: "Please wait...");

    try {
      String url = "${ApplicationUrl.baseUrlCheckList}done-maker/";

      // Prepare fields
      Map<String, String> fields = {
        'checklist_item_id': itemId.toString(),
        'maker_remark': remarks[itemId] ?? "",
        'remark': remarks[itemId] ?? "",
      };

      // Prepare files
      List<File> files = images[itemId] ?? [];
      List<String> fileFieldNames = List.filled(
          files.length, 'maker_media_multi'); // all files use same field name

      // Use your custom API call
      var response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      // Check response
      if (response.statusCode == 200 || response.statusCode == 201) {
        _handleSuccess(itemId);
        images.remove(itemId);
        showToastDialog(msg: "Submitted successfully!");
      } else {
        showToastDialog(
            msg: "Failed to submit. Status: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error: ${e.toString()}");
    } finally {
      loading[itemId] = false;
    }
  }

  void _handleSuccess(int itemId) {
    showToastDialog(msg: "Submitted");
    submittedItemIds.add(itemId);
    remarks.remove(itemId);
    selectedOptionIds.remove(itemId);
  }

  var role = "".obs;

  Future<void> fetchTowerChecklistData({
    required String projectId,
    required String towerId,
    required String buildingId,
    required String phaseId,
  }) async {
    final key = towerId.toString();
    try {
      role.value = await LocalPreference.getRole();
      towerNotificationLoading[key] = true;
      final url = "${ApplicationUrl.baseUrl}checklists/transfer-getchchklist/"
          "?project_id=$projectId"
          "&tower_id=$towerId"
          "&building_id=$buildingId"
          "&phase_id=$phaseId"
          "&role_id=$role"
          "&limit=50"
          "&offset=0";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (role.value.trim().toLowerCase() == "intializer" ||
            role.value.trim().toLowerCase() == "maker") {
          initializerList.value = (jsonData['results'] as List)
              .map((e) => Checklist.fromJson(e))
              .toList();
        }
        final model = CheckListModelCSM.fromJson(jsonData);
        towerChecklistResponse[key] = model;
        towerNotificationCount[key] = model.count ?? 0;
      } else {
        _setEmptyTowerChecklist(towerId);
      }
    } catch (e) {
      _setEmptyTowerChecklist(towerId);
    } finally {
      towerNotificationLoading[key] = false;
    }
  }

  void _setEmptyTowerChecklist(String towerId) {
    final key = towerId.toString();
    towerChecklistResponse[key] = CheckListModelCSM(
      count: 0,
      results: [],
      userGeneratedChecklists: [],
    );
    towerNotificationCount[key] = 0;
  }

  var initializerList = <Checklist>[].obs;
  final RxSet<String> initializedChecklistIds = <String>{}.obs;

  Future<void> fetchInitializerData(
      String projectID, String towerID, String phaseID, String levelID) async {
    try {
      final role = await LocalPreference.getRole();
      final response = await getHttp(
          "${ApplicationUrl.baseUrlCheckList}transfer-getchchklist/?project_id=$projectID&tower_id=$towerID&building_id=$towerID&limit=50&offset=0&role_id=$role&phase_id=$phaseID&level_id=$levelID");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> initializeChecklist(String checklistId) async {
    try {
      showToastDialog(msg: "please wait...");
      final body = jsonEncode({});

      final response = await postHttp(
        "${ApplicationUrl.baseUrlCheckList}start-checklist/$checklistId/",
        body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Checklist Initialized");
        initializedChecklistIds.add(checklistId);
      } else {
        showToastDialog(msg: "${response.statusCode} Something went wrong");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    }
  }

  var initContext = Rxn<InitContextModel>();

  Future<void> fetchInitConTText(
      {required String projectID,
      required String phaseID,
      required String towerID}) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}init-context/?project_id=$projectID&phase_id=$phaseID&building_id=$towerID&tower_id=$towerID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        initContext.value = InitContextModel.fromJson(parsed);
        if (initContext.value?.message == "Template found") {
          await createLiveCheckList(
            projectID: projectID,
            purposeID: initContext.value?.purposeId.toString() ?? "",
            phaseID: phaseID,
            stageID: initContext.value?.stageId.toString() ?? "",
            buildingID: initContext.value?.buildingId.toString() ?? "",
          );
        }
      } else {
        log("${response.statusCode}");
      }
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> createLiveCheckList({
    required String projectID,
    required String purposeID,
    required String phaseID,
    required String stageID,
    required String buildingID,
  }) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}create-live-checklist-from-template/";
      final body = {
        "building_id": buildingID,
        "flat_id": null,
        "level_id": null,
        "phase_id": phaseID,
        "project_id": projectID,
        "purpose_id": purposeID,
        "room_id": null,
        "stage_id": stageID,
        "tower_id": buildingID,
        "zone_id": null
      };
      final response = await postHttpToken(url, jsonEncode(body));
      if (response.statusCode == 201) {
      } else {}
    } catch (e) {}
  }

  Future<void> initializeChecklistItem({
    required String checklistId,
    required String itemId,
  }) async {
    try {
      showToastDialog(msg: "please wait...");
      final body = jsonEncode({});

      final response = await postHttp(
        "${ApplicationUrl.baseUrlCheckList}start-checklist-item/$checklistId/$itemId/",
        body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Question Initialized");

        final checklistIndex = initializerList.indexWhere(
          (c) => c.id.toString() == checklistId,
        );

        if (checklistIndex != -1) {
          final checklist = initializerList[checklistIndex];
          final updatedItems = checklist.items?.map((item) {
            if (item.id.toString() == itemId) {
              return Items(
                id: item.id,
                title: item.title,
                description: item.description,
                status: "in_progress",
                options: item.options,
                submissions: item.submissions,
              );
            }
            return item;
          }).toList();

          initializerList[checklistIndex] = Checklist(
            id: checklist.id,
            name: checklist.name,
            status: checklist.status,
            items: updatedItems,
          );

          initializerList.refresh();
        }
      } else {
        showToastDialog(msg: "${response.statusCode} Something went wrong");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    }
  }
}
