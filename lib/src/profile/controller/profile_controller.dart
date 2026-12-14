// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';
import 'package:konstruct/src/profile/model/updated_image_model.dart';

class ProfileController extends GetxController {
  RxInt userID = 0.obs;
  RxInt org = 0.obs;
  RxString userRole = ''.obs;
  RxString userName = ''.obs;
  RxString email = ''.obs;
  RxString mobile = ''.obs;
  RxString time = ''.obs;
  RxBool hasAccess = false.obs;
  RxBool isClient = false.obs;
  RxBool isManager = false.obs;
  RxBool superAdmin = false.obs;
  var accessProject = <Accesses>[].obs;
  final profileImage = ''.obs;
  final RxBool isUploadingFace = false.obs;
  final Rxn<File> selectedProfilePhoto = Rxn<File>();

  void fetchLoginDetails() async {
    userID.value = await LocalPreference.getUserID();
    userName.value = await LocalPreference.getUserName();
    email.value = await LocalPreference.getEmail();
    mobile.value = await LocalPreference.getMobile();
    profileImage.value = await LocalPreference.getProfileImage();
    hasAccess.value = await LocalPreference.getHasAccess();
    isManager.value = await LocalPreference.getIsManager();
    isClient.value = await LocalPreference.getIsClient();
    org.value = await LocalPreference.getOrg();
    superAdmin.value = await LocalPreference.getSuperAdmin();
    accessProject.value = await LocalPreference.getAccessList() ?? [];
    time.value = await LocalPreference.getLoginDate();
    userRole.value = await LocalPreference.getRole();
  }

  Future<void> enrollFace(File photoFile) async {
    try {
      isUploadingFace.value = true;
      final url = '${ApplicationUrl.baseUrl}/users/v2/face/enroll/';
      final fields = {
        'user_id': userID.value.toString(),
        'replace': 'true',
      };

      final response = await postHttpTokenAttchement(
        url,
        fields,
        [photoFile],
        ['photo'],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Parse the response to get the uploaded image URL
        final responseData = json.decode(response.body);
        final uploadImageModel = UploadImageModel.fromJson(responseData);

        // Update profile image in both state and local storage
        if (uploadImageModel.photoUrl != null &&
            uploadImageModel.photoUrl!.isNotEmpty) {
          profileImage.value = uploadImageModel.photoUrl!;
          await LocalPreference.setProfileImage(uploadImageModel.photoUrl!);
        }

        // Clear the selected photo since we now have the server URL
        selectedProfilePhoto.value = null;

        Fluttertoast.showToast(
          msg: 'Face enrolled successfully',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.green,
        );

        debugPrint('Profile image updated: ${uploadImageModel.photoUrl}');
      } else {
        final error = json.decode(response.body);
        Fluttertoast.showToast(
          msg: error['message'] ?? 'Failed to enroll face',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.red,
      );
      debugPrint('Error enrolling face: $e');
    } finally {
      isUploadingFace.value = false;
    }
  }
}
