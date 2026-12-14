// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class CreateTrainingEventController extends GetxController {
  // Form Controllers
  final eventNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final venueController = TextEditingController();
  final dateController = TextEditingController();
  final timeController = TextEditingController();
  final maxParticipantsController = TextEditingController();
  final instructorController = TextEditingController();

  // Observable variables
  var selectedEventType = ''.obs;
  var selectedDate = Rxn<DateTime>();
  var selectedTime = Rxn<TimeOfDay>();
  var isLoading = false.obs;
  var eventNameCharCount = 0.obs;
  var descriptionCharCount = 0.obs;
  var venueCharCount = 0.obs;

  // Event/Training Types
  final eventTypes = [
    'On-Site Training',
    'Off-Site Training',
    'Specialised Training',
    'Other EHS Events',
    'Pep Talk'
  ].obs;

  // Form validation
  var formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    // Listen to text changes for character count
    eventNameController.addListener(() {
      eventNameCharCount.value = eventNameController.text.length;
    });

    descriptionController.addListener(() {
      descriptionCharCount.value = descriptionController.text.length;
    });

    venueController.addListener(() {
      venueCharCount.value = venueController.text.length;
    });
  }

  @override
  void onClose() {
    // Dispose controllers
    eventNameController.dispose();
    descriptionController.dispose();
    venueController.dispose();
    dateController.dispose();
    timeController.dispose();
    maxParticipantsController.dispose();
    instructorController.dispose();
    super.onClose();
  }

  // Select event type
  void selectEventType(String type) {
    selectedEventType.value = type;
    Get.back(); // Close dropdown
  }

  // Date picker
  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (picked != null) {
      selectedDate.value = picked;
      dateController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  // Time picker
  Future<void> selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime.value ?? TimeOfDay.now(),
    );

    if (picked != null) {
      selectedTime.value = picked;
      timeController.text = picked.format(context);
    }
  }

  // Validate form
  bool validateForm() {
    if (selectedEventType.value.isEmpty) {
      Get.snackbar(
        'Validation Error',
        'Please select an event/training type',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return false;
    }

    return formKey.currentState?.validate() ?? false;
  }

  // Create event
  Future<void> createEvent() async {
    if (!validateForm()) return;

    try {
      isLoading.value = true;

      // Simulate API call
      await Future.delayed(Duration(seconds: 2));

      // Show success message
      Get.snackbar(
        'Success',
        'Training event created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        colorText: Colors.white,
      );

      // Navigate back
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to create event. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form
  void clearForm() {
    eventNameController.clear();
    descriptionController.clear();
    venueController.clear();
    dateController.clear();
    timeController.clear();
    maxParticipantsController.clear();
    instructorController.clear();
    selectedEventType.value = '';
    selectedDate.value = null;
    selectedTime.value = null;
  }
}
