// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import 'new_safety_observation_model.dart';

class NewSafetyObservationController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;

  final Rx<SafetyObservationSummaryModel> summary =
      SafetyObservationSummaryModel().obs;
  final Rx<SafetyObservationPaginationModel> serverPagination =
      SafetyObservationPaginationModel().obs;
  final RxList<SafetyObservationItemModel> allObservations =
      <SafetyObservationItemModel>[].obs;

  // Selected tab: 'rectification', 'review', 'all'
  final RxString selectedTab = 'rectification'.obs;
  final RxString searchQuery = ''.obs;
  final RxString selectedRiskFilter = 'All'.obs;
  final RxString selectedCategoryFilter = 'All'.obs;

  // Infinite Scroll / Lazy Load Pagination
  final RxInt displayedItemCount = 10.obs;
  final int pageSize = 10;

  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  int selectedProjectId = 174;
  int selectedOrgId = 201;
  String selectedActiveRole = 'CHECKER';
  final RxString userRole = 'CHECKER'.obs;

  bool get isChecker {
    final role = userRole.value.toUpperCase().trim();
    return role.contains('CHECKER');
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    loadContextAndFetch();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (scrollController.hasClients) {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 250) {
        loadMoreItems();
      }
    }
  }

  Future<void> loadContextAndFetch({bool isRefresh = false}) async {
    try {
      final savedProject = await LocalPreference.getSelectedProject();
      if (savedProject != null && savedProject.projectId != null) {
        selectedProjectId = savedProject.projectId!;
      } else {
        final accessList = await LocalPreference.getAccessList();
        if (accessList != null &&
            accessList.isNotEmpty &&
            accessList.first.projectId != null) {
          selectedProjectId = accessList.first.projectId!;
        }
      }

      final org = await LocalPreference.getOrg();
      if (org > 0) {
        selectedOrgId = org;
      }

      final role = await LocalPreference.getRole();
      if (role.trim().isNotEmpty) {
        selectedActiveRole = role.trim();
        userRole.value = role.trim();
      }
    } catch (e) {
      log("Error resolving user context: $e");
    }

    await fetchObservations(isRefresh: isRefresh);
  }

  Future<void> fetchObservations({bool isRefresh = false}) async {
    if (isRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = '';

    try {
      final url =
          "${ApplicationUrl.baseUrlCheckList}safety/observations/?paginate=false&template_type=OBSERVATION&assigned_to_me=true&project_id=$selectedProjectId&org_id=$selectedOrgId&page_size=100&active_role=$selectedActiveRole";
      log("Fetching Safety Observations from: $url");

      final response = await getHttp(url);
      log("Safety Observations API Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final dynamic parsed = jsonDecode(response.body);

        if (parsed is Map<String, dynamic>) {
          if (parsed['summary'] != null) {
            summary.value = SafetyObservationSummaryModel.fromJson(
                parsed['summary'] as Map<String, dynamic>);
          }

          if (parsed['pagination'] != null) {
            serverPagination.value = SafetyObservationPaginationModel.fromJson(
                parsed['pagination'] as Map<String, dynamic>);
          }

          if (parsed['results'] is List) {
            final List<SafetyObservationItemModel> list = [];
            for (final item in parsed['results']) {
              if (item is Map<String, dynamic>) {
                list.add(SafetyObservationItemModel.fromJson(item));
              }
            }
            allObservations.assignAll(list);
          }
        } else if (parsed is List) {
          final List<SafetyObservationItemModel> list = [];
          for (final item in parsed) {
            if (item is Map<String, dynamic>) {
              list.add(SafetyObservationItemModel.fromJson(item));
            }
          }
          allObservations.assignAll(list);
        }

        // Reset display count on fresh fetch
        displayedItemCount.value = pageSize;
        if (isRefresh) {
          showToastDialog(msg: "Data refreshed successfully");
        }
      } else if (response.statusCode == 401) {
        errorMessage.value = "Session expired. Please log in again.";
        showToastDialog(msg: "Session expired");
      } else {
        errorMessage.value =
            "Failed to load observations (${response.statusCode})";
        showToastDialog(msg: "Failed to load safety observations");
      }
    } catch (e) {
      log("Error fetching safety observations: $e");
      errorMessage.value = "Error fetching safety observations: $e";
      showToastDialog(msg: "Failed to refresh observations");
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  // ─── Filtered Lists ───────────────────────────────────────────
  List<SafetyObservationItemModel> get pendingRectificationList {
    return allObservations
        .where((item) =>
            item.status.toUpperCase() == 'PENDING_MAKER' ||
            item.status.toUpperCase() == 'PENDING_CONTRACTOR_MAKER' ||
            item.status.toUpperCase() == 'PENDING_RECTIFICATION' ||
            item.status.toUpperCase() == 'PENDING_RE_RECTIFICATION')
        .toList();
  }

  List<SafetyObservationItemModel> get pendingReviewList {
    return allObservations
        .where((item) =>
            item.status.toUpperCase() == 'PENDING_CHECKER' ||
            item.status.toUpperCase() == 'PENDING_CONTRACTOR_CHECKER' ||
            item.status.toUpperCase() == 'PENDING_REVIEW' ||
            item.status.toUpperCase() == 'SUBMITTED_FOR_REVIEW')
        .toList();
  }

  List<SafetyObservationItemModel> get filteredObservations {
    List<SafetyObservationItemModel> baseList;
    if (selectedTab.value == 'rectification') {
      baseList = pendingRectificationList;
    } else if (selectedTab.value == 'review') {
      baseList = pendingReviewList;
    } else {
      baseList = allObservations;
    }

    // Filter by Risk
    if (selectedRiskFilter.value != 'All') {
      final rFilter = selectedRiskFilter.value.toLowerCase();
      baseList = baseList.where((item) {
        final r = item.risk.toLowerCase();
        return r.contains(rFilter);
      }).toList();
    }

    // Filter by Category (Unsafe Act / Unsafe Condition)
    if (selectedCategoryFilter.value != 'All') {
      final cFilter = selectedCategoryFilter.value.toLowerCase();
      baseList = baseList.where((item) {
        final cat = item.unsafeActConditionCategory.toLowerCase();
        return cat.contains(cFilter);
      }).toList();
    }

    // Filter by Search Query
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      baseList = baseList.where((item) {
        final reportNo = item.reportNumber.toLowerCase();
        final obsNo = item.observationNo?.toString().toLowerCase() ?? '';
        final contractor = item.contractorName.toLowerCase();
        final location = item.locationCombined.toLowerCase();
        final wing = item.wing.toLowerCase();
        final desc = item.unsafeActConditionDescription.toLowerCase();
        final currentlyWith = item.currentlyWith.toLowerCase();
        final category = item.unsafeActConditionCategory.toLowerCase();
        final risk = item.risk.toLowerCase();

        return reportNo.contains(query) ||
            obsNo.contains(query) ||
            contractor.contains(query) ||
            location.contains(query) ||
            wing.contains(query) ||
            desc.contains(query) ||
            currentlyWith.contains(query) ||
            category.contains(query) ||
            risk.contains(query);
      }).toList();
    }

    return baseList;
  }

  // ─── Infinite Scroll Pagination ───────────────────────────────
  int get totalFilteredCount => filteredObservations.length;

  bool get hasMoreItems => displayedItemCount.value < totalFilteredCount;

  List<SafetyObservationItemModel> get pagedObservations {
    final list = filteredObservations;
    if (list.isEmpty) return [];
    return list.take(displayedItemCount.value).toList();
  }

  Future<void> loadMoreItems() async {
    if (isLoadingMore.value ||
        !hasMoreItems ||
        isLoading.value ||
        isRefreshing.value) {
      return;
    }
    isLoadingMore.value = true;
    await Future.delayed(const Duration(milliseconds: 250));
    final total = filteredObservations.length;
    displayedItemCount.value =
        (displayedItemCount.value + pageSize).clamp(0, total);
    isLoadingMore.value = false;
  }

  void changeTab(String tab) {
    if (selectedTab.value != tab) {
      selectedTab.value = tab;
      displayedItemCount.value = pageSize;
      _scrollToTop();
    }
  }

  void toggleRiskFilter(String risk) {
    if (selectedRiskFilter.value == risk) {
      selectedRiskFilter.value = 'All';
    } else {
      selectedRiskFilter.value = risk;
    }
    displayedItemCount.value = pageSize;
    _scrollToTop();
  }

  void toggleCategoryFilter(String category) {
    if (selectedCategoryFilter.value == category) {
      selectedCategoryFilter.value = 'All';
    } else {
      selectedCategoryFilter.value = category;
    }
    displayedItemCount.value = pageSize;
    _scrollToTop();
  }

  void clearAllFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedRiskFilter.value = 'All';
    selectedCategoryFilter.value = 'All';
    displayedItemCount.value = pageSize;
    _scrollToTop();
  }

  void _scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
}
