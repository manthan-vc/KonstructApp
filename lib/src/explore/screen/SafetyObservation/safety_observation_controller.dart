// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';

class SafetyObservationWebController extends GetxController {
  var isApiLoading = false.obs;
  var errorMessage = ''.obs;
  var finalUrl = ''.obs;

  var observations = <Map<String, dynamic>>[].obs;
  var isListLoading = false.obs;
  var userRole = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _fetchUserRole();
    fetchMobileLoginUrl();
    fetchObservations();
  }

  Future<void> _fetchUserRole() async {
    userRole.value = await LocalPreference.getRole();
  }

  Future<void> fetchObservations() async {
    isListLoading.value = true;
    final selectedProject = await LocalPreference.getSelectedProject();
    final projectID = selectedProject?.projectId?.toString() ?? '';

    final orgId = await LocalPreference.getOrg();
    final orgIdStr = orgId != null ? orgId.toString() : '';

    String url =
        'https://konstruct.world/checklists/safety/observations/?assigned_to_me=true&template_type=OBSERVATION';

    if (projectID.isNotEmpty) {
      url += '&project_id=$projectID';
    }
    if (orgIdStr.isNotEmpty) {
      url += '&org_id=$orgIdStr';
    }

    final response = await getHttp(url);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final parsed = jsonDecode(response.body);
      if (parsed is List) {
        observations.value =
            parsed.map((e) => e as Map<String, dynamic>).toList();
      }
    } else {
      errorMessage.value = 'Failed to load observations';
    }
    isListLoading.value = false;
  }

  Future<void> fetchMobileLoginUrl() async {
    isApiLoading.value = true;
    errorMessage.value = '';
    finalUrl.value = '';

    try {
      // final userId = await LocalPreference.getUserID(); // Commented out user_id
      final selectedProject = await LocalPreference.getSelectedProject();
      final projectId = selectedProject?.projectId;
      final role = await LocalPreference.getRole();

      final url =
          '${ApplicationUrl.baseUrlUser}auth/create-mobile-login-token/';

      final Map<String, dynamic> bodyMap = {};
      // bodyMap["user_id"] = userId; // Commented out user_id as requested
      if (projectId != null) {
        bodyMap["project_id"] = projectId;
      }
      if (role.isNotEmpty) {
        bodyMap["role"] = role;
      }
      bodyMap["redirect"] = "/safety/observations";

      final response = await postHttpToken(url, jsonEncode(bodyMap));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        final String? mobileLoginUrl = parsed['mobile_login_url'];

        if (mobileLoginUrl != null && mobileLoginUrl.isNotEmpty) {
          String redirectUrl = mobileLoginUrl;
          if (!redirectUrl.contains('redirect=')) {
            if (redirectUrl.contains('?')) {
              redirectUrl = '$redirectUrl&redirect=/safety/observations';
            } else {
              redirectUrl = '$redirectUrl?redirect=/safety/observations';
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
    } catch (e) {
      errorMessage.value = 'An error occurred: $e';
    } finally {
      isApiLoading.value = false;
    }
  }
}
