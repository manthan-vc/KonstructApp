// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import '../../../../../apiServices/core_http.dart';
import '../../../constant/application_url.dart';
import '../MIRForm/users_model.dart';
import 'mir_model.dart';

class MyMirsController extends GetxController {
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var isGeneratingPdf = false.obs;
  var mirs = <MirModel>[].obs;
  var errorMessage = ''.obs;
  var totalCount = 0.obs;
  var currentPage = 1.obs;
  var hasMore = false.obs;

  // For MIR Detail
  var isLoadingDetail = false.obs;
  var mirDetail = Rxn<MirModel>();
  var detailErrorMessage = ''.obs;
  var users = <UserModel>[].obs;
  var isLoadingUsers = false.obs;
  var selectedUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    fetchMirs();
  }

  String _getFriendlyErrorMessage(dynamic e) {
    final str = e.toString();
    if (e is SocketException ||
        str.contains('SocketException') ||
        str.contains('Failed host lookup') ||
        str.contains('Network is unreachable') ||
        str.contains('Connection reset') ||
        str.contains('ClientException')) {
      return 'Please check your internet connection and try again.';
    } else if (str.contains('TimeoutException')) {
      return 'Connection timed out. Please try again.';
    }
    return 'Something went wrong. Please try again later.';
  }

  Future<void> fetchMirs({bool silent = false, MirModel? ensureMir}) async {
    if (!silent) {
      isLoading.value = true;
      errorMessage.value = '';
    }
    currentPage.value = 1;

    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      final url =
          '${ApplicationUrl.baseUrl}users/mir/?only_assigned=1&project_id=${selectedProject?.projectId.toString()}&page=1';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List data = decoded is Map<String, dynamic>
            ? (decoded['results'] as List? ?? [])
            : (decoded is List ? decoded : []);
        if (decoded is Map<String, dynamic>) {
          totalCount.value = (decoded['count'] as num?)?.toInt() ?? data.length;
          hasMore.value = decoded['next'] != null;
        } else {
          totalCount.value = data.length;
          hasMore.value = false;
        }
        final fetched = data.map((json) => MirModel.fromJson(json)).toList();
        if (ensureMir != null &&
            ensureMir.id != 0 &&
            !fetched.any((m) => m.id == ensureMir.id)) {
          fetched.insert(0, ensureMir);
          totalCount.value = totalCount.value + 1;
        }
        mirs.value = fetched;
      } else if (!silent) {
        errorMessage.value =
            'Failed to load MIRs. (Code: ${response.statusCode})';
      }
    } catch (e, stackTrace) {
      log('Error fetching MIRs: $e', stackTrace: stackTrace);
      if (!silent) {
        errorMessage.value = _getFriendlyErrorMessage(e);
      }
    } finally {
      if (!silent) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreMirs() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    isLoadingMore.value = true;
    final nextPage = currentPage.value + 1;

    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      final url =
          '${ApplicationUrl.baseUrl}users/mir/?only_assigned=1&project_id=${selectedProject?.projectId.toString()}&page=$nextPage';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List data = decoded is Map<String, dynamic>
            ? (decoded['results'] as List? ?? [])
            : (decoded is List ? decoded : []);
        if (decoded is Map<String, dynamic>) {
          totalCount.value =
              (decoded['count'] as num?)?.toInt() ?? totalCount.value;
          hasMore.value = decoded['next'] != null;
        } else {
          hasMore.value = false;
        }
        final fetched = data.map((json) => MirModel.fromJson(json)).toList();
        final existingIds = mirs.map((m) => m.id).toSet();
        mirs.addAll(fetched.where((m) => !existingIds.contains(m.id)));
        currentPage.value = nextPage;
      }
    } catch (e, stackTrace) {
      log('Error loading more MIRs: $e', stackTrace: stackTrace);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> fetchMirDetail(int mirId) async {
    isLoadingDetail.value = true;
    detailErrorMessage.value = '';
    mirDetail.value = null;

    try {
      final url = '${ApplicationUrl.baseUrl}users/mir/$mirId/';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        log(response.body);
        mirDetail.value = MirModel.fromJson(data);
      } else {
        detailErrorMessage.value =
            'Failed to load MIR details. (Code: ${response.statusCode})';
      }
    } catch (e) {
      detailErrorMessage.value = _getFriendlyErrorMessage(e);
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<String?> generatePdf() async {
    if (mirDetail.value == null) {
      Get.snackbar("Error", "No MIR details available",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return null;
    }

    isGeneratingPdf.value = true;
    try {
      final mir = mirDetail.value!;

      final url =
          '${ApplicationUrl.baseUrl}users/mir/${mir.id.toString()}/export-pdf/?include_attachments=1';

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final output = await getTemporaryDirectory();
        final fileName =
            "MIR_${mir.mirNumber.replaceAll('/', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf";
        final file = File("${output.path}/$fileName");
        await file.writeAsBytes(response.bodyBytes);
        isGeneratingPdf.value = false;
        Get.snackbar("Success", "PDF generated successfully",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);

        return file.path;
      } else {
        Get.snackbar(
          "Error",
          "Failed to download PDF (${response.statusCode})",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return null;
      }
    } catch (e) {
      isGeneratingPdf.value = false;
      Get.snackbar("Error", "Failed to generate PDF: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      print('PDF Generation Error: $e');
      return null;
    }
  }

// Add forwardMir method
  Future<void> forwardMir(int mirId, int toUserId,
      {String comment = ""}) async {
    try {
      final url = "${ApplicationUrl.baseUrl}users/mir/$mirId/forward/";
      final body = jsonEncode({
        "comment": comment.isNotEmpty
            ? comment
            : "Forwarded via app", // Dynamic comment or default
        "to_user_id": toUserId
      });
      final response = await postHttpToken(url, body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "MIR forwarded successfully",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue,
            colorText: Colors.white);
        await refreshMirDetail(mirId);
      } else {
        Get.snackbar("Error", "Failed to forward MIR: ${response.statusCode}",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Error forwarding MIR: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

// Add fetchUsers method (same as your users_model.dart)
  Future<void> fetchUsers(int projectId) async {
    try {
      isLoadingUsers.value = true;
      users.clear();
      selectedUser.value = null;

      String url =
          '${ApplicationUrl.baseUrl}users/by-project/?project_id=$projectId';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        users.value = data.map((json) => UserModel.fromJson(json)).toList();
      } else {
        Get.snackbar('Error', 'Failed to load users',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Error loading users: $e',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoadingUsers.value = false;
    }
  }

  Future<void> acceptMir(int mirId) async {
    try {
      final url = "${ApplicationUrl.baseUrl}users/mir/$mirId/accept/";
      final body = jsonEncode({"comment": "Accepted via inbox."});
      final response = await postHttpToken(url, body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "MIR accepted successfully",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        await refreshMirDetail(mirId); // Refresh details after accept
      } else {
        print(response.body);
        Get.snackbar("Error", "Failed to accept MIR: ${response.statusCode}",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Error accepting MIR: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  Future<void> rejectMir(int mirId, String comment) async {
    try {
      final url = "${ApplicationUrl.baseUrl}users/mir/$mirId/reject/";
      final body = jsonEncode({"comment": comment});
      print("Reject URL: $url"); // Debug
      print("Reject Body: $body"); // Debug
      final response = await postHttpToken(url, body);

      print("Reject Response: ${response.statusCode}"); // Debug
      print("Response Body: ${response.body}"); // Debug

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "MIR rejected successfully",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
        await refreshMirDetail(mirId);
      } else {
        Get.snackbar("Error",
            "Failed to reject MIR: ${response.statusCode}\n${response.body}",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Error rejecting MIR: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  Future<void> refreshMirs() async {
    await fetchMirs();
  }

  Future<void> refreshMirDetail(int mirId) async {
    await fetchMirDetail(mirId);
  }

  // Helper method to format date
  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  // Helper method to format date with time
  String formatDateTime(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString).toLocal();
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  // Helper method to get status color
  String getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return '0xFFFFA726'; // Orange
      case 'APPROVED':
        return '0xFF66BB6A'; // Green
      case 'REJECTED':
        return '0xFFEF5350'; // Red
      case 'DRAFT':
        return '0xFF9E9E9E'; // Grey
      default:
        return '0xFF42A5F5'; // Blue
    }
  }
}
