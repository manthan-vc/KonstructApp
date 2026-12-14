// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'observation_details_screen.dart';
import 'observation_model.dart';
import 'observation_screen.dart';

class ObservationController extends GetxController {
  final RxList<ObservationModel> allObservations = <ObservationModel>[].obs;
  final RxList<ObservationModel> filteredObservations =
      <ObservationModel>[].obs;
  final RxList<LocationObservationCount> locationCounts =
      <LocationObservationCount>[].obs;
  final RxString selectedLocation = ''.obs;
  final RxString selectedFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadDemoData();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void loadDemoData() {
    allObservations.value = [
      ObservationModel(
        id: '89996',
        title: 'fabrication test',
        type: ObservationType.negative,
        location: 'Club House/Swimming Pool',
        date: DateTime(2025, 6, 21),
        status: ObservationStatus.pending,
        priority: ObservationPriority.p1,
        activity: 'Snagging',
        groupOfAssets: 'Power backup',
        category: 'Civil Infra',
        assetSubCategory: 'Paver Works',
        tag: 'Fabrication',
        complianceRequired: false,
        assignedTo: 'NA',
      ),
      ObservationModel(
        id: '26984',
        title: 'test',
        type: ObservationType.negative,
        location: 'Club House/Swimming Pool',
        date: DateTime(2023, 4, 14),
        status: ObservationStatus.reopened,
        priority: ObservationPriority.p1,
        activity: 'Snagging',
        groupOfAssets: 'Power backup',
        category: 'Civil Infra',
        assetSubCategory: 'Paver Works',
        tag: 'Fabrication',
        complianceRequired: false,
        assignedTo: 'G Emerald Repairer',
      ),
      ObservationModel(
        id: '26974',
        title: 'test',
        type: ObservationType.negative,
        location: 'Club House/Swimming Pool',
        date: DateTime(2023, 4, 14),
        status: ObservationStatus.verified,
        priority: ObservationPriority.p1,
        activity: 'Snagging',
        groupOfAssets: 'Power backup',
        category: 'Civil Infra',
        assetSubCategory: 'Paver Works',
        tag: 'Fabrication',
        complianceRequired: false,
        assignedTo: 'G Emerald Repairer',
      ),
      ObservationModel(
        id: '45621',
        title: 'Electrical wiring issue',
        type: ObservationType.negative,
        location: 'Common Area/Podium',
        date: DateTime(2025, 7, 10),
        status: ObservationStatus.pending,
        priority: ObservationPriority.p1,
        activity: 'Inspection',
        groupOfAssets: 'Electrical',
        category: 'Electrical Work',
        assetSubCategory: 'Wiring',
        tag: 'Safety',
        complianceRequired: true,
        assignedTo: 'NA',
      ),
      ObservationModel(
        id: '45622',
        title: 'Floor tile damage',
        type: ObservationType.negative,
        location: 'Common Area/Podium',
        date: DateTime(2025, 7, 12),
        status: ObservationStatus.pending,
        priority: ObservationPriority.p2,
        activity: 'Snagging',
        groupOfAssets: 'Flooring',
        category: 'Civil Infra',
        assetSubCategory: 'Tile Work',
        tag: 'Quality',
        complianceRequired: false,
        assignedTo: 'NA',
      ),
    ];
    calculateLocationCounts();
    filteredObservations.value = allObservations;
  }

  void calculateLocationCounts() {
    Map<String, Map<String, int>> counts = {};

    for (var obs in allObservations) {
      if (!counts.containsKey(obs.location)) {
        counts[obs.location] = {
          'pending': 0,
          'completed': 0,
          'verified': 0,
          'reopened': 0
        };
      }

      switch (obs.status) {
        case ObservationStatus.pending:
          counts[obs.location]!['pending'] =
              (counts[obs.location]!['pending'] ?? 0) + 1;
          break;
        case ObservationStatus.completed:
          counts[obs.location]!['completed'] =
              (counts[obs.location]!['completed'] ?? 0) + 1;
          break;
        case ObservationStatus.verified:
          counts[obs.location]!['verified'] =
              (counts[obs.location]!['verified'] ?? 0) + 1;
          break;
        case ObservationStatus.reopened:
          counts[obs.location]!['reopened'] =
              (counts[obs.location]!['reopened'] ?? 0) + 1;
          break;
      }
    }

    locationCounts.value = counts.entries.map((entry) {
      return LocationObservationCount(
        locationName: entry.key,
        pendingCount: entry.value['pending'] ?? 0,
        completedCount: entry.value['completed'] ?? 0,
        verifiedCount: entry.value['verified'] ?? 0,
        reopenedCount: entry.value['reopened'] ?? 0,
      );
    }).toList();

    locationCounts.add(LocationObservationCount(
      locationName: 'Common Area/Garden',
      pendingCount: 0,
      completedCount: 0,
      verifiedCount: 0,
      reopenedCount: 0,
    ));

    locationCounts.add(LocationObservationCount(
      locationName: 'Common Area/Parking',
      pendingCount: 0,
      completedCount: 0,
      verifiedCount: 0,
      reopenedCount: 0,
    ));
  }

  void selectLocation(String location) {
    selectedLocation.value = location;
    selectedFilter.value = 'All';
    searchQuery.value = '';
    searchController.clear();
    applyFilters();
    Get.to(() => ObservationScreen(), transition: Transition.cupertino);
  }

  void filterObservations(String filter) {
    selectedFilter.value = filter;
    applyFilters();
  }

  void searchObservations(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void applyFilters() {
    List<ObservationModel> filtered = allObservations
        .where((obs) => obs.location == selectedLocation.value)
        .toList();

    if (selectedFilter.value != 'All') {
      filtered = filtered
          .where((obs) => obs.statusString == selectedFilter.value)
          .toList();
    }

    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where((obs) =>
              obs.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              obs.id.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    filteredObservations.value = filtered;
  }

  void refreshData() {
    loadDemoData();
    if (selectedLocation.value.isNotEmpty) {
      applyFilters();
    }
  }

  void viewObservation(ObservationModel observation) {
    Get.to(() => ObservationDetailsScreen(observation: observation),
        transition: Transition.cupertino);
  }

  void clearLocationFilter() {
    selectedLocation.value = '';
    selectedFilter.value = 'All';
    searchQuery.value = '';
    searchController.clear();
    filteredObservations.value = allObservations;
  }

  Color getStatusColor(ObservationStatus status) {
    switch (status) {
      case ObservationStatus.pending:
        return Colors.red;
      case ObservationStatus.reopened:
        return Colors.orange;
      case ObservationStatus.verified:
        return Colors.purple;
      case ObservationStatus.completed:
        return Colors.green;
    }
  }

  Color getPriorityColor(ObservationPriority priority) {
    switch (priority) {
      case ObservationPriority.p1:
        return Colors.brown;
      case ObservationPriority.p2:
        return Colors.orange;
      case ObservationPriority.p3:
        return Colors.blue;
    }
  }
}
