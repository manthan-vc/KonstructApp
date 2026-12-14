// File: tbt_submit_controller.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class TbtSubmitController extends GetxController {
  // Observable variables for submission state
  var isSubmitting = false.obs;
  var isSubmissionComplete = false.obs;
  var submissionId = ''.obs;

  // Form data from TBT Details Controller only
  var tbtDetails = <String, dynamic>{}.obs;

  // Additional submission data
  var submissionDate = ''.obs;
  var submissionTime = ''.obs;
  var submittedBy = 'System Admin'.obs;

  @override
  void onInit() {
    super.onInit();
    _collectDataFromTbtDetailsController();
    _setSubmissionDateTime();
  }

  // Collect data only from TBT Details Controller
  void _collectDataFromTbtDetailsController() {
    try {
      // Try to get data from TBT Details Controller
      if (Get.isRegistered<dynamic>()) {
        final detailsController = Get.find<dynamic>();

        // Get the TBT details data
        tbtDetails.value = {
          'searchActivity': detailsController.selectedSearchActivity?.value ??
              'Material Handling',
          'workPermit': detailsController.selectedWorkPermit?.value ??
              'General Work Permit',
          'trainingName': detailsController.autoAssignedTrainingName?.value ??
              'General Safety Training',
          'trainingDetails':
              detailsController.trainingDetailsController?.text ??
                  'To handle all the materials arrived.',
          'inductionGiven':
              detailsController.selectedInductionGiven?.value ?? 'Yes',
          'reviewers': detailsController.selectedReviewers?.toList() ??
              ['Sample Reviewer 1'],
        };
      } else {
        _setDefaultData();
      }
    } catch (e) {
      print('Error collecting data from TBT Details controller: $e');
      _setDefaultData();
    }
  }

  void _setDefaultData() {
    tbtDetails.value = {
      'searchActivity': 'Material Handling',
      'workPermit': 'General Work Permit',
      'trainingName': 'General Safety Training',
      'trainingDetails': 'To handle all the materials arrived.',
      'inductionGiven': 'Yes',
      'reviewers': ['Sample Reviewer 1'],
    };
  }

  void _setSubmissionDateTime() {
    final now = DateTime.now();
    submissionDate.value =
        '${now.day.toString().padLeft(2, '0')} ${_getMonthName(now.month)} ${now.year}';
    submissionTime.value =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    return months[month];
  }

  // Validation methods
  bool get isFormValid =>
      tbtDetails['searchActivity']?.toString().isNotEmpty == true &&
      tbtDetails['trainingDetails']?.toString().isNotEmpty == true;

  // Submit TBT function
  Future<void> submitTBT() async {
    if (!isFormValid) {
      Get.snackbar(
        "Validation Error",
        "Please complete all required fields before submitting",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSubmitting.value = true;
    try {
      // Simulate API call - replace with actual API integration
      await Future.delayed(const Duration(seconds: 3));

      // Generate submission ID
      submissionId.value = 'TBT_${DateTime.now().millisecondsSinceEpoch}';

      // Mark submission as complete
      isSubmissionComplete.value = true;

      Get.snackbar(
        "Success",
        "TBT submitted successfully! ID: ${submissionId.value}",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to submit TBT. Please try again.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Edit function to go back to TBT Details screen
  void editTbtDetails() {
    Get.back();
  }

  // Reset submission state
  void resetSubmission() {
    isSubmitting.value = false;
    isSubmissionComplete.value = false;
    submissionId.value = '';
  }

  @override
  void onClose() {
    resetSubmission();
    super.onClose();
  }
}
