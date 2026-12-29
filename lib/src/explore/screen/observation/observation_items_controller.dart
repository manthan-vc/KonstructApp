// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/profile/controller/schedule_controller.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';
import 'observation_item_model.dart';

class ObservationItemsController extends GetxController {
  var isLoading = false.obs;
  var observationItems = <ObservationItemModel>[].obs;
  var errorMessage = ''.obs;
  var isChecker = false.obs;

  var selectedProjectId = ''.obs;
  var selectedProjectName = ''.obs;
  var availableProjects = <Accesses>[].obs;

  var searchQuery = ''.obs;
  var selectedStatusFilter = 'All'.obs;

  // Pagination State
  var currentPage = 1.obs;
  var pageSize = 12.obs;
  var hasMore = true.obs;
  var isLoadingMore = false.obs;
  var apiTotalCount = 0.obs;

  int get totalCount =>
      apiTotalCount.value > 0 ? apiTotalCount.value : observationItems.length;

  int get openCount => observationItems.where((e) {
        final s = e.status.toLowerCase();
        return s == 'open' || s == 'pending' || s.contains('assigned');
      }).length;

  int get inProgressCount => observationItems.where((e) {
        final s = e.status.toLowerCase();
        return s.contains('progress') || s.contains('work');
      }).length;

  int get resolvedCount => observationItems.where((e) {
        final s = e.status.toLowerCase();
        return s.contains('resolved') || s.contains('completed');
      }).length;

  int get closedCount => observationItems.where((e) {
        final s = e.status.toLowerCase();
        return s.contains('close') || s.contains('approved');
      }).length;

