// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'induction_training_details_screen.dart';
import 'induction_training_model.dart';

class InductionTrainingController extends GetxController {
  // Observables
  var trainees = <InductionTrainingModel>[].obs;
  var filteredTrainees = <InductionTrainingModel>[].obs;
  var selectedFilter = 'All'.obs;
  var searchQuery = ''.obs;
  var isLoading = false.obs;

  // Text editing controllers
  final searchController = TextEditingController();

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
    isLoading.value = true;
    // Demo data matching the image
    final demoData = [
      InductionTrainingModel(
        id: "IIAD21301",
        name: "Raj Kulkarni",
        role: "Intern",
        scheduledTime: DateTime(2025, 8, 20, 9, 40),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21340",
        name: "Mohit Mehra",
        role: "Intern",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21381",
        name: "Namratha",
        role: "Consultant",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21201",
        name: "Raj Lama",
        role: "Staff",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21300",
        name: "Pankti Kulkarni",
        role: "Labour",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21231",
        name: "Aniket",
        role: "Contractor",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
      InductionTrainingModel(
        id: "IIAD21381",
        name: "Akash Rai",
        role: "Intern",
        scheduledTime: DateTime(2025, 8, 20, 10, 0),
        date: "20 AUG 2025",
      ),
    ];

    trainees.value = demoData;
    applyFilters();
    isLoading.value = false;
  }

  void applyFilters() {
    var filtered = trainees.where((trainee) {
      // Search filter
      bool matchesSearch = searchQuery.value.isEmpty ||
          trainee.name
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase()) ||
          trainee.role
              .toLowerCase()
              .contains(searchQuery.value.toLowerCase()) ||
          trainee.id.toLowerCase().contains(searchQuery.value.toLowerCase());

      // Category filter
      bool matchesFilter = true;
      if (selectedFilter.value == 'Inductees') {
        matchesFilter = ['Intern', 'Staff', 'Labour'].contains(trainee.role);
      } else if (selectedFilter.value == 'Bulk Induction') {
        matchesFilter = ['Contractor', 'Consultant'].contains(trainee.role);
      }

      return matchesSearch && matchesFilter;
    }).toList();

    filteredTrainees.value = filtered;
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void updateFilter(String filter) {
    selectedFilter.value = filter;
    applyFilters();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  Color getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'intern':
        return Colors.blue;
      case 'consultant':
        return Colors.green;
      case 'staff':
        return Colors.orange;
      case 'labour':
        return Colors.purple;
      case 'contractor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void onTraineeSelected(InductionTrainingModel trainee) {
    Get.to(() => InductionTrainingDetailsScreen(trainee: trainee),
        transition: Transition.cupertino
        // duration: Duration(milliseconds: 300),
        );
  }

  void refreshData() {
    loadDemoData();
  }
}
