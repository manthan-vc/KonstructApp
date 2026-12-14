// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class PrecautionController extends GetxController {
  // Safety Equipment List
  var safetyEquipmentSelected = <String>[].obs;
  var inductionGivenSelected = <String>[].obs;
  var isFormValid = false.obs;

  // Safety Equipment Options
  final List<String> safetyEquipmentOptions = [
    'Safety Helmet',
    'Safety Jacket',
    'Safety Shoes',
    'Safety Goggles',
    'Safety Belt',
    'Earmuff',
    'Face Shield',
    'Full Body Harness'
  ];

  // Induction Options
  final List<String> inductionOptions = [
    'Safety Policy and Responsibility',
    'Use of Personal Protective Equipment',
    'Follow Site-Specific Safety Instructions',
    'Emergency Evaluation and First Aid',
    'Report Unsafe Acts and Condition',
    'Prohibited Activities on Site',
    'Work Permit System Compliance',
    'Digital Induction and Acknowledgement'
  ];

  // Image picker for safety images if needed
  final ImagePicker _picker = ImagePicker();
  var safetyImage = Rxn<File>();

  @override
  void onInit() {
    super.onInit();
    validateForm();
  }

  // Toggle safety equipment selection
  void toggleSafetyEquipment(String item) {
    if (safetyEquipmentSelected.contains(item)) {
      safetyEquipmentSelected.remove(item);
    } else {
      safetyEquipmentSelected.add(item);
    }
    validateForm();
  }

  // Toggle all safety equipment
  void toggleAllSafetyEquipment() {
    if (safetyEquipmentSelected.length == safetyEquipmentOptions.length) {
      safetyEquipmentSelected.clear();
    } else {
      safetyEquipmentSelected.assignAll(safetyEquipmentOptions);
    }
    validateForm();
  }

  // Toggle induction selection
  void toggleInduction(String item) {
    if (inductionGivenSelected.contains(item)) {
      inductionGivenSelected.remove(item);
    } else {
      inductionGivenSelected.add(item);
    }
    validateForm();
  }

  // Toggle all induction items
  void toggleAllInduction() {
    if (inductionGivenSelected.length == inductionOptions.length) {
      inductionGivenSelected.clear();
    } else {
      inductionGivenSelected.assignAll(inductionOptions);
    }
    validateForm();
  }

  // Pick safety image
  Future<void> pickSafetyImage({required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      if (image != null) {
        safetyImage.value = File(image.path);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image: $e');
    }
  }

  // Validate form
  void validateForm() {
    // At least some safety equipment and induction items should be selected
    isFormValid.value =
        safetyEquipmentSelected.isNotEmpty && inductionGivenSelected.isNotEmpty;
  }

  // Clear form
  void clearForm() {
    safetyEquipmentSelected.clear();
    inductionGivenSelected.clear();
    safetyImage.value = null;
    isFormValid.value = false;
  }
}
