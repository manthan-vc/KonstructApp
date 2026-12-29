// Dart imports:
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../AddLabour/Undertaking/undertaking_controller.dart';
import '../PermitDetails/permit_details_controller.dart';
import '../PermitPrecautions/permit_precautions_controller.dart';

// Import the controller classes

class PermitSubmitController extends GetxController {
  // Form data from permit details screen
  var permitName = ''.obs;
  var category = ''.obs;
  var description = ''.obs;
  var contractorFirm = ''.obs;
  var numberOfWorkers = ''.obs;
  var mainArea = ''.obs;
  var subArea = ''.obs;
  var duration = ''.obs;
  var documentRequired = ''.obs;
  var trainingTool = ''.obs;

  // Precautions data
  var selectedHazards = <String>[].obs;
  var selectedPrecautions = <String>[].obs;
  var selectedPPEs = <String>[].obs;
  var selectedTools = <String>[].obs;
  var selectedCheckers = <String>[].obs;

  // Signature data from undertaking form
  var hasSignature = false.obs;
  var signatureBytes = Rx<Uint8List?>(null);
  var isUndertakingComplete = false.obs;

  // Submission status
  var isSubmitting = false.obs;
  var canSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadPermitDetails();
    loadPrecautionsData();
    loadSignatureData();
    validateSubmission();
  }

  // Load permit details from PermitDetailsController
  void loadPermitDetails() {
    try {
      // Check without tag first
      if (Get.isRegistered<PermitDetailsController>()) {
        final detailsController = Get.find<PermitDetailsController>();

        permitName.value = detailsController.permitNameController.text;
        category.value = detailsController.selectedCategory.value;
        description.value = detailsController.descriptionController.text;
        contractorFirm.value = detailsController.selectedContractor.value;
        numberOfWorkers.value = detailsController.workerCountController.text;
        mainArea.value = detailsController.selectedMainArea.value;
        subArea.value = detailsController.selectedSubArea.value;
        duration.value = detailsController.durationController.text;
        documentRequired.value = detailsController.selectedDocument.value;
        trainingTool.value = detailsController.selectedTrainingTool.value;

        print('Permit details loaded successfully');
      } else {
        print('PermitDetailsController not registered');
        _setDefaultData();
      }
    } catch (e) {
      print('Error loading permit details: $e');
      _setDefaultData();
    }
  }

  // Load precautions data from PermitPrecautionsController
  void loadPrecautionsData() {
    try {
      if (Get.isRegistered<PermitPrecautionsController>()) {
        final precautionsController = Get.find<PermitPrecautionsController>();

        selectedHazards
            .assignAll(precautionsController.hazardsSelected.cast<String>());
        selectedPrecautions.assignAll(
            precautionsController.precautionsSelected.cast<String>());
        selectedPPEs
            .assignAll(precautionsController.ppesSelected.cast<String>());
        selectedTools
            .assignAll(precautionsController.toolsSelected.cast<String>());
        selectedCheckers
            .assignAll(precautionsController.checkersSelected.cast<String>());

        print('Precautions data loaded successfully');
      } else {
        print('PermitPrecautionsController not registered');
      }
    } catch (e) {
      print('Error loading precautions data: $e');
    }
  }

  // Load signature data from UndertakingController
  void loadSignatureData() {
    try {
      if (Get.isRegistered<UndertakingController>()) {
        final undertakingController = Get.find<UndertakingController>();

        hasSignature.value = undertakingController.isSignatureSaved.value;
        signatureBytes.value = undertakingController.signatureBytes.value;
        isUndertakingComplete.value = undertakingController.isFormValid.value;

        print('Signature data loaded successfully');
      } else {
        print('UndertakingController not registered');
        hasSignature.value = false;
        signatureBytes.value = null;
        isUndertakingComplete.value = false;
      }
    } catch (e) {
      print('Error loading signature data: $e');
      hasSignature.value = false;
      signatureBytes.value = null;
      isUndertakingComplete.value = false;
    }
  }

  // Set default sample data
  void _setDefaultData() {
    permitName.value = 'Sample Work Permit';
    category.value = 'Hot Work Permit';
    description.value = 'Sample work description';
    contractorFirm.value = 'Sample Contractor';
    numberOfWorkers.value = '5';
    mainArea.value = 'Construction Site A';
    subArea.value = 'Foundation Area';
    duration.value = '8';
    documentRequired.value = 'Work Method Statement';
    trainingTool.value = 'Safety Manual PDF';
  }

  // Validate if form can be submitted
  void validateSubmission() {
    canSubmit.value = permitName.value.isNotEmpty &&
        category.value.isNotEmpty &&
        description.value.isNotEmpty &&
        contractorFirm.value.isNotEmpty &&
        numberOfWorkers.value.isNotEmpty &&
        hasSignature.value;
  }

  // Method to refresh data from other controllers
  void refreshData() {
    print('Refreshing data from all controllers...');
    loadPermitDetails();
    loadPrecautionsData();
    loadSignatureData();
    validateSubmission();

    Get.snackbar(
      "Data Refreshed",
      "All data has been refreshed successfully",
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // Submit permit application
  Future<void> submitPermit() async {
    if (!canSubmit.value) {
      Get.snackbar(
        "Error",
        "Please complete all required fields and signature",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSubmitting.value = true;

      // Simulate API call with permit data
      await Future.delayed(const Duration(seconds: 2));

      // Show success message
      Get.snackbar(
        "Success",
        "Permit application submitted successfully!\nReference: ${permitName.value}",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );

      // Navigate back or to success screen
      await Future.delayed(const Duration(seconds: 1));
      Get.back();
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to submit permit application. Please try again.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Get permit summary for display
  Map<String, String> getPermitSummary() {
    return {
      'Name of Work Permit':
          permitName.value.isEmpty ? 'Not specified' : permitName.value,
      'Category': category.value.isEmpty ? 'Not selected' : category.value,
      'Description': description.value.isEmpty
          ? 'No description provided'
          : description.value,
      'Contractor Firm':
          contractorFirm.value.isEmpty ? 'Not selected' : contractorFirm.value,
      'Number of Workers':
          numberOfWorkers.value.isEmpty ? '0' : numberOfWorkers.value,
      'Main Area': mainArea.value.isEmpty ? 'Not selected' : mainArea.value,
      'Sub Area': subArea.value.isEmpty ? 'Not selected' : subArea.value,
      'Duration':
          duration.value.isEmpty ? 'Not specified' : '${duration.value} hours',
      'Document Required': documentRequired.value.isEmpty
          ? 'Not selected'
          : documentRequired.value,
      'Training Tool':
          trainingTool.value.isEmpty ? 'Not selected' : trainingTool.value,
    };
  }

  // Clear form data
  void clearForm() {
    permitName.value = '';
    category.value = '';
    description.value = '';
    contractorFirm.value = '';
    numberOfWorkers.value = '';
    mainArea.value = '';
    subArea.value = '';
    duration.value = '';
    documentRequired.value = '';
    trainingTool.value = '';

    selectedHazards.clear();
    selectedPrecautions.clear();
    selectedPPEs.clear();
    selectedTools.clear();
    selectedCheckers.clear();

    hasSignature.value = false;
    signatureBytes.value = null;
    isUndertakingComplete.value = false;
    isSubmitting.value = false;
    canSubmit.value = false;
  }
}
