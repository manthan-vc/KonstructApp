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
import '../../../profile/model/profile_model.dart';

class StaffHomeController extends GetxController {
  RxString name = "".obs;
  var accessList = <Accesses>[].obs;
  final RxBool isLoading = false.obs;
  final Rxn<File> selectedPhoto = Rxn<File>();

  void loadName() async {
    name.value = await LocalPreference.getUserName();
    accessList.value = await LocalPreference.getAccessList() ?? [];
  }

  @override
  void onInit() {
    loadName();
    super.onInit();
  }

  Future<void> pickPhoto() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        selectedPhoto.value = File(pickedFile.path);
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to capture image: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> markAttendance() async {
    // Pick photo first
    await pickPhoto();

    if (selectedPhoto.value == null) {
      Fluttertoast.showToast(
        msg: 'Photo is required for attendance',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Get user ID from local preference
      final userId = await LocalPreference.getUserID();

      // Get project ID from access list
      final projectId =
          accessList.isNotEmpty ? accessList.first.projectId : null;

      if (userId == null || projectId == null) {
        Fluttertoast.showToast(
          msg: 'User or Project information missing',
          toastLength: Toast.LENGTH_SHORT,
        );
        return;
      }

      final url = '${ApplicationUrl.baseUrl}/users/v2/attendance/mark/';

      final fields = {
        'user_id': userId.toString(),
        'project_id': projectId.toString(),
      };

      final response = await postHttpTokenAttchement(
        url,
        fields,
        [selectedPhoto.value!],
        ['photo'],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
          msg: 'Attendance marked successfully',
          toastLength: Toast.LENGTH_LONG,
        );
        selectedPhoto.value = null; // Clear photo after success
      } else {
        final error = json.decode(response.body);
        Fluttertoast.showToast(
          msg: error['message'] ?? 'Failed to mark attendance',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        toastLength: Toast.LENGTH_LONG,
      );
      debugPrint('Error marking attendance: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