  List<ObservationItemModel> get filteredObservationItems {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = selectedStatusFilter.value;

    return observationItems.where((item) {
      final s = item.status.toLowerCase();

      // Status Filter Matching
      if (filter == 'Open') {
        final isOpen = s == 'open' || s == 'pending' || s.contains('assigned');
        if (!isOpen) return false;
      } else if (filter == 'In Progress') {
        final isInProgress = s.contains('progress') || s.contains('work');
        if (!isInProgress) return false;
      } else if (filter == 'Resolved') {
        final isResolved = s.contains('resolved') || s.contains('completed');
        if (!isResolved) return false;
      } else if (filter == 'Closed') {
        final isClosed = s.contains('close') || s.contains('approved');
        if (!isClosed) return false;
      }

      // Search Query Matching
      if (query.isNotEmpty) {
        final idStr = item.id.toString().toLowerCase();
        final obsIdStr = item.observation.toString().toLowerCase();
        final checklist = item.observationHeader.checklistName.toLowerCase();
        final remark = (item.observationRemark ?? '').toLowerCase();
        final gap = (item.gapTypeName ?? item.gapType ?? '').toLowerCase();
        final project =
            (item.observationHeader.projectName ?? '').toLowerCase();
        final location = (item.observationHeader.customLocation ??
                item.observationHeader.floorName ??
                item.observationHeader.towerName ??
                '')
            .toLowerCase();

        final matches = idStr.contains(query) ||
            obsIdStr.contains(query) ||
            checklist.contains(query) ||
            remark.contains(query) ||
            gap.contains(query) ||
            project.contains(query) ||
            location.contains(query);

        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    checkUserRole();
    loadInitialProjectAndFetch();
  }

  Future<void> checkUserRole() async {
    final String role = (await LocalPreference.getRole()).trim().toUpperCase();
    if (role.contains("CHECKER")) {
      isChecker.value = true;
    } else {
      isChecker.value = false;
    }
  }

  Future<void> loadInitialProjectAndFetch() async {
    // Load available projects
    final accessList = await LocalPreference.getAccessList();
    if (accessList != null && accessList.isNotEmpty) {
      availableProjects.value = accessList;
    }

    // Load selected project
    final selectedProject = await LocalPreference.getSelectedProject();
    if (selectedProject != null) {
      selectedProjectId.value = (selectedProject.projectId ?? '').toString();
      selectedProjectName.value = selectedProject.projectName ?? '';
    } else if (availableProjects.isNotEmpty) {
      final first = availableProjects.first;
      selectedProjectId.value = (first.projectId ?? '').toString();
      selectedProjectName.value = first.projectName ?? '';
      await LocalPreference.setSelectedProject(first);
    }

    await fetchObservationItems(page: 1);
  }

  Future<void> onProjectSelected(Accesses project) async {
    selectedProjectId.value = (project.projectId ?? '').toString();
    selectedProjectName.value = project.projectName ?? '';
    await LocalPreference.setSelectedProject(project);

    if (Get.isRegistered<ScheduleController>()) {
      Get.find<ScheduleController>().selectedProject.value = project;
    }

    await fetchObservationItems(page: 1);
  }

  Future<void> fetchObservationItems({
    int page = 1,
    bool isSilent = false,
  }) async {
    final bool isLoadMore = page > 1;
    if (isLoadMore &&
        (isLoading.value || isLoadingMore.value || !hasMore.value)) {
      return;
    }
    if (!isLoadMore && isLoading.value) {
      return;
    }

    if (isLoadMore) {
      isLoadingMore.value = true;
    } else {
      currentPage.value = 1;
      hasMore.value = true;
      if (!isSilent) {
        isLoading.value = true;
      }
    }
    errorMessage.value = '';

    try {
      final queryParams = <String>[
        if (selectedProjectId.value.isNotEmpty)
          'project=${selectedProjectId.value}',
        'page=$page',
        'page_size=${pageSize.value}',
      ];
      final String url =
          '${ApplicationUrl.baseUrlCheckList}observations/?${queryParams.join('&')}';

      log('Observation Items URL: $url');
      final response = await getHttp(url);
      log('Response Status: ${response.statusCode}');
      log('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        List<dynamic> rawList = [];
        bool nextAvailable = false;
        int? totalFromApi;

        if (data is List) {
          rawList = data;
          nextAvailable = rawList.length >= pageSize.value;
        } else if (data is Map) {
          if (data.containsKey('results') && data['results'] is List) {
            rawList = data['results'];
          } else if (data.containsKey('data') && data['data'] is List) {
            rawList = data['data'];
          } else if (data.containsKey('items') && data['items'] is List) {
            rawList = [data];
          }

          if (data['count'] is int) {
            totalFromApi = data['count'] as int;
          } else if (data['total'] is int) {
            totalFromApi = data['total'] as int;
          } else if (data['total_count'] is int) {
            totalFromApi = data['total_count'] as int;
          }

          if (data.containsKey('next')) {
            nextAvailable =
                data['next'] != null && data['next'].toString().isNotEmpty;
          } else if (data.containsKey('has_next')) {
            nextAvailable = data['has_next'] == true;
          } else if (data['total_pages'] is int) {
            nextAvailable = page < (data['total_pages'] as int);
          } else {
            nextAvailable = rawList.length >= pageSize.value;
          }
        }

        List<ObservationItemModel> items = [];
        for (var obs in rawList) {
          if (obs is Map<String, dynamic>) {
            if (obs.containsKey('items') &&
                obs['items'] is List &&
                (obs['items'] as List).isNotEmpty) {
              for (var subItem in obs['items']) {
                if (subItem is Map<String, dynamic>) {
                  Map<String, dynamic> merged =
                      Map<String, dynamic>.from(subItem);
                  merged['observation_header'] = obs;
                  merged['observation'] =
                      obs['id'] ?? subItem['observation'] ?? subItem['id'] ?? 0;
                  items.add(ObservationItemModel.fromJson(merged));
                }
              }
            } else {
              items.add(ObservationItemModel.fromJson(obs));
            }
          }
        }

        if (isLoadMore) {
          final existingIds = observationItems.map((e) => e.id).toSet();
          final newItems =
              items.where((e) => !existingIds.contains(e.id)).toList();
          observationItems.addAll(newItems);
        } else {
          observationItems.value = items;
        }

        currentPage.value = page;
        hasMore.value = nextAvailable;
        if (totalFromApi != null) {
          apiTotalCount.value = totalFromApi;
        } else if (!isLoadMore) {
          apiTotalCount.value = items.length;
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        errorMessage.value =
            'Your session has expired. Please re-login to continue.';
      } else if (response.statusCode >= 500) {
        errorMessage.value =
            'Server is currently unreachable. Please try again in a few moments.';
      } else {
        errorMessage.value =
            'Unable to load observations right now. Please try again.';
      }
    } catch (e) {
      log('Error fetching observation items: $e');
      final str = e.toString().toLowerCase();
      if (str.contains('socketexception') ||
          str.contains('failed host lookup') ||
          str.contains('network is unreachable') ||
          str.contains('clientexception') ||
          str.contains('connection refused') ||
          str.contains('connection closed') ||
          str.contains('connection reset') ||
          str.contains('handshakeexception')) {
        errorMessage.value =
            'No Internet Connection. Please check your network settings and try again.';
      } else if (str.contains('timeoutexception') ||
          str.contains('timed out')) {
        errorMessage.value =
            'Request timed out. Please check your connection and try again.';
      } else {
        errorMessage.value =
            'Something went wrong while loading observations. Please try again.';
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMoreObservationItems() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    await fetchObservationItems(page: currentPage.value + 1);
  }

  @override
  Future<void> refresh() async {
    await fetchObservationItems(page: 1);
  }

  /// Returns a hex color string for the given status
  String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'open':
        return '0xFFFFA726'; // Orange
      case 'in_progress':
      case 'in progress':
        return '0xFF42A5F5'; // Blue
      case 'completed':
      case 'resolved':
        return '0xFF66BB6A'; // Green
      case 'rejected':
        return '0xFFEF5350'; // Red
      case 'approved':
      case 'closed':
        return '0xFF78909C'; // Blue Grey
      default:
        return '0xFF9E9E9E'; // Grey
    }
  }

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;
      return '$day/$month/$year';
    } catch (e) {
      return dateString;
    }
  }

  String formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hourInt = date.hour;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = hourInt >= 12 ? 'PM' : 'AM';
      final hour12 =
          hourInt == 0 ? 12 : (hourInt > 12 ? hourInt - 12 : hourInt);
      final hourStr = hour12.toString().padLeft(2, '0');

      return '$day/$month/$year, $hourStr:$minute $period';
    } catch (e) {
      return dateString;
    }
  }
}
