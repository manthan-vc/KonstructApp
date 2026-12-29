// File: tbt_trainees_controller.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../../../../../widget/custom_text_t.dart';

class TbtTraineesController extends GetxController {
  // Form Controllers
  final searchController = TextEditingController();

  // Observable variables
  var selectedTrainees = <Map<String, String>>[].obs;
  var filteredTrainees = <Map<String, String>>[].obs;
  var groupPhotos = <String>[].obs;
  var isFormValid = false.obs;

  // Sample trainee data - replace with API data
  final availableTrainees = [
    {'name': 'John Doe', 'designation': 'Site Engineer', 'id': '001'},
    {'name': 'Jane Smith', 'designation': 'Safety Officer', 'id': '002'},
    {'name': 'Mike Johnson', 'designation': 'Supervisor', 'id': '003'},
    {'name': 'Sarah Wilson', 'designation': 'Quality Inspector', 'id': '004'},
    {'name': 'David Brown', 'designation': 'Foreman', 'id': '005'},
    {'name': 'Lisa Davis', 'designation': 'Project Manager', 'id': '006'},
    {'name': 'Tom Miller', 'designation': 'Technician', 'id': '007'},
    {'name': 'Anna Garcia', 'designation': 'Safety Coordinator', 'id': '008'},
  ];

  @override
  void onInit() {
    super.onInit();
    filteredTrainees.addAll(availableTrainees);
    _setupValidation();
  }

  void _setupValidation() {
    // Listen to form changes and validate
    ever(selectedTrainees, (_) => _validateForm());
    ever(groupPhotos, (_) => _validateForm());
    searchController.addListener(() => filterTrainees(searchController.text));
  }

  void _validateForm() {
    isFormValid.value = selectedTrainees.isNotEmpty && groupPhotos.isNotEmpty;
  }

  void filterTrainees(String query) {
    if (query.isEmpty) {
      filteredTrainees.clear();
      filteredTrainees.addAll(availableTrainees);
    } else {
      filteredTrainees.clear();
      filteredTrainees.addAll(
        availableTrainees.where((trainee) =>
            trainee['name']!.toLowerCase().contains(query.toLowerCase()) ||
            trainee['designation']!
                .toLowerCase()
                .contains(query.toLowerCase())),
      );
    }
  }

  void showTraineeSelectionDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(maxHeight: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const TText(
                    'Select Trainees',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      fontFamily: "Inter",
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: InputDecoration(
                  hintText: "Search trainees...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: filterTrainees,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() => ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredTrainees.length,
                      itemBuilder: (context, index) {
                        final trainee = filteredTrainees[index];
                        final isSelected = selectedTrainees
                            .any((t) => t['id'] == trainee['id']);

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: TText(
                              trainee['name']![0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          title: TText(
                            trainee['name']!,
                            style: const TextStyle(
                              fontFamily: "Inter",
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: TText(
                            trainee['designation']!,
                            style: const TextStyle(fontFamily: "Inter"),
                          ),
                          trailing: Checkbox(
                            value: isSelected,
                            onChanged: (bool? value) {
                              if (value == true) {
                                addTrainee(trainee);
                              } else {
                                removeTrainee(trainee);
                              }
                            },
                          ),
                          onTap: () {
                            if (isSelected) {
                              removeTrainee(trainee);
                            } else {
                              addTrainee(trainee);
                            }
                          },
                        );
                      },
                    )),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const TText(
                    'Done',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void addTrainee(Map<String, String> trainee) {
    if (!selectedTrainees.any((t) => t['id'] == trainee['id'])) {
      selectedTrainees.add(trainee);
    }
  }

  void removeTrainee(Map<String, String> trainee) {
    selectedTrainees.removeWhere((t) => t['id'] == trainee['id']);
  }

  void takeGroupPhoto() {
    if (groupPhotos.length < 10) {
      // Simulate taking a photo - replace with actual camera implementation
      Get.snackbar(
        "Photo",
        "Camera functionality would be implemented here",
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );

      // Add placeholder photo URL
      groupPhotos.add(
          'https://via.placeholder.com/150x150?text=Photo+${groupPhotos.length + 1}');
    } else {
      Get.snackbar(
        "Limit Reached",
        "Maximum 10 photos allowed",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  void removePhoto(int index) {
    if (index < groupPhotos.length) {
      groupPhotos.removeAt(index);
    }
  }

  void clearForm() {
    searchController.clear();
    selectedTrainees.clear();
    groupPhotos.clear();
    filteredTrainees.clear();
    filteredTrainees.addAll(availableTrainees);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
