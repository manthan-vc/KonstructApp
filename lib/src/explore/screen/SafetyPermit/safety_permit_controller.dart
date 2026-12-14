// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/sessions/local_preference.dart';
import '../../../../constant/application_url.dart';

class SafetyPermitController extends GetxController {
  var isApiLoading = false.obs;
  var errorMessage = ''.obs;
  var finalUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMobileLoginUrl();
  }

  Future<void> fetchMobileLoginUrl() async {
    isApiLoading.value = true;
    errorMessage.value = '';
    finalUrl.value = '';

    // final userId = await LocalPreference.getUserID(); // Commented out user_id
    final selectedProject = await LocalPreference.getSelectedProject();
    final projectId = selectedProject?.projectId;
    final role = await LocalPreference.getRole();

    final url = '${ApplicationUrl.baseUrlUser}auth/create-mobile-login-token/';

    final Map<String, dynamic> bodyMap = {};
    // bodyMap["user_id"] = userId; // Commented out user_id as requested
    if (projectId != null) {
      bodyMap["project_id"] = projectId;
    }
    if (role.isNotEmpty) {
      bodyMap["role"] = role;
    }
    bodyMap["redirect"] = "/safety/permit";

    final response = await postHttpToken(url, jsonEncode(bodyMap));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final parsed = jsonDecode(response.body);
      final String? mobileLoginUrl = parsed['mobile_login_url'];

      if (mobileLoginUrl != null && mobileLoginUrl.isNotEmpty) {
        String redirectUrl = mobileLoginUrl;
        if (!redirectUrl.contains('redirect=')) {
          if (redirectUrl.contains('?')) {
            redirectUrl = '$redirectUrl&redirect=/safety/permit';
          } else {
            redirectUrl = '$redirectUrl?redirect=/safety/permit';
          }
        }
        finalUrl.value = redirectUrl;
      } else {
        errorMessage.value =
            'Failed to retrieve mobile login URL from response.';
      }
    } else {
      errorMessage.value =
          'Failed to authenticate: Status code ${response.statusCode}';
    }
    isApiLoading.value = false;
  }
}
