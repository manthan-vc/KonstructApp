// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import '../../../../../../../../widget/custom_text_t.dart';

class PermitPrecautionsController extends GetxController {
  // Observable Lists for selected items
  var hazardsSelected = <String>[].obs;
  var precautionsSelected = <String>[].obs;
  var ppesSelected = <String>[].obs;
  var toolsSelected = <String>[].obs;
  var checkersSelected = <String>[].obs;

  // Form validation
  var isFormValid = false.obs;

  // Image capture
  var capturedImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  // Sequence setting
  var setInSequence = false.obs;

  // Hazard Options based on your images
  final List<String> hazardOptions = [
    'Fall of Person',
    'Fall rolling down of cylinder',
    'Flashback',
    'Fire and Explosion',
    'Electric shock',
    'Defective electrical cables or welding cables',
    'Defective welding machine',
    'Poor housekeeping / lying unwanted material / slip, trip fall of person',
    'Unsafe / obstructed access and egress to work location',
  ];

  // Precaution Options based on your images
  final List<String> precautionOptions = [
    'After completion of work, half-hour watch to work area',
    'Work should be executed under continuous supervision',
    'Welding work should be carried out at rated current only',
    'Use PPE: safety shoes, welding face shields, leather gloves and apron',
    'Welding machine electrical connection should be routed with MCP ≤ 30 ELCB',
    'Check Oxygen line includes double/triple insulation damage',
    'Welding / cutting hoses checked for cuts',
    'Flashback arresters and NRV checked',
    'Welding machine set given double earthing and kept clear from wet floor',
    'Fire extinguisher kept on standby',
    'Working area should be cordoned off from unauthorized entry',
    'Working area should be cordoned off from unauthorized entry',
  ];

  // PPE Options based on your images
  final List<String> ppeOptions = [
    'Safety Helmet',
    'Hand Gloves',
    'Safety Goggles',
    'Nose Mask',
    'Hand Gloves',
    'Safety Shoes',
  ];

  // Tool Options
  final List<String> toolOptions = [
    'Welding Machine',
    'Cutting Torch',
    'Gas Cylinders',
    'Fire Extinguisher',
    'Safety Equipment',
    'Electrical Tools',
    'Measuring Instruments',
    'Protective Barriers',
  ];

  // Checker Options
  final List<String> checkerOptions = [
    'Safety Supervisor',
    'Site Engineer',
    'Quality Inspector',
    'Safety Officer',
    'Project Manager',
    'Technical Lead',
  ];

  @override
  void onInit() {
    super.onInit();
    validateForm();
  }

  // Hazards Management
  void toggleHazard(String hazard) {
    if (hazardsSelected.contains(hazard)) {
      hazardsSelected.remove(hazard);
    } else {
      hazardsSelected.add(hazard);
    }
    validateForm();
  }

  void toggleAllHazards() {
    if (hazardsSelected.length == hazardOptions.length) {
      hazardsSelected.clear();
    } else {
      hazardsSelected.assignAll(hazardOptions);
    }
    validateForm();
  }

  // Precautions Management
  void togglePrecaution(String precaution) {
    if (precautionsSelected.contains(precaution)) {
      precautionsSelected.remove(precaution);
    } else {
      precautionsSelected.add(precaution);
    }
    validateForm();
  }

  void toggleAllPrecautions() {
    if (precautionsSelected.length == precautionOptions.length) {
      precautionsSelected.clear();
    } else {
      precautionsSelected.assignAll(precautionOptions);
    }
    validateForm();
  }

  // PPEs Management
  void togglePPE(String ppe) {
    if (ppesSelected.contains(ppe)) {
      ppesSelected.remove(ppe);
    } else {
      ppesSelected.add(ppe);
    }
    validateForm();
  }

  void toggleAllPPEs() {
    if (ppesSelected.length == ppeOptions.length) {
      ppesSelected.clear();
    } else {
      ppesSelected.assignAll(ppeOptions);
    }
    validateForm();
  }

  // Tools Management
  void toggleTool(String tool) {
    if (toolsSelected.contains(tool)) {
      toolsSelected.remove(tool);
    } else {
      toolsSelected.add(tool);
    }
    validateForm();
  }

  void toggleAllTools() {
    if (toolsSelected.length == toolOptions.length) {
      toolsSelected.clear();
    } else {
      toolsSelected.assignAll(toolOptions);
    }
    validateForm();
  }

  // Checkers Management
  void toggleChecker(String checker) {
    if (checkersSelected.contains(checker)) {
      checkersSelected.remove(checker);
    } else {
      checkersSelected.add(checker);
    }
    validateForm();
  }

  // Sequence Toggle
  void toggleSequence(bool value) {
    setInSequence.value = value;
  }

  // Image Capture
  void showImagePickerOptions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TText(
              'Capture Precaution Image',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  onTap: () => pickImage(fromCamera: true),
                ),
                _buildImageOption(
                  icon: Icons.photo_library,
                  label: 'Gallery',
                  onTap: () => pickImage(fromCamera: false),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Get.theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              icon,
              size: 30,
              color: Get.theme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          TText(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickImage({required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        capturedImage.value = File(image.path);
        Get.back(); // Close bottom sheet
        Get.snackbar(
          'Success',
          'Precaution image captured successfully',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to capture image: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Form Validation
  void validateForm() {
    // At least some selections should be made in critical sections
    isFormValid.value = hazardsSelected.isNotEmpty &&
        precautionsSelected.isNotEmpty &&
        ppesSelected.isNotEmpty;
  }

  // Clear form
  void clearForm() {
    hazardsSelected.clear();
    precautionsSelected.clear();
    ppesSelected.clear();
    toolsSelected.clear();
    checkersSelected.clear();
    capturedImage.value = null;
    setInSequence.value = false;
    isFormValid.value = false;
  }
}
