// Dart imports:
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:signature/signature.dart';

class UndertakingController extends GetxController {
  // Observable boolean values for checkboxes
  var selectAll = false.obs;
  var acceptCompanyRegulations = false.obs;
  var authorizeDocuments = false.obs;
  var declareInformation = false.obs;
  var followAllRules = false.obs;

  // Signature related
  late SignatureController signatureController;
  var isSignatureSaved = false.obs;
  var signatureBytes = Rx<Uint8List?>(null);

  @override
  void onInit() {
    super.onInit();
    signatureController = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
  }

  // Computed property to check if form is valid (including signature)
  RxBool get isFormValid => (acceptCompanyRegulations.value &&
          authorizeDocuments.value &&
          declareInformation.value &&
          followAllRules.value &&
          isSignatureSaved.value)
      .obs;

  // Method to handle select all functionality
  void toggleSelectAll() {
    selectAll.value = !selectAll.value;
    if (selectAll.value) {
      acceptCompanyRegulations.value = true;
      authorizeDocuments.value = true;
      declareInformation.value = true;
      followAllRules.value = true;
    } else {
      acceptCompanyRegulations.value = false;
      authorizeDocuments.value = false;
      declareInformation.value = false;
      followAllRules.value = false;
    }
  }

  // Method to update select all based on individual checkboxes
  void updateSelectAll() {
    selectAll.value = acceptCompanyRegulations.value &&
        authorizeDocuments.value &&
        declareInformation.value &&
        followAllRules.value;
  }

  // Individual checkbox methods
  void toggleCompanyRegulations(bool? value) {
    acceptCompanyRegulations.value = value ?? false;
    updateSelectAll();
  }

  void toggleAuthorizeDocuments(bool? value) {
    authorizeDocuments.value = value ?? false;
    updateSelectAll();
  }

  void toggleDeclareInformation(bool? value) {
    declareInformation.value = value ?? false;
    updateSelectAll();
  }

  void toggleFollowAllRules(bool? value) {
    followAllRules.value = value ?? false;
    updateSelectAll();
  }

  // Signature methods
  void clearSignature() {
    signatureController.clear();
    isSignatureSaved.value = false;
    signatureBytes.value = null;
  }

  Future<void> saveSignature() async {
    if (signatureController.isNotEmpty) {
      final signature = await signatureController.toPngBytes();
      signatureBytes.value = signature;
      isSignatureSaved.value = true;
      Get.snackbar(
        "Success",
        "Signature saved successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "Error",
        "Please draw your signature first",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Reset form
  void resetForm() {
    selectAll.value = false;
    acceptCompanyRegulations.value = false;
    authorizeDocuments.value = false;
    declareInformation.value = false;
    followAllRules.value = false;
    clearSignature();
  }

  @override
  void onClose() {
    signatureController.dispose();
    super.onClose();
  }
}
