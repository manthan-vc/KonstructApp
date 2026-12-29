// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/MIRForm/projects_model.dart';
import '../../../constant/application_url.dart';
import '../../profile/model/profile_model.dart';
import '../model/checklist_details_model.dart';

class ChecklistDetailsController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  Rx<ChecklistDetailsModel?> checklistDetails = Rx(null);

  // Filter observables
  var statusList = <String>[].obs;
  var activityList = <String>[].obs;
  var selectedStatus = ''.obs;
  var selectedActivity = ''.obs;
  var expandedTowerId = Rx<int?>(null);
  var selectedFloor = Rx<Floor?>(null);
  var selectedTower = Rx<Tower?>(null);

  // Project observables
  var projectId = ''.obs;
  var role = ''.obs;
  var accessList = <Accesses>[].obs;
  // var projects = <ProjectModel>[].obs;
  var isLoadingProjects = false.obs;
  var selectedProject = Rx<Accesses?>(null);
  // var selectedProject = Rx<ProjectModel?>(null);

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  void toggleTower(int? towerId) {
    if (expandedTowerId.value == towerId) {
      expandedTowerId.value = null;
      selectedFloor.value = null;
    } else {
      expandedTowerId.value = towerId;
    }
  }

  void selectFloor(Floor floor, Tower tower) {
    selectedFloor.value = floor;
    selectedTower.value = tower;
  }

  List<Unit> getFilteredUnits(Floor floor) {
    // Since floor already contains filtered units from getFilteredTowers
    return floor.units ?? [];
  }

  Future<void> loadInitialData() async {
    // Only get role from local preference
    role.value = await LocalPreference.getRole() ?? 'checker';

    // Fetch projects first
    accessList.value = await LocalPreference.getAccessList() ?? [];
    //await fetchProjects();

    // Auto-select first project from dropdown
    if (accessList.isNotEmpty) {
      selectedProject.value = accessList.first;
      projectId.value = accessList.first.projectId.toString();

      // Optionally save to local preference for future sessions

      // Fetch checklist data with auto-selected project
      await fetchChecklistDetails();
    }
  }

  Future<void> fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      final orgID = await LocalPreference.getOrg();
      if (orgID == null) {
        Fluttertoast.showToast(
          msg: 'Organization ID not found',
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }

      String url =
          '${ApplicationUrl.baseUrl}projects/projects/by_ownership/?organization_id=$orgID';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        // projects.value =data.map((json) => ProjectModel.fromJson(json)).toList();
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to load projects',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error loading projects: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoadingProjects.value = false;
    }
  }

  Future<void> updateSelectedProject(Accesses project) async {
    selectedProject.value = project;
    projectId.value = project.projectId.toString();
    await fetchChecklistDetails();
  }

  Future<void> fetchChecklistDetails() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final url =
          'https://konstruct.world/checklists/dashboard/role-units/?project_id=${projectId.value}&role=${role.value}&detail=true';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        checklistDetails.value = ChecklistDetailsModel.fromJson(data);
        populateFilterOptions();
        final filteredTowers = getFilteredTowers();
        if (filteredTowers.isNotEmpty) {
          expandedTowerId.value = filteredTowers.first.towerId;
        }
      } else {
        errorMessage.value =
            'Failed to load data. Status code: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void populateFilterOptions() {
    if (checklistDetails.value == null) return;

    Set<String> statusSet = {};
    Set<String> activitySet = {};

    for (var tower in checklistDetails.value!.tree ?? []) {
      for (var floor in tower.floors ?? []) {
        for (var unit in floor.units ?? []) {
          if (unit.status != null && unit.status!.isNotEmpty) {
            statusSet.add(unit.status!);
          }
        }
      }
    }

    statusList.value = statusSet.toList();
    statusList.sort();

    activityList.value = ['Inspection', 'Verification', 'Approval'];
  }

  Future updateStatus(String status) async {
    selectedStatus.value = status;
    // Reset selections when filter changes
    selectedFloor.value = null;
    selectedTower.value = null;
    expandedTowerId.value = null;
    final filteredTowers = getFilteredTowers();
    if (filteredTowers.isNotEmpty) {
      expandedTowerId.value = filteredTowers.first.towerId;
    }
  }

  Future<void> updateActivity(String activity) async {
    selectedActivity.value = activity;
  }

  List<Tower> getFilteredTowers() {
    if (checklistDetails.value == null ||
        checklistDetails.value!.tree == null) {
      return [];
    }

    if (selectedStatus.value.isEmpty) {
      return checklistDetails.value!.tree!;
    }

    // Filter towers that have at least one floor with matching status units
    return checklistDetails.value!.tree!
        .map((tower) {
          var filteredFloors = tower.floors
                  ?.map((floor) {
                    var filteredUnits = floor.units
                            ?.where(
                                (unit) => unit.status == selectedStatus.value)
                            .toList() ??
                        [];

                    // Create new floor with filtered units - keep original Counts object
                    return Floor(
                      floorId: floor.floorId,
                      floor: floor.floor,
                      counts: floor.counts, // Keep original Counts object
                      units: filteredUnits,
                    );
                  })
                  .where((floor) => floor.units!.isNotEmpty)
                  .toList() ??
              [];

          // Create new tower with filtered floors
          return Tower(
            towerId: tower.towerId,
            tower: tower.tower,
            floors: filteredFloors,
          );
        })
        .where((tower) => tower.floors!.isNotEmpty)
        .toList();
  }

  List<Floor> getFilteredFloors() {
    if (checklistDetails.value == null ||
        checklistDetails.value!.tree == null) {
      return [];
    }

    List<Floor> allFloors = [];
    for (var tower in checklistDetails.value!.tree!) {
      if (tower.floors != null) {
        allFloors.addAll(tower.floors!);
      }
    }

    if (selectedStatus.value.isNotEmpty) {
      allFloors = allFloors
          .map((floor) {
            var filteredUnits = floor.units
                    ?.where((unit) => unit.status == selectedStatus.value)
                    .toList() ??
                [];
            return Floor(
              floorId: floor.floorId,
              floor: floor.floor,
              counts: floor.counts,
              units: filteredUnits,
            );
          })
          .where((floor) => floor.units!.isNotEmpty)
          .toList();
    }

    return allFloors;
  }

  // Add this method after getStatusColor method
  String getStatusFullForm(String status) {
    switch (status.toUpperCase()) {
      case 'P':
        return 'Pending';
      case 'WIP':
        return 'Work In Progress';
      case 'WD':
        return 'Work Done';
      case 'NA':
        return 'N/A';
      default:
        return status;
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case 'P':
        return const Color(0xFF2196F3);
      case 'WIP':
        return const Color(0xFFFFA726);
      case 'WD':
        return const Color(0xFF66BB6A);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  Future<void> refreshData() async {
    await fetchChecklistDetails();
  }
}
