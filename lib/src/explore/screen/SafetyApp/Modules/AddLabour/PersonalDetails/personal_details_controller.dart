// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class PersonalDetailsController extends GetxController {
  // Form key for validation - FIXED: Proper type
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text editing controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController contactNumberController = TextEditingController();
  final TextEditingController firmNameController = TextEditingController();
  final TextEditingController idNumberController = TextEditingController();

  // Observable variables
  var selectedGender = ''.obs;
  var selectedTrade = ''.obs;
  var selectedSkillLevel = 'Skilled'.obs;
  var selectedIdType = ''.obs;
  var selectedDateOfBirth = Rxn<DateTime>();
  var profileImage = Rxn<File>();
  var idDocument = Rxn<File>();
  var isFormValid = false.obs;

  // Dropdown options
  final List<String> genderOptions = ['Male', 'Female', 'Other'];
  final List<String> tradeOptions = [
    'Carpenter',
    'Electrician',
    'Plumber',
    'Mason',
    'Painter',
    'Welder',
    'Other'
  ];
  final List<String> skillLevelOptions = ['Skilled', 'Unskilled'];
  final List<String> idTypeOptions = ['Aadhaar', 'PAN', 'Driving License'];

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    // Initialize form validation checking
    validateForm();
  }

  // Image picker methods
  Future<void> pickProfileImage({required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (image != null) {
        profileImage.value = File(image.path);
        validateForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image: $e');
    }
  }

  Future<void> pickIdDocument({required bool fromCamera}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        idDocument.value = File(image.path);
        validateForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick document: $e');
    }
  }

  // Update validation when form changes
  void updateValidation() {
    validateForm();
  }

  // Validation method - FIXED: No snackbars, just return boolean
  bool validateForm() {
    // Check text fields
    if (firstNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        contactNumberController.text.trim().isEmpty ||
        firmNameController.text.trim().isEmpty ||
        idNumberController.text.trim().isEmpty) {
      isFormValid.value = false;
      return false;
    }

    // Check contact number length
    if (contactNumberController.text.trim().length != 10) {
      isFormValid.value = false;
      return false;
    }

    // Check dropdowns
    if (selectedGender.value.isEmpty ||
        selectedTrade.value.isEmpty ||
        selectedIdType.value.isEmpty) {
      isFormValid.value = false;
      return false;
    }

    // Check date of birth
    if (selectedDateOfBirth.value == null) {
      isFormValid.value = false;
      return false;
    }

    // Check images (optional for now, uncomment if required)
    // if (profileImage.value == null || idDocument.value == null) {
    //   isFormValid.value = false;
    //   return false;
    // }

    isFormValid.value = true;
    return true;
  }

  // Clear form method
  void clearForm() {
    firstNameController.clear();
    lastNameController.clear();
    contactNumberController.clear();
    firmNameController.clear();
    idNumberController.clear();
    selectedGender.value = '';
    selectedTrade.value = '';
    selectedSkillLevel.value = 'Skilled';
    selectedIdType.value = '';
    selectedDateOfBirth.value = null;
    profileImage.value = null;
    idDocument.value = null;
    isFormValid.value = false;
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    contactNumberController.dispose();
    firmNameController.dispose();
    idNumberController.dispose();
    super.onClose();
  }
}
