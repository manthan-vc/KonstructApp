// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Project imports:
import '../../../../../apiServices/core_http.dart';
import '../../../../../constant/application_url.dart';
import '../../../../../sessions/local_preference.dart';
import '../../../../../widget/toast_dialog.dart';
import '../../../../checklist/model/check_list_model_csm.dart';
import '../../../../checklist/model/init_context_model.dart' hide Items;
import '../../../../project/model/phase_model.dart';
import '../../../../project/model/tower_model.dart';
import '../../NewHoto/hotoModuleModel.dart';

class NewHotoController extends GetxController {
  var towerList = <TowerModel>[].obs;

  var role = "".obs;
  var towerChecklistResponse = <String, CheckListModelCSM>{}.obs;
  var towerNotificationCount = <String, int>{}.obs;
  var towerNotificationLoading = <String, bool>{}.obs;
  var towerChecklistPhase = <PhaseModel>[].obs;
  var selectedTowerPhase = <String, int>{}.obs;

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
        jsonDecode(response.body);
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
      final role = await LocalPreference.getRole();
      String url = "${ApplicationUrl.baseUrlCheckList}done-maker/";

      // Prepare fields
      Map<String, String> fields = {
        'checklist_item_id': itemId.toString(),
        'role': role,
        'role_id': role,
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

  Future<void> fetchTowerChecklistData({
    required String towerId,
    required String buildingId,
    required String phaseId,
  }) async {
    final key = towerId.toString();
    try {
      role.value = await LocalPreference.getRole();
      final projectID = await LocalPreference.getSelectedProject();
      towerNotificationLoading[key] = true;
      final url = "${ApplicationUrl.baseUrl}checklists/transfer-getchchklist/"
          "?project_id=${projectID?.projectId.toString() ?? ""}"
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
        jsonDecode(response.body);
      }
    } catch (e) {
      log("Error fetching initializer data: $e");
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
      {required String phaseID, required String towerID}) async {
    try {
      final projectID = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.baseUrlCheckList}init-context/?project_id=${projectID?.projectId.toString() ?? ""}&phase_id=$phaseID&building_id=$towerID&tower_id=$towerID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        initContext.value = InitContextModel.fromJson(parsed);
        if (initContext.value?.message == "Template found") {
          await createLiveCheckList(
            projectID: projectID?.projectId.toString() ?? "",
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
        log("Checklist created successfully");
      }
    } catch (e) {
      log("Error creating live checklist: $e");
    }
  }

  var loadingTowers = false.obs;
  Future<void> fetchTower() async {
    try {
      loadingTowers.value = true;
      final projectID = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.towerByProject}buildings/by_project/${projectID?.projectId.toString() ?? ""}/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final towers =
            (parsed as List).map((v) => TowerModel.fromJson(v)).toList();
        towerList.value = towers;
        loadingTowers.value = false;
      } else {
        loadingTowers.value = false;
      }
    } catch (e) {
      loadingTowers.value = false;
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
      }
    } catch (e) {
      log("Error fetching phases: $e");
    } finally {
      loadingPhases.value = false;
    }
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
        // return true;
      } else {
        showToastDialog(msg: "${response.statusCode} Something went wrong");
        // return false;
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
      // return false;
    }
  }

  // ─── HOTO Vibe Checklists API & Business Logic ───────────────────────────
  static const String baseHotoAppUrl =
      "https://app.vibecopilot.ai/apps/checklist";

  static Future<String> getDynamicHotoUrl() async {
    final token = await LocalPreference.getAccessToken();
    final project = await LocalPreference.getSelectedProject();
    final siteId = project?.projectId?.toString() ?? "";
    return "$baseHotoAppUrl?token=$token&siteId=$siteId";
  }

  static const List<String> frequencyOptions = [
    "Hourly",
    "Daily",
    "Weekly",
    "Monthly",
    "Quarterly",
    "Half Yearly",
    "Yearly",
  ];

  var isHotoLoading = false.obs;
  var isHotoLoadingMore = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  var totalEntries = 0.obs;
  var hasNextPage = true.obs;
  var hotoChecklists = <HotoChecklist>[].obs;
  var hotoModuleData = Rxn<HotoModuleModel>();
  var hotoGenericGroups = <GenericInfoModel>[].obs;
  var selectedHotoGroupId = Rxn<int>();
  var selectedHotoFrequency = Rxn<String>();
  var hotoSearchQuery = "".obs;

  String currentToken = "";
  String currentSiteId = "";
  final int perPage = 15;

  List<HotoChecklist> get filteredChecklists {
    final list = hotoChecklists;
    final query = hotoSearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) return list;

    return list.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.groupName.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query) ||
          item.assetName.toLowerCase().contains(query) ||
          item.softServiceName.toLowerCase().contains(query) ||
          item.assignedToName.toLowerCase().contains(query) ||
          item.status.toLowerCase().contains(query) ||
          item.ctype.toLowerCase().contains(query);
    }).toList();
  }

  int get totalOverdueCount {
    return filteredChecklists.fold<int>(
      0,
      (sum, item) {
        final isOverdue = item.status.trim().toLowerCase() == 'overdue' ? 1 : 0;
        return sum + (item.disabledSummary?.overdue ?? isOverdue);
      },
    );
  }

  void setHotoCategory(int? groupId) {
    if (groupId == null || groupId == 0) {
      selectedHotoGroupId.value = null;
    } else {
      selectedHotoGroupId.value = groupId;
    }
    fetchHotoVibeChecklists(page: 1, isRefresh: true);
  }

  void setHotoFrequency(String? frequency) {
    if (frequency == null ||
        frequency.isEmpty ||
        frequency == "Select Frequency") {
      selectedHotoFrequency.value = null;
    } else {
      selectedHotoFrequency.value = frequency;
    }
    fetchHotoVibeChecklists(page: 1, isRefresh: true);
  }

  void setSelectedHotoGroup(int? groupId) {
    setHotoCategory(groupId);
  }

  void updateHotoSearchQuery(String query) {
    hotoSearchQuery.value = query;
  }

  void clearSearchQuery() {
    hotoSearchQuery.value = "";
  }

  Future<void> initHotoChecklists({String? url}) async {
    if (url != null && url.isNotEmpty) {
      await fetchHotoFromUrl(url);
    } else {
      final loginToken = await LocalPreference.getAccessToken();
      final project = await LocalPreference.getSelectedProject();
      String dynamicSiteId = project?.projectId?.toString() ?? "";
      if (dynamicSiteId.isEmpty) {
        final accessList = await LocalPreference.getAccessList();
        if (accessList != null &&
            accessList.isNotEmpty &&
            accessList.first.projectId != null) {
          dynamicSiteId = accessList.first.projectId.toString();
        }
      }
      currentToken = loginToken;
      currentSiteId = dynamicSiteId;
      await fetchHotoVibeChecklists(page: 1, isRefresh: true);
    }
  }

  Future<void> refreshHotoChecklists() async {
    await fetchHotoVibeChecklists(page: 1, isRefresh: true);
  }

  Future<void> fetchHotoFromUrl(String fullUrl) async {
    try {
      final uri = Uri.parse(fullUrl);
      final token = uri.queryParameters['token'];
      final siteId =
          uri.queryParameters['siteId'] ?? uri.queryParameters['site_id'];

      final loginToken = await LocalPreference.getAccessToken();
      final project = await LocalPreference.getSelectedProject();
      String dynamicSiteId = project?.projectId?.toString() ?? "";
      if (dynamicSiteId.isEmpty) {
        final accessList = await LocalPreference.getAccessList();
        if (accessList != null &&
            accessList.isNotEmpty &&
            accessList.first.projectId != null) {
          dynamicSiteId = accessList.first.projectId.toString();
        }
      }

      currentToken = (token != null && token.isNotEmpty) ? token : loginToken;
      currentSiteId =
          (siteId != null && siteId.isNotEmpty) ? siteId : dynamicSiteId;
      await fetchHotoVibeChecklists(page: 1, isRefresh: true);
    } catch (e) {
      log("Error parsing URL: $e");
      await fetchHotoVibeChecklists(page: 1, isRefresh: true);
    }
  }

  Future<void> fetchHotoVibeChecklists({
    int page = 1,
    bool isRefresh = false,
    String? token,
    String? siteId,
  }) async {
    if (token != null && token.isNotEmpty) currentToken = token;
    if (siteId != null && siteId.isNotEmpty) currentSiteId = siteId;

    if (currentToken.isEmpty) {
      currentToken = await LocalPreference.getAccessToken();
    }
    if (currentSiteId.isEmpty) {
      final project = await LocalPreference.getSelectedProject();
      if (project?.projectId != null) {
        currentSiteId = project!.projectId.toString();
      } else {
        final accessList = await LocalPreference.getAccessList();
        if (accessList != null &&
            accessList.isNotEmpty &&
            accessList.first.projectId != null) {
          currentSiteId = accessList.first.projectId.toString();
        }
      }
    }

    final useToken = currentToken;
    final useSiteId = currentSiteId;

    if (page == 1) {
      isHotoLoading.value = true;
      if (isRefresh) {
        hotoChecklists.clear();
      }
    } else {
      isHotoLoadingMore.value = true;
    }

    try {
      final todayDate = DateTime.now().toIso8601String().split('T').first;
      var activitiesUrl =
          "https://admin.vibecopilot.ai/activities.json?page=$page&per_page=$perPage&q%5Bstatus_in%5D%5B%5D=pending&q%5Bstatus_in%5D%5B%5D=overdue&q%5Bstart_time_gteq%5D=$todayDate&token=$useToken&site_id=$useSiteId";

      if (selectedHotoGroupId.value != null && selectedHotoGroupId.value! > 0) {
        activitiesUrl +=
            "&q%5Bchecklist_group_id_eq%5D=${selectedHotoGroupId.value}";
      }

      if (selectedHotoFrequency.value != null &&
          selectedHotoFrequency.value!.isNotEmpty &&
          selectedHotoFrequency.value != "Select Frequency") {
        final freqParam = selectedHotoFrequency.value!
            .trim()
            .toLowerCase()
            .replaceAll(' ', '_');
        activitiesUrl += "&q%5Bchecklist_frequency_eq%5D=$freqParam";
      }

      if (hotoSearchQuery.value.trim().isNotEmpty) {
        final query = Uri.encodeComponent(hotoSearchQuery.value.trim());
        activitiesUrl += "&q%5Bchecklist_name_cont%5D=$query";
      }

      final response = await http.get(
        Uri.parse(activitiesUrl),
        headers: {
          "Accept": "application/json, text/plain, */*",
          "Content-Type": "application/json",
          "Authorization": useToken,
        },
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final model = HotoModuleModel.fromJson(decoded);
          hotoModuleData.value = model;
          currentPage.value = model.currentPage > 0 ? model.currentPage : page;
          totalPages.value = model.totalPages;
          totalEntries.value = model.totalEntries;
          hasNextPage.value = currentPage.value < totalPages.value;

          if (page == 1) {
            hotoChecklists.value = model.checklists;
          } else {
            hotoChecklists.addAll(model.checklists);
          }
        }
      } else {
        showToastDialog(
            msg: "Failed to load checklists (${response.statusCode})");
      }

      // 2. Fetch ChecklistGroup categories asynchronously on first page load
      if (hotoGenericGroups.isEmpty) {
        _fetchGenericGroups(useToken, useSiteId);
      }
    } catch (e) {
      log("Error fetching HOTO checklists: $e");
      showToastDialog(msg: "Error: $e");
    } finally {
      isHotoLoading.value = false;
      isHotoLoadingMore.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (isHotoLoading.value || isHotoLoadingMore.value || !hasNextPage.value) {
      return;
    }
    await fetchHotoVibeChecklists(page: currentPage.value + 1);
  }

  Future<void> _fetchGenericGroups(String token, String siteId) async {
    try {
      final groupsUrl =
          "https://admin.vibecopilot.ai/generic_infos.json?token=$token&q%5Binfo_type_eq%5D=ChecklistGroup&site_id=$siteId";
      final groupsResponse = await http.get(
        Uri.parse(groupsUrl),
        headers: {
          "Accept": "application/json, text/plain, */*",
          "Authorization": token,
        },
      );
      if (groupsResponse.statusCode == 200) {
        final groupsDecoded = jsonDecode(groupsResponse.body);
        if (groupsDecoded is List) {
          final parsedGroups = GenericInfoModel.fromJsonList(groupsDecoded);
          hotoGenericGroups.value = parsedGroups
              .where((g) => g.name.isNotEmpty && g.name != "null")
              .toList();
        }
      }
    } catch (e) {
      log("Error fetching generic groups: $e");
    }
  }
}
