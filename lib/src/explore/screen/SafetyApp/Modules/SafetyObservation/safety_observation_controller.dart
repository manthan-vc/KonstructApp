// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'safety_observation_details_screen.dart';
import 'safety_observation_model.dart';

class SafetyObservationController extends GetxController {
  var observations = <SafetyObservationModel>[].obs;
  var filteredObservations = <SafetyObservationModel>[].obs;
  var isLoading = true.obs;
  var searchQuery = ''.obs;
  var selectedFilter = 'All'.obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchObservations();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void fetchObservations() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 1));

    observations.value = [
      SafetyObservationModel(
        id: 'SOMY99808',
        title: 'Test',
        status: 'Open',
        priority: 'Medium',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      SafetyObservationModel(
        id: 'SOMY99809',
        title: 'Test',
        status: 'Open',
        priority: 'High',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      SafetyObservationModel(
        id: 'SOMY99810',
        title: 'Test',
        status: 'Open',
        priority: 'Medium',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      SafetyObservationModel(
        id: 'SOMY99811',
        title: 'Test',
        status: 'Open',
        priority: 'Medium',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      SafetyObservationModel(
        id: 'SOMY99812',
        title: 'Test',
        status: 'Open',
        priority: 'High',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      SafetyObservationModel(
        id: 'SOMY99813',
        title: 'Test',
        status: 'Open',
        priority: 'Medium',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
    ];

    applyFilters();
    isLoading.value = false;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void updateFilter(String filter) {
    selectedFilter.value = filter;
    applyFilters();
  }

  void applyFilters() {
    List<SafetyObservationModel> filtered = observations;

    // Apply tab filter
    if (selectedFilter.value != 'All') {
      switch (selectedFilter.value) {
        case 'Assignor':
          // Filter observations assigned by current user
          filtered = filtered
              .where((obs) =>
                  // Add your logic here to filter by current user as assignor
                  obs.id.contains('SOMY99808') ||
                  obs.id.contains('SOMY99810') ||
                  obs.id.contains('SOMY99812'))
              .toList();
          break;
        case 'Assignee':
          // Filter observations assigned to current user
          filtered = filtered
              .where((obs) =>
                  // Add your logic here to filter observations assigned to current user
                  obs.id.contains('SOMY99809') ||
                  obs.id.contains('SOMY99811') ||
                  obs.id.contains('SOMY99813'))
              .toList();
          break;
      }
    }

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where((obs) =>
              obs.id.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
              obs.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              obs.status
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              obs.priority
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    filteredObservations.value = filtered;
  }

  void refreshData() {
    fetchObservations();
  }

  void onObservationSelected(SafetyObservationModel observation) {
    Get.to(() => SafetyObservationDetailsScreen(observation: observation),
        transition: Transition.cupertino
        // duration: Duration(milliseconds: 300),
        );
  }

  Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return Colors.blue;
      case 'closed':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  List<String> get filterOptions => ['All', 'Assignor', 'Assignee'];

  int get openCount =>
      observations.where((obs) => obs.status.toLowerCase() == 'open').length;
  int get closedCount =>
      observations.where((obs) => obs.status.toLowerCase() == 'closed').length;
  int get inProgressCount => observations
      .where((obs) => obs.status.toLowerCase() == 'in progress')
      .length;
  int get highPriorityCount =>
      observations.where((obs) => obs.priority.toLowerCase() == 'high').length;
}
