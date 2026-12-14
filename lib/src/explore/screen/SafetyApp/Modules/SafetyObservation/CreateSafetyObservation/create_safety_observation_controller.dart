// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class CreateSafetyObservationController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController detailsController = TextEditingController();
  final TextEditingController recommendationController =
      TextEditingController();
  final TextEditingController locationController = TextEditingController();

  // Observable variables
  final RxList<String> mediaFiles = <String>[].obs;
  final RxString type = ''.obs;
  final RxString category = ''.obs;
  final RxString riskLevel = ''.obs;
  final RxString turnAroundTime = ''.obs;
  final RxString sourceObservation = ''.obs;
  final RxString mainAreaObservation = ''.obs;
  final RxString subAreaObservation = ''.obs;
  final RxList<String> assignees = <String>[].obs;
  final RxList<String> informedPeople = <String>[].obs;
  final RxList<String> involvedPersons = <String>[].obs;
  final RxBool isLoading = false.obs;

  // Dropdown options
  final List<String> typeOptions = [
    'Safe',
    'Unsafe',
    'Near Miss',
    'Best Practice',
    'Improvement Opportunity',
  ];

  final List<String> categoryOptions = [
    'Personal Protective Equipment',
    'Working at Height',
    'Electrical Safety',
    'Chemical Handling',
    'Fire Safety',
    'Vehicle Safety',
    'Material Handling',
    'Housekeeping',
    'Environmental',
    'Other',
  ];

  final List<String> riskLevelOptions = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  final List<String> turnAroundTimeOptions = [
    'Immediate',
    '24 Hours',
    '3 Days',
    '1 Week',
    '2 Weeks',
    '1 Month',
  ];

  final List<String> sourceObservationOptions = [
    'Site Visit',
    'Inspection',
    'Audit',
    'Worker Report',
    'Supervisor Report',
    'Management Review',
    'Third Party',
    'Other',
  ];

  final List<String> mainAreaObservationOptions = [
    'Construction Site',
    'Office Building',
    'Warehouse',
    'Equipment Area',
    'Material Storage',
    'Vehicle Park',
    'Emergency Area',
    'Common Areas',
    'Other',
  ];

  final List<String> subAreaObservationOptions = [
    'Ground Floor',
    'First Floor',
    'Second Floor',
    'Basement',
    'Roof Top',
    'Parking Area',
    'Entry/Exit',
    'Staircase',
    'Elevator',
    'Other',
  ];

  @override
  void onClose() {
    detailsController.dispose();
    recommendationController.dispose();
    locationController.dispose();
    super.onClose();
  }

  void addPhotosVideos() {
    if (mediaFiles.length < 6) {
      // 5 photos + 1 video
      // Simulate adding a media file
      String fileType = mediaFiles.length < 5 ? "photo" : "video";
      mediaFiles.add(
          "${fileType}_${mediaFiles.length + 1}.${fileType == 'photo' ? 'jpg' : 'mp4'}");
      Get.snackbar(
        'Media Added',
        '${fileType.capitalize} added successfully (${mediaFiles.length}/6)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Limit Reached',
        'Maximum 5 photos and 1 video allowed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void removeMediaFile(int index) {
    if (index < mediaFiles.length) {
      mediaFiles.removeAt(index);
    }
  }

  void setType(String? value) {
    type.value = value ?? '';
  }

  void setCategory(String? value) {
    category.value = value ?? '';
  }

  void setRiskLevel(String? value) {
    riskLevel.value = value ?? '';
  }

  void setTurnAroundTime(String? value) {
    turnAroundTime.value = value ?? '';
  }

  void setSourceObservation(String? value) {
    sourceObservation.value = value ?? '';
  }

  void setMainAreaObservation(String? value) {
    mainAreaObservation.value = value ?? '';
  }

  void setSubAreaObservation(String? value) {
    subAreaObservation.value = value ?? '';
  }

  void addAssignee() {
    assignees.add("Assignee ${assignees.length + 1}");
    Get.snackbar(
      'Assignee Added',
      'Assignee added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void removeAssignee(int index) {
    if (index < assignees.length) {
      assignees.removeAt(index);
    }
  }

  void addInformedPeople() {
    informedPeople.add("Person ${informedPeople.length + 1}");
    Get.snackbar(
      'Informed Person Added',
      'Informed person added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void removeInformedPeople(int index) {
    if (index < informedPeople.length) {
      informedPeople.removeAt(index);
    }
  }

  void addInvolvedPerson() {
    involvedPersons.add("Person ${involvedPersons.length + 1}");
    Get.snackbar(
      'Involved Person Added',
      'Involved person added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void removeInvolvedPerson(int index) {
    if (index < involvedPersons.length) {
      involvedPersons.removeAt(index);
    }
  }

  void submitSafetyObservation() {
    if (formKey.currentState?.validate() ?? false) {
      // Check required fields
      if (mediaFiles.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please add at least one photo or video',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (riskLevel.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please select risk level',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (turnAroundTime.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please select turn around time',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (assignees.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please add at least one assignee',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;

      // Simulate API call
      Future.delayed(Duration(seconds: 2), () {
        isLoading.value = false;
        Get.snackbar(
          'Success',
          'Safety observation submitted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        // Clear form and navigate back
        _clearForm();
        Get.back();
      });
    } else {
      Get.snackbar(
        'Validation Error',
        'Please fill all required fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _clearForm() {
    detailsController.clear();
    recommendationController.clear();
    locationController.clear();
    mediaFiles.clear();
    type.value = '';
    category.value = '';
    riskLevel.value = '';
    turnAroundTime.value = '';
    sourceObservation.value = '';
    mainAreaObservation.value = '';
    subAreaObservation.value = '';
    assignees.clear();
    informedPeople.clear();
    involvedPersons.clear();
  }
}
