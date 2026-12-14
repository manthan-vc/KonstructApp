// ignore_for_file: file_names

// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/NewHoto/hotoModuleModel.dart';
import 'package:konstruct/widget/toast_dialog.dart';

class NewHotoController extends GetxController {
  // ─── API Configuration & Static Data ───────────────────────────────────────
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

  // ─── Reactive State Variables ──────────────────────────────────────────────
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

  // ─── Computed Getters ──────────────────────────────────────────────────────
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

  // ─── Filter & Search Mutators ──────────────────────────────────────────────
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

  void updateHotoSearchQuery(String query) {
    hotoSearchQuery.value = query;
  }

  void clearSearchQuery() {
    hotoSearchQuery.value = "";
  }

  // ─── Initialization & Refresh ──────────────────────────────────────────────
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

  // ─── API: Fetch Paginated Checklists ────────────────────────────────────────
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

      // Fetch categories on first load if not already loaded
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

  // ─── API: Next Page Pagination ─────────────────────────────────────────────
  Future<void> loadNextPage() async {
    if (isHotoLoading.value || isHotoLoadingMore.value || !hasNextPage.value) {
      return;
    }
    await fetchHotoVibeChecklists(page: currentPage.value + 1);
  }

  // ─── API: Fetch ChecklistGroup Categories ──────────────────────────────────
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
