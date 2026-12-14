// submit_controller.dart

// Dart imports:
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../PersonalDetails/personal_details_controller.dart';
import '../Precautions/precaustions_controller.dart';
import '../Undertaking/undertaking_controller.dart';

class SubmitController extends GetxController {
  // Get controllers from previous steps
  late PersonalDetailsController personalDetailsController;
  late PrecautionController precautionController;
  late UndertakingController undertakingController;

  var isSubmitting = false.obs;
  var isSubmitComplete = false.obs;

  @override
  void onInit() {
    super.onInit();
    personalDetailsController = Get.find<PersonalDetailsController>();
    precautionController = Get.find<PrecautionController>();
    undertakingController = Get.find<UndertakingController>();
  }

  // Get formatted personal details
  Map<String, String> get personalDetails => {
        'First Name': personalDetailsController.firstNameController.text,
        'Last Name': personalDetailsController.lastNameController.text,
        'Gender': personalDetailsController.selectedGender.value,
        'Date of Birth': personalDetailsController.selectedDateOfBirth.value !=
                null
            ? "${personalDetailsController.selectedDateOfBirth.value!.day.toString().padLeft(2, '0')}/${personalDetailsController.selectedDateOfBirth.value!.month.toString().padLeft(2, '0')}/${personalDetailsController.selectedDateOfBirth.value!.year}"
            : '',
        'Contact Number':
            personalDetailsController.contactNumberController.text,
        'Trade': personalDetailsController.selectedTrade.value,
        'Skill Level': personalDetailsController.selectedSkillLevel.value,
        'Contractor Firm': personalDetailsController.firmNameController.text,
        'ID Proof Type': personalDetailsController.selectedIdType.value,
        'ID Number': personalDetailsController.idNumberController.text,
      };

  // Get safety equipment list
  List<String> get safetyEquipment =>
      precautionController.safetyEquipmentSelected.toList();

  // Get induction list
  List<String> get inductionGiven =>
      precautionController.inductionGivenSelected.toList();

  // Get undertaking status
  Map<String, bool> get undertakingStatus => {
        'Company Regulations Accepted':
            undertakingController.acceptCompanyRegulations.value,
        'Documents Authorized': undertakingController.authorizeDocuments.value,
        'Information Declared': undertakingController.declareInformation.value,
        'Safety Rules Acknowledged': undertakingController.followAllRules.value,
        'Signature Provided': undertakingController.isSignatureSaved.value,
      };

  // Get profile image
  get profileImage => personalDetailsController.profileImage.value;

  // Get ID document image
  get idDocumentImage => personalDetailsController.idDocument.value;

  // Get signature bytes
  Uint8List? get signatureBytes => undertakingController.signatureBytes.value;

  // Submit form
  Future<void> submitForm() async {
    try {
      isSubmitting.value = true;

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      isSubmitComplete.value = true;

      Get.snackbar(
        "Success",
        "Labour application submitted successfully!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate back after success
      Future.delayed(const Duration(seconds: 1), () {
        Get.back();
      });
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to submit application: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  // Validation check
  bool get canSubmit =>
      personalDetailsController.isFormValid.value &&
      precautionController.isFormValid.value &&
      undertakingController.isFormValid.value;
}
