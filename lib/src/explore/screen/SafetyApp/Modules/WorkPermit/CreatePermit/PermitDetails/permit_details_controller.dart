// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class PermitDetailsController extends GetxController {
  // Text Controllers
  final descriptionController = TextEditingController();
  final workerCountController = TextEditingController();
  final permitNameController = TextEditingController();
  final durationController = TextEditingController();

  // Observable Variables
  final selectedCategory = ''.obs;
  final selectedContractor = ''.obs;
  final selectedTrainingTool = ''.obs;
  final selectedMainArea = ''.obs;
  final selectedSubArea = ''.obs;
  final selectedDocument = ''.obs;

  // Error Messages
  final descriptionError = ''.obs;
  final workerCountError = ''.obs;
  final permitNameError = ''.obs;
  final durationError = ''.obs;

  // Form Validation
  final isFormValid = false.obs;

  // Dropdown Options
  final categoryOptions = [
    'Hot Work Permit',
    'Cold Work Permit',
    'Confined Space Permit',
    'Height Work Permit',
    'Excavation Permit',
    'Electrical Work Permit',
  ].obs;

  final contractorOptions = [
    'ABC Construction Ltd.',
    'XYZ Engineering Services',
    'PQR Infrastructure Pvt. Ltd.',
    'DEF Contractors',
    'GHI Building Solutions',
  ].obs;

  final trainingToolOptions = [
    'Safety Manual PDF',
    'Training Video Link',
    'Certification Documents',
    'Equipment Guidelines',
    'Emergency Procedures',
  ].obs;

  final mainAreaOptions = [
    'Construction Site A',
    'Manufacturing Unit B',
    'Warehouse Section C',
    'Office Building D',
    'Utility Area E',
  ].obs;

  final subAreaOptions = [
    'Ground Floor',
    'First Floor',
    'Second Floor',
    'Basement Level',
    'Rooftop Area',
    'Parking Area',
  ].obs;

  final documentOptions = [
    'Work Method Statement',
    'Risk Assessment Form',
    'Safety Data Sheet',
    'Equipment Certificates',
    'Insurance Documents',
    'Training Records',
  ].obs;

  @override
  void onInit() {
    super.onInit();

    // Add listeners to text controllers
    descriptionController.addListener(_validateDescription);
    workerCountController.addListener(_validateWorkerCount);
    permitNameController.addListener(_validatePermitName);
    durationController.addListener(_validateDuration);

    // Add listeners to dropdown selections
    ever(selectedCategory, (_) => _validateForm());
  }

  // Setter Methods
  void setCategory(String value) {
    selectedCategory.value = value;
    _validateForm();
  }

  void setContractor(String value) {
    selectedContractor.value = value;
    _validateForm();
  }

  void setTrainingTool(String value) {
    selectedTrainingTool.value = value;
    _validateForm();
  }

  void setMainArea(String value) {
    selectedMainArea.value = value;
    // Update sub area options based on main area selection
    _updateSubAreaOptions(value);
    selectedSubArea.value = ''; // Reset sub area selection
    _validateForm();
  }

  void setSubArea(String value) {
    selectedSubArea.value = value;
    _validateForm();
  }

  void setDocument(String value) {
    selectedDocument.value = value;
    _validateForm();
  }

  // Update sub area options based on main area
  void _updateSubAreaOptions(String mainArea) {
    switch (mainArea) {
      case 'Construction Site A':
        subAreaOptions.value = [
          'Foundation Area',
          'Structure Zone',
          'Finishing Section',
          'Material Storage',
        ];
        break;
      case 'Manufacturing Unit B':
        subAreaOptions.value = [
          'Production Line 1',
          'Production Line 2',
          'Quality Control',
          'Raw Material Area',
        ];
        break;
      case 'Warehouse Section C':
        subAreaOptions.value = [
          'Receiving Bay',
          'Storage Racks',
          'Dispatch Area',
          'Loading Dock',
        ];
        break;
      case 'Office Building D':
        subAreaOptions.value = [
          'Ground Floor',
          'First Floor',
          'Second Floor',
          'Basement',
        ];
        break;
      case 'Utility Area E':
        subAreaOptions.value = [
          'Electrical Room',
          'Generator Room',
          'Water Treatment',
          'HVAC Section',
        ];
        break;
      default:
        subAreaOptions.value = [
          'Area 1',
          'Area 2',
          'Area 3',
          'Area 4',
        ];
    }
  }

  // Validation Methods
  void _validateDescription() {
    final text = descriptionController.text.trim();
    if (text.isEmpty) {
      descriptionError.value = '';
    } else if (text.length < 10) {
      descriptionError.value = 'Description should be at least 10 characters';
    } else {
      descriptionError.value = '';
    }
    _validateForm();
  }

  void _validateWorkerCount() {
    final text = workerCountController.text.trim();
    if (text.isEmpty) {
      workerCountError.value = '';
    } else {
      final count = int.tryParse(text);
      if (count == null) {
        workerCountError.value = 'Please enter a valid number';
      } else if (count <= 0) {
        workerCountError.value = 'Number of workers should be greater than 0';
      } else if (count > 100) {
        workerCountError.value = 'Maximum 100 workers allowed per permit';
      } else {
        workerCountError.value = '';
      }
    }
    _validateForm();
  }

  void _validatePermitName() {
    final text = permitNameController.text.trim();
    if (text.isEmpty) {
      permitNameError.value = '';
    } else if (text.length < 3) {
      permitNameError.value = 'Permit name should be at least 3 characters';
    } else {
      permitNameError.value = '';
    }
    _validateForm();
  }

  void _validateDuration() {
    final text = durationController.text.trim();
    if (text.isEmpty) {
      durationError.value = '';
    } else {
      final duration = double.tryParse(text);
      if (duration == null) {
        durationError.value = 'Please enter a valid duration';
      } else if (duration <= 0) {
        durationError.value = 'Duration should be greater than 0';
      } else if (duration > 24) {
        durationError.value = 'Maximum duration is 24 hours';
      } else {
        durationError.value = '';
      }
    }
    _validateForm();
  }

  void _validateForm() {
    final isDescriptionValid = descriptionController.text.trim().length >= 10 &&
        descriptionError.value.isEmpty;
    final isWorkerCountValid = workerCountController.text.trim().isNotEmpty &&
        workerCountError.value.isEmpty;
    final isPermitNameValid = permitNameController.text.trim().length >= 3 &&
        permitNameError.value.isEmpty;
    final isDurationValid = durationController.text.trim().isNotEmpty &&
        durationError.value.isEmpty;
    final isCategoryValid = selectedCategory.value.isNotEmpty;

    isFormValid.value = isDescriptionValid &&
        isWorkerCountValid &&
        isPermitNameValid &&
        isDurationValid &&
        isCategoryValid;
  }

  // Clear all form data
  void clearForm() {
    descriptionController.clear();
    workerCountController.clear();
    permitNameController.clear();
    durationController.clear();

    selectedCategory.value = '';
    selectedContractor.value = '';
    selectedTrainingTool.value = '';
    selectedMainArea.value = '';
    selectedSubArea.value = '';
    selectedDocument.value = '';

    descriptionError.value = '';
    workerCountError.value = '';
    permitNameError.value = '';
    durationError.value = '';
  }

  @override
  void onClose() {
    descriptionController.dispose();
    workerCountController.dispose();
    permitNameController.dispose();
    durationController.dispose();
    super.onClose();
  }
}
