// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';

class AddStaffController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final aadhaarController = TextEditingController();
  final RxBool isLoading = false.obs;
  final Rxn<File> selectedPhoto = Rxn<File>();
  int? projectId;

  @override
  void onInit() {
    super.onInit();
    _initProjectId();
  }

  Future<void> _initProjectId() async {
    final projects = await LocalPreference.getAccessList();
    projectId = projects?.first.projectId ?? 0;
  }

  Future<void> pickPhoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        selectedPhoto.value = File(pickedFile.path);
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to pick image: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> onboardStaff() async {
    if (!formKey.currentState!.validate()) return;
    if (selectedPhoto.value == null) {
      Fluttertoast.showToast(
        msg: 'Please select a photo',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    try {
      isLoading.value = true;
      final url = '${ApplicationUrl.baseUrl}/users/v2/staffs/onboard/';

      final fields = {
        'project_id': projectId.toString(),
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'phone_number': phoneController.text.trim(),
        'adhaarcard_nummmber': aadhaarController.text.trim(),
      };

      final response = await postHttpTokenAttchement(
        url,
        fields,
        [selectedPhoto.value!],
        ['photo'],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Staff onboarded successfully',
          toastLength: Toast.LENGTH_LONG,
        );
        Get.back(result: true);
      } else {
        final error = json.decode(response.body);
        Fluttertoast.showToast(
          msg: error['message'] ?? 'Failed to onboard staff',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        toastLength: Toast.LENGTH_LONG,
      );
      debugPrint('Error onboarding staff: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    aadhaarController.dispose();
    super.onClose();
  }
}
