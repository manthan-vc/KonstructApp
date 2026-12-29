// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:ndialog/ndialog.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/bottomNav/screen/bottom_navigation_screen.dart';
import 'package:konstruct/src/login/model/token_model.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';
import 'package:konstruct/src/security/securityBottomBar/screens/security_bottom_navigation_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../pushNotification/firebase_api.dart';
import '../../../widget/loading_dialog.dart';
import '../../staff/staffBottomBar/screens/staff_bottom_navigation_screen.dart';

class LoginController extends GetxController {
  final userNameController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordVisible = false.obs;

  // Add this method to toggle visibility
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> postLogin() async {
    if (userNameController.text.isEmpty) {
      showToastDialog(msg: "Enter Username");
      return;
    }
    if (passwordController.text.isEmpty) {
      showToastDialog(msg: "Enter Password");
      return;
    }
    final CustomProgressDialog pd =
        loadingPleaseWaitDialog(context: Get.context!);
    pd.show();
    try {
      String body = jsonEncode({
        "username": userNameController.text,
        "password": passwordController.text,
      });
      final response = await postHttp(ApplicationUrl.login, body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final date = DateTime.now();
        final parsed = jsonDecode(response.body);
        TokenModel tokenModel = TokenModel.fromJson(parsed);
        Map<String, dynamic> decodeToken =
            JwtDecoder.decode(tokenModel.access ?? "");
        ProfileModel profile = ProfileModel.fromJson(decodeToken);
        await LocalPreference.setUserID(profile.userId ?? 0);
        await LocalPreference.setUserName(profile.username ?? "");
        await LocalPreference.setEmail(profile.email ?? "");
        await LocalPreference.setMobile(profile.phoneNumber ?? "");
        await LocalPreference.setHasAccess(profile.hasAccess ?? false);
        await LocalPreference.setIsClient(profile.isClient ?? false);
        await LocalPreference.setIsManager(profile.isManager ?? false);
        await LocalPreference.setOrg(profile.org ?? 0);
        await LocalPreference.setSuperAdmin(profile.superadmin ?? false);
        await LocalPreference.setSafetyOfficer(
            profile.isSafetyOfficer ?? false);
        await LocalPreference.setIsMakerInternal(profile.userType ?? "");
        await LocalPreference.setContractorName(profile.contractorName ?? "");
        // await LocalPreference.setAccessList(jsonEncode(profile.accesses));
        List<Accesses> uniqueAccesses = getUniqueProjects(profile.accesses);
        await LocalPreference.setAccessList(
            jsonEncode(uniqueAccesses.map((v) => v.toJson()).toList()));
        await LocalPreference.setLogin(true);
        await LocalPreference.setLoginDate(date.toString());
        await LocalPreference.setAccessToken(tokenModel.access ?? "");
        await LocalPreference.setRefreshToken(tokenModel.refresh ?? "");
        await LocalPreference.setProfileImage(profile.profileImage ?? "");
        await LocalPreference.setRoleList(jsonEncode(profile.roles));

        await FirebaseApi().initNotification(null);
        if (pd.isShowed) {
          pd.dismiss();
        }
        if (profile.roles!.any(
          (v) => v == "SECURITY_GUARD",
        )) {
          Get.off(() => SecurityBottomNavigationScreen());
        } else if (profile.roles!.any(
          (v) => v == "STAFF",
        )) {
          Get.off(() => StaffBottomNavigationScreen());
        } else {
          Get.off(() => BottomNavigationScreen());
        }
      } else {
        if (pd.isShowed) {
          pd.dismiss();
        }
        final parsed = jsonDecode(response.body);
        showToastDialog(msg: "${parsed['detail']}");
      }
    } catch (e) {
      if (pd.isShowed) {
        pd.dismiss();
      }
      showToastDialog(msg: e.toString());
    }
  }

  List<Accesses> getUniqueProjects(List<Accesses>? accesses) {
    if (accesses == null || accesses.isEmpty) return [];

    final Map<int, Accesses> uniqueMap = {};

    for (var access in accesses) {
      if (access.projectId != null &&
          !uniqueMap.containsKey(access.projectId)) {
        uniqueMap[access.projectId!] = access;
      }
    }

    return uniqueMap.values.toList();
  }

  Future<void> tokenUpdate() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      log("FCM Token: $token");
      if (token != null && token.isNotEmpty) {
        await FirebaseApi.registerDeviceToken(token);
      }
    } catch (e) {
      log("FCM Token Register Error: $e");
    }
  }
}
