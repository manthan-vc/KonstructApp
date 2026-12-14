// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'work_permit_details_screen.dart';
import 'work_permit_model.dart';

class WorkPermitController extends GetxController {
  final RxList<WorkPermitModel> workPermits = <WorkPermitModel>[].obs;
  final RxList<WorkPermitModel> filteredWorkPermits = <WorkPermitModel>[].obs;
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
    workPermits.value = [
      WorkPermitModel(
        id: 'HW-1042',
        title: 'Hot Work Permit',
        type: WorkPermitType.hot,
        location: 'Boiler Room',
        contractor: 'Alpha Engg',
        date: DateTime(2025, 8, 22),
        duration: 6,
        status: WorkPermitStatus.pending,
        description: 'Welding work on boiler pipes',
        hazards: 'Fire, burns, toxic fumes',
        safetyMeasures: [
          'Fire extinguisher',
          'Safety equipment',
          'Ventilation'
        ],
        approvedBy: 'John Smith',
        createdBy: 'Mike Johnson',
        createdDate: DateTime(2025, 8, 20),
      ),
      WorkPermitModel(
        id: 'CW-1043',
        title: 'Cold Work Permit',
        type: WorkPermitType.cold,
        location: 'Block A2',
        contractor: 'Beta Construction',
        date: DateTime(2025, 8, 23),
        duration: 8,
        status: WorkPermitStatus.approved,
        description: 'Installation of new equipment',
        hazards: 'Physical injury, equipment damage',
        safetyMeasures: ['PPE required', 'Proper lifting techniques'],
        approvedBy: 'Sarah Wilson',
        approvalDate: DateTime(2025, 8, 21),
        createdBy: 'Tom Anderson',
        createdDate: DateTime(2025, 8, 19),
      ),
      WorkPermitModel(
        id: 'EW-1044',
        title: 'Electrical Work Permit',
        type: WorkPermitType.electrical,
        location: 'Block C1',
        contractor: 'Gamma Electrical',
        date: DateTime(2025, 8, 24),
        duration: 4,
        status: WorkPermitStatus.inProgress,
        description: 'Panel maintenance work',
        hazards: 'Electrical shock, arc flash',
        safetyMeasures: ['Lockout/Tagout', 'Insulated tools', 'Arc flash PPE'],
        approvedBy: 'David Brown',
        approvalDate: DateTime(2025, 8, 22),
        createdBy: 'Lisa Davis',
        createdDate: DateTime(2025, 8, 21),
      ),
      WorkPermitModel(
        id: 'CS-1045',
        title: 'Confined Space Permit',
        type: WorkPermitType.confined,
        location: 'Tank 101',
        contractor: 'Delta Services',
        date: DateTime(2025, 8, 25),
        duration: 5,
        status: WorkPermitStatus.pending,
        description: 'Tank cleaning and inspection',
        hazards: 'Oxygen deficiency, toxic gases',
        safetyMeasures: [
          'Gas monitoring',
          'Ventilation',
          'Rescue team standby'
        ],
        approvedBy: 'Robert Miller',
        createdBy: 'Jennifer White',
        createdDate: DateTime(2025, 8, 22),
      ),
      WorkPermitModel(
        id: 'HW-1046',
        title: 'Height Work Permit',
        type: WorkPermitType.heightWork,
        location: 'Building Roof',
        contractor: 'Epsilon Heights',
        date: DateTime(2025, 8, 26),
        duration: 7,
        status: WorkPermitStatus.completed,
        description: 'Roof maintenance work',
        hazards: 'Fall from height, weather conditions',
        safetyMeasures: [
          'Fall protection',
          'Safety harness',
          'Weather monitoring'
        ],
        approvedBy: 'Karen Johnson',
        approvalDate: DateTime(2025, 8, 24),
        createdBy: 'Chris Taylor',
        createdDate: DateTime(2025, 8, 23),
      ),
    ];
    filteredWorkPermits.value = workPermits;
  }

  void filterWorkPermits(String filter) {
    selectedFilter.value = filter;
    applyFilters();
  }

  void searchWorkPermits(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void applyFilters() {
    List<WorkPermitModel> filtered = workPermits;

    // Apply status filter
    if (selectedFilter.value != 'All') {
      switch (selectedFilter.value) {
        case 'Maker':
          filtered = filtered
              .where((permit) =>
                  permit.status == WorkPermitStatus.pending ||
                  permit.status == WorkPermitStatus.rejected)
              .toList();
          break;
        case 'Checker':
          filtered = filtered
              .where((permit) => permit.status == WorkPermitStatus.pending)
              .toList();
          break;
        case 'Auditor':
          filtered = filtered
              .where((permit) =>
                  permit.status == WorkPermitStatus.approved ||
                  permit.status == WorkPermitStatus.completed)
              .toList();
          break;
      }
    }

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      filtered = filtered
          .where((permit) =>
              permit.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              permit.id
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              permit.contractor
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              permit.location
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    filteredWorkPermits.value = filtered;
  }

  void refreshData() {
    loadDemoData();
  }

  void createWorkPermit() {
    // Navigate to create work permit screen
    Get.snackbar('Info', 'Create Work Permit functionality coming soon');
  }

  void viewWorkPermit(WorkPermitModel permit) {
    // Navigate to work permit details screen
    Get.to(() => WorkPermitDetailsScreen(permit: permit),
        transition: Transition.cupertino);
  }

  void approveWorkPermit(String id) {
    final index = workPermits.indexWhere((permit) => permit.id == id);
    if (index != -1) {
      // Update status logic here
      Get.snackbar('Success', 'Work permit approved');
      applyFilters();
    }
  }

  void rejectWorkPermit(String id) {
    final index = workPermits.indexWhere((permit) => permit.id == id);
    if (index != -1) {
      // Update status logic here
      Get.snackbar('Info', 'Work permit rejected');
      applyFilters();
    }
  }

  List<String> get filterOptions => ['All', 'Maker', 'Checker', 'Auditor'];

  int get pendingCount => workPermits
      .where((permit) => permit.status == WorkPermitStatus.pending)
      .length;

  int get approvedCount => workPermits
      .where((permit) => permit.status == WorkPermitStatus.approved)
      .length;

  int get inProgressCount => workPermits
      .where((permit) => permit.status == WorkPermitStatus.inProgress)
      .length;

  Color getStatusColor(WorkPermitStatus status) {
    switch (status) {
      case WorkPermitStatus.pending:
        return Colors.orange;
      case WorkPermitStatus.approved:
        return Colors.green;
      case WorkPermitStatus.rejected:
        return Colors.red;
      case WorkPermitStatus.inProgress:
        return Colors.blue;
      case WorkPermitStatus.completed:
        return Colors.teal;
      case WorkPermitStatus.expired:
        return Colors.grey;
    }
  }
}
