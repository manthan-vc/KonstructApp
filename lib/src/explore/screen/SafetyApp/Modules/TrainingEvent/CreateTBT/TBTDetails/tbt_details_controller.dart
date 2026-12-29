// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../../../../../widget/custom_text_t.dart';

class TbtDetailsController extends GetxController {
  // Form Controllers
  final trainingDetailsController = TextEditingController();

  // Observable variables
  var selectedSearchActivity = ''.obs;
  var selectedWorkPermit = ''.obs;
  var autoAssignedTrainingName = ''.obs;
  var selectedInductionGiven = ''.obs;
  var selectedReviewers = <String>[].obs;
  var isFormValid = false.obs;

  // Search Activity options
  final searchActivities = [
    'Material Handling',
    'Use of Cranes or Hydraulics',
    'Concreting Work',
    'Excavation Work',
    'Hot Work Activity',
    'Scaffolding Work',
    'Working at Height',
    'Electrical Works'
  ];

  // Work Permit options
  final workPermits = [
    'AI_TB_WorkingHeight',
    'General Work Permit',
    'Hot Work Permit',
    'Confined Space Permit',
    'Excavation Permit'
  ];

  // Induction Given options
  final inductionOptions = ['Yes', 'No', 'Pending'];

  @override
  void onInit() {
    super.onInit();
    _setupValidation();
  }

  void _setupValidation() {
    // Listen to form changes and validate
    ever(selectedSearchActivity, (_) => _validateForm());
    ever(selectedWorkPermit, (_) => _validateForm());
    ever(selectedInductionGiven, (_) => _validateForm());
    ever(selectedReviewers, (_) => _validateForm());
    trainingDetailsController.addListener(_validateForm);
  }

  void _validateForm() {
    isFormValid.value = selectedSearchActivity.value.isNotEmpty &&
        trainingDetailsController.text.isNotEmpty &&
        selectedReviewers.isNotEmpty;
  }

  void selectSearchActivity(String activity) {
    selectedSearchActivity.value = activity;
  }

  void selectWorkPermit(String permit) {
    selectedWorkPermit.value = permit;
    // Auto-assign training name based on work permit
    _updateAutoAssignedTrainingName(permit);
  }

  void _updateAutoAssignedTrainingName(String permit) {
    switch (permit) {
      case 'AI_TB_WorkingHeight':
        autoAssignedTrainingName.value = 'Working at Height Safety Training';
        break;
      case 'General Work Permit':
        autoAssignedTrainingName.value = 'General Safety Training';
        break;
      case 'Hot Work Permit':
        autoAssignedTrainingName.value = 'Hot Work Safety Training';
        break;
      case 'Confined Space Permit':
        autoAssignedTrainingName.value = 'Confined Space Safety Training';
        break;
      case 'Excavation Permit':
        autoAssignedTrainingName.value = 'Excavation Safety Training';
        break;
      default:
        autoAssignedTrainingName.value = '';
    }
  }

  void selectInductionGiven(String induction) {
    selectedInductionGiven.value = induction;
  }

  void addReviewer() {
    // This would typically open a reviewer selection dialog
    // For now, adding a sample reviewer
    Get.dialog(
      AlertDialog(
        title: const TText('Add Reviewer'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Enter reviewer name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const TText('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Add logic to add reviewer from text field
              selectedReviewers
                  .add('Sample Reviewer ${selectedReviewers.length + 1}');
              Get.back();
            },
            child: const TText('Add'),
          ),
        ],
      ),
    );
  }

  void removeReviewer(String reviewer) {
    selectedReviewers.remove(reviewer);
  }

  void clearForm() {
    trainingDetailsController.clear();
    selectedSearchActivity.value = '';
    selectedWorkPermit.value = '';
    autoAssignedTrainingName.value = '';
    selectedInductionGiven.value = '';
    selectedReviewers.clear();
  }

  @override
  void onClose() {
    trainingDetailsController.dispose();
    super.onClose();
  }
}
