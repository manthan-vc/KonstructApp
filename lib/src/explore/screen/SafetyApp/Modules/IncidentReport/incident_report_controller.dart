// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/IncidentReport/incident_report_details_screen.dart';
import 'incident_report_model.dart';

class IncidentReportController extends GetxController {
  var incidentReports = <IncidentReportModel>[].obs;
  var filteredReports = <IncidentReportModel>[].obs;
  var isLoading = true.obs;
  var searchQuery = ''.obs;
  var selectedFilter = 'All'.obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchIncidentReports();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void fetchIncidentReports() async {
    isLoading.value = true;
    await Future.delayed(Duration(seconds: 1)); // simulate network delay

    incidentReports.value = [
      IncidentReportModel(
        id: 'IROB99808',
        title: 'People injured due to fire',
        description: 'Fire broken out in zone 4; multiple injuries.',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      IncidentReportModel(
        id: 'IROB99809',
        title: 'Worker Working without Helmet',
        description: 'Safety violation reported near scaffold.',
        date: '22/08/2025',
        time: '10:00 AM',
      ),
      IncidentReportModel(
        id: 'IROB99810',
        title: 'Equipment failure',
        description: 'Crane breakdown; halted work for several hours.',
        date: '21/08/2025',
        time: '02:30 PM',
      ),
      IncidentReportModel(
        id: 'IROB99811',
        title: 'Slippery floor hazard',
        description: 'Water spill reported in the main corridor.',
        date: '20/08/2025',
        time: '09:00 AM',
      ),
      IncidentReportModel(
        id: 'IROB99812',
        title: 'Unauthorized access',
        description: 'Unregistered personnel found on site.',
        date: '19/08/2025',
        time: '04:15 PM',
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
    List<IncidentReportModel> filtered = incidentReports;

    // Apply tab filter
    if (selectedFilter.value != 'All') {
      switch (selectedFilter.value) {
        case 'By Me':
          // Filter reports created by current user
          filtered = filtered
              .where((report) =>
                  // Add your logic here to filter by current user's reports
                  report.id.contains('IROB99808') ||
                  report.id.contains('IROB99810'))
              .toList();
          break;
        case 'For Me':
          // Filter reports assigned to current user
          filtered = filtered
              .where((report) =>
                  // Add your logic here to filter reports assigned to current user
                  report.id.contains('IROB99809') ||
                  report.id.contains('IROB99811'))
              .toList();
          break;
      }
    }

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where((report) =>
              report.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              report.description
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              report.id.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    filteredReports.value = filtered;
  }

  void refreshData() {
    fetchIncidentReports();
  }

  void onReportSelected(IncidentReportModel report) {
    // Handle report selection - navigate to detail screen or show details
    Get.to(() => IncidentReportDetailsScreen(report: report),
        transition: Transition.cupertino
        // duration: Duration(milliseconds: 300),
        );
  }
}
