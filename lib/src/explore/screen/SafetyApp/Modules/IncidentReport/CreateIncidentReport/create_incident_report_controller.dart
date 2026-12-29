// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class CreateIncidentReportController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Text Controllers
  final TextEditingController workActivityController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  // Observable variables
  final RxList<String> photos = <String>[].obs;
  final Rxn<DateTime> selectedDateTime = Rxn<DateTime>();
  final RxString correctiveAction = ''.obs;
  final RxString contractorFirm = ''.obs;
  final RxList<String> siteEngineers = <String>[].obs;
  final RxList<String> safetyIncharges = <String>[].obs;
  final RxString equipment = ''.obs;
  final RxString injuryNature = ''.obs;
  final RxString accidentType = ''.obs;
  final RxString severity = ''.obs;
  final RxList<String> injuredPeople = <String>[].obs;
  final RxBool isLoading = false.obs;

  // Dropdown options
  final List<String> correctiveActionOptions = [
    'Immediate Action Required',
    'Scheduled Maintenance',
    'Training Required',
    'Safety Protocol Update',
    'Investigation Pending',
  ];

  final List<String> contractorFirmOptions = [
    'ABC Construction Ltd.',
    'XYZ Engineering',
    'PQR Builders',
    'LMN Infrastructure',
    'RST Contractors',
  ];

  final List<String> equipmentOptions = [
    'Crane',
    'Excavator',
    'Concrete Mixer',
    'Scaffolding',
    'Power Tools',
    'Vehicle',
    'Other',
  ];

  final List<String> injuryNatureOptions = [
    'Minor Cut',
    'Bruise',
    'Fracture',
    'Burn',
    'Sprain',
    'Head Injury',
    'Back Injury',
    'Other',
  ];

  final List<String> accidentTypeOptions = [
    'Fall from Height',
    'Struck by Object',
    'Caught in/between',
    'Electrical',
    'Chemical Exposure',
    'Vehicle Accident',
    'Fire/Explosion',
    'Other',
  ];

  final List<String> severityOptions = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  @override
  void onClose() {
    workActivityController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.onClose();
  }

  void addPhotos() {
    if (photos.length < 10) {
      // Simulate adding a photo
      photos.add("photo_${photos.length + 1}.jpg");
      Get.snackbar(
        'Photo Added',
        'Photo added successfully (${photos.length}/10)',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Limit Reached',
        'Maximum 10 photos allowed',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void selectDateTime() async {
    final DateTime? date = await showDatePicker(
      context: Get.context!,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: Get.context!,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        selectedDateTime.value = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );
      }
    }
  }

  void setCorrectiveAction(String? value) {
    correctiveAction.value = value ?? '';
  }

  void setContractorFirm(String? value) {
    contractorFirm.value = value ?? '';
  }

  void addSiteEngineer() {
    // Implement add site engineer logic
    siteEngineers.add("Site Engineer ${siteEngineers.length + 1}");
    Get.snackbar(
      'Site Engineer Added',
      'Site engineer added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void addSafetyIncharge() {
    // Implement add safety incharge logic
    safetyIncharges.add("Safety Incharge ${safetyIncharges.length + 1}");
    Get.snackbar(
      'Safety Incharge Added',
      'Safety incharge added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void setEquipment(String? value) {
    equipment.value = value ?? '';
  }

  void setInjuryNature(String? value) {
    injuryNature.value = value ?? '';
  }

  void setAccidentType(String? value) {
    accidentType.value = value ?? '';
  }

  void setSeverity(String? value) {
    severity.value = value ?? '';
  }

  void addInjuredPeople() {
    // Implement add injured people logic
    injuredPeople.add("Person ${injuredPeople.length + 1}");
    Get.snackbar(
      'Injured Person Added',
      'Injured person added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  void submitIncidentReport() {
    if (formKey.currentState?.validate() ?? false) {
      if (accidentType.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please select accident type',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      if (severity.value.isEmpty) {
        Get.snackbar(
          'Required Field',
          'Please select severity',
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
          'Incident report submitted successfully',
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
    workActivityController.clear();
    descriptionController.clear();
    locationController.clear();
    photos.clear();
    selectedDateTime.value = null;
    correctiveAction.value = '';
    contractorFirm.value = '';
    siteEngineers.clear();
    safetyIncharges.clear();
    equipment.value = '';
    injuryNature.value = '';
    accidentType.value = '';
    severity.value = '';
    injuredPeople.clear();
  }
}
