// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
import 'package:konstruct/widget/pdfView/pdf_viewer_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import 'observation_item_model.dart';
import 'observation_items_controller.dart';

class ObservationItemDetailController extends GetxController {
  final int itemId;

  ObservationItemDetailController({required this.itemId});

  var isLoading = false.obs;
  var isSubmitting = false.obs;
  var isApproving = false.obs;
  var isRejecting = false.obs;
  var isDownloadingReport = false.obs;
  var isPreviewingReport = false.obs;
  var isMaker = false.obs;
  var isChecker = false.obs;
  var errorMessage = ''.obs;

  var observationDetail = Rxn<ObservationDetailModel>();
  var observationHeader = Rxn<ObservationHeader>();
  var observationItems = <ObservationItemModel>[].obs;
  var observationItem = Rxn<ObservationItemModel>();
  var selectedItemIndex = 0.obs; // 0-based index or -1 for All

  final TextEditingController remarkController = TextEditingController();
  final TextEditingController actionTakenController = TextEditingController();
  final TextEditingController reviewRemarkController = TextEditingController();
  var actionFiles = <File>[].obs;
  var complianceFiles = <File>[].obs;
  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    checkUserRole();
    fetchObservationDetail();
  }

  @override
  void onClose() {
    remarkController.dispose();
    actionTakenController.dispose();
    reviewRemarkController.dispose();
    super.onClose();
  }

  void selectItem(int index) {
    if (index >= 0 && index < observationItems.length) {
      selectedItemIndex.value = index;
      observationItem.value = observationItems[index];
    } else if (index == -1) {
      selectedItemIndex.value = -1;
    }
  }

  Future<void> previewPdf() async {
    try {
      isPreviewingReport.value = true;

      final targetId = observationDetail.value?.id ??
          observationHeader.value?.id ??
          (observationItem.value?.observation != null &&
                  observationItem.value!.observation != 0
              ? observationItem.value!.observation
              : itemId);

      final url =
          "${ApplicationUrl.baseUrlCheckList}observations/$targetId/report/pdf/";
      debugPrint("Previewing Observation Report from: $url");

      final response = await getHttp(url);
      debugPrint("Preview Report Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'] ?? '';
        final bodyStr = response.body.trim();

        // Check if response is JSON with a download link
        if (contentType.contains('application/json') ||
            (bodyStr.startsWith('{') && bodyStr.endsWith('}'))) {
          try {
            final data = jsonDecode(bodyStr);
            final fileUrl = data['download_url'] ??
                data['url'] ??
                data['file_url'] ??
                data['pdf_url'] ??
                data['report_url'] ??
                data['file'] ??
                data['report'];

            if (fileUrl != null && fileUrl.toString().startsWith('http')) {
              final pdfResponse = await getHttp(fileUrl.toString());
              if (pdfResponse.statusCode == 200) {
                final tempDir = await getTemporaryDirectory();
                final filePath =
                    '${tempDir.path}/Observation_Report_${targetId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
                final file = File(filePath);
                await file.writeAsBytes(pdfResponse.bodyBytes);

                Get.to(() => PdfViewerScreen(
                      filePath: filePath,
                      fileName: 'Observation_Report_$targetId.pdf',
                      isPreviewFile: true,
                      onDownload: () => downloadReport(),
                    ));
                return;
              } else {
                await launchUrl(Uri.parse(fileUrl.toString()),
                    mode: LaunchMode.externalApplication);
                return;
              }
            }
          } catch (e) {
            debugPrint("JSON parse error for report preview: $e");
          }
        }

        // Response is raw PDF bytes
        final tempDir = await getTemporaryDirectory();
        final filePath =
            '${tempDir.path}/Observation_Report_${targetId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        Get.to(() => PdfViewerScreen(
              filePath: filePath,
              fileName: 'Observation_Report_$targetId.pdf',
              isPreviewFile: true,
              onDownload: () => downloadReport(),
            ));
      } else {
        Get.snackbar(
          "Preview Failed",
          "Failed to preview report [Status ${response.statusCode}]",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Error previewing report: $e");
      Get.snackbar(
        "Preview Error",
        "An error occurred while previewing report: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isPreviewingReport.value = false;
    }
  }

  Future<void> downloadReport() async {
    try {
      isDownloadingReport.value = true;

      final targetId = observationDetail.value?.id ??
          observationHeader.value?.id ??
          (observationItem.value?.observation != null &&
                  observationItem.value!.observation != 0
              ? observationItem.value!.observation
              : itemId);

      final url =
          "${ApplicationUrl.baseUrlCheckList}observations/$targetId/report/pdf/";
      debugPrint("Downloading Observation Report from: $url");

      final response = await getHttp(url);
      debugPrint("Download Report Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'] ?? '';
        final bodyStr = response.body.trim();

        // Check if response is JSON with a download link
        if (contentType.contains('application/json') ||
            (bodyStr.startsWith('{') && bodyStr.endsWith('}'))) {
          try {
            final data = jsonDecode(bodyStr);
            final fileUrl = data['download_url'] ??
                data['url'] ??
                data['file_url'] ??
                data['pdf_url'] ??
                data['report_url'] ??
                data['file'] ??
                data['report'];

            if (fileUrl != null && fileUrl.toString().startsWith('http')) {
              final pdfResponse = await getHttp(fileUrl.toString());
              if (pdfResponse.statusCode == 200) {
                final tempDir = await getTemporaryDirectory();
                final filePath =
                    '${tempDir.path}/Observation_Report_${targetId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
                final file = File(filePath);
                await file.writeAsBytes(pdfResponse.bodyBytes);

                Get.to(() => PdfViewerScreen(
                      filePath: filePath,
                      fileName: 'Observation_Report_$targetId.pdf',
                    ));
                return;
              } else {
                await launchUrl(Uri.parse(fileUrl.toString()),
                    mode: LaunchMode.externalApplication);
                return;
              }
            }
          } catch (e) {
            debugPrint("JSON parse error for report download: $e");
          }
        }

        // Response is raw PDF bytes
        final tempDir = await getTemporaryDirectory();
        final filePath =
            '${tempDir.path}/Observation_Report_${targetId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        Get.to(() => PdfViewerScreen(
              filePath: filePath,
              fileName: 'Observation_Report_$targetId.pdf',
            ));
      } else {
        Get.snackbar(
          "Download Failed",
          "Failed to download report [Status ${response.statusCode}]",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Error downloading report: $e");
      Get.snackbar(
        "Download Error",
        "An error occurred while downloading report: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isDownloadingReport.value = false;
    }
  }

  Future<void> checkUserRole() async {
    final String role = (await LocalPreference.getRole()).trim().toUpperCase();
    isMaker.value = role.contains("MAKER");
    isChecker.value = role.contains("CHECKER");
  }

  Future<void> fetchObservationDetail() async {
    try {
      await checkUserRole();
      isLoading.value = true;
      errorMessage.value = '';

      final url = "${ApplicationUrl.baseUrlCheckList}observations/$itemId/";
      debugPrint("Fetching Observation Detail URL: $url");
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic>) {
          final detail = ObservationDetailModel.fromJson(parsed);
          observationDetail.value = detail;
          observationHeader.value = detail.header;
          observationItems.value = detail.items;

          if (detail.items.isNotEmpty) {
            if (selectedItemIndex.value >= detail.items.length ||
                selectedItemIndex.value < 0) {
              selectedItemIndex.value = 0;
            }
            observationItem.value = detail.items[selectedItemIndex.value];
          } else {
            observationItem.value = ObservationItemModel.fromJson(parsed);
          }
        } else if (parsed is List && parsed.isNotEmpty) {
          final List<ObservationItemModel> list = [];
          for (final it in parsed) {
            if (it is Map<String, dynamic>) {
              list.add(ObservationItemModel.fromJson(it));
            }
          }
          observationItems.value = list;
          if (list.isNotEmpty) {
            observationHeader.value = list.first.observationHeader;
            observationItem.value = list.first;
          }
        } else {
          errorMessage.value = "Invalid observation detail data format.";
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        errorMessage.value = "Your session has expired. Please log in again.";
      } else if (response.statusCode >= 500) {
        errorMessage.value =
            "Server is temporarily unavailable. Please try again later.";
      } else {
        errorMessage.value =
            "Unable to load observation details right now. Please try again.";
      }
    } catch (e) {
      debugPrint("Error fetching observation detail: $e");
      final str = e.toString().toLowerCase();
      if (str.contains('socketexception') ||
          str.contains('failed host lookup') ||
          str.contains('network is unreachable') ||
          str.contains('clientexception') ||
          str.contains('connection refused') ||
          str.contains('connection closed') ||
          str.contains('connection reset') ||
          str.contains('handshakeexception')) {
        errorMessage.value =
            "No Internet Connection. Please check your network and try again.";
      } else if (str.contains('timeoutexception') ||
          str.contains('timed out')) {
        errorMessage.value =
            "Request timed out. Please check your connection and try again.";
      } else {
        errorMessage.value =
            "Something went wrong while loading observation details. Please try again.";
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Pick action plan photo from camera or gallery (with Mark Image support & multi-image)
  Future<void> pickActionPhoto(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final pickedFile = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          final markedFile = await Get.to<File?>(
            () => MarkImageScreen(imageFile: File(pickedFile.path)),
          );
          final fileToAdd = markedFile ?? File(pickedFile.path);
          actionFiles.add(fileToAdd);
        }
      } else {
        final List<XFile> pickedList = await _picker.pickMultiImage(
          imageQuality: 85,
        );
        if (pickedList.isNotEmpty) {
          for (final xFile in pickedList) {
            final markedFile = await Get.to<File?>(
              () => MarkImageScreen(imageFile: File(xFile.path)),
            );
            final fileToAdd = markedFile ?? File(xFile.path);
            actionFiles.add(fileToAdd);
          }
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void removeActionFile(int index) {
    if (index >= 0 && index < actionFiles.length) {
      actionFiles.removeAt(index);
    }
  }

  /// Pick compliance photo for Checker (Camera or Gallery)
  Future<void> pickCompliancePhoto(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final pickedFile = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        if (pickedFile != null) {
          final markedFile = await Get.to<File?>(
            () => MarkImageScreen(imageFile: File(pickedFile.path)),
          );
          final fileToAdd = markedFile ?? File(pickedFile.path);
          complianceFiles.add(fileToAdd);
        }
      } else {
        final List<XFile> pickedList = await _picker.pickMultiImage(
          imageQuality: 85,
        );
        if (pickedList.isNotEmpty) {
          for (final xFile in pickedList) {
            final markedFile = await Get.to<File?>(
              () => MarkImageScreen(imageFile: File(xFile.path)),
            );
            final fileToAdd = markedFile ?? File(xFile.path);
            complianceFiles.add(fileToAdd);
          }
        }
      }
    } catch (e) {
      debugPrint("Error picking compliance image: $e");
    }
  }

  void removeComplianceFile(int index) {
    if (index >= 0 && index < complianceFiles.length) {
      complianceFiles.removeAt(index);
    }
  }

  /// Trigger Start Work API call for Maker (for specific item)
  Future<void> startWork({int? targetItemId}) async {
    final int targetItemObsId =
        targetItemId ?? (observationItem.value?.id ?? 0);
    if (targetItemObsId == 0) return;

    try {
      isSubmitting.value = true;
      final userId = await LocalPreference.getUserID();
      final userName = await LocalPreference.getUserName();
      final role = await LocalPreference.getRole();

      final url =
          "${ApplicationUrl.baseUrlCheckList}observation-items/$targetItemObsId/start_work/";

      final bodyData = jsonEncode({
        "performed_by_id": userId,
        "performed_by_name": userName.isNotEmpty ? userName : "KTMaker",
        "performed_by_role_name":
            role.isNotEmpty ? role.toLowerCase() : "maker",
        "remark": remarkController.text.trim(),
      });

      debugPrint("Start Work URL: $url");
      debugPrint("Start Work Payload: $bodyData");

      final response = await postHttpToken(url, bodyData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          "Success",
          "Work started successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        remarkController.clear();
        await fetchObservationDetail(); // Refresh the detail screen
      } else {
        Get.snackbar(
          "Error",
          "Failed to start work [${response.statusCode}]: ${response.body}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Exception while starting work: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Trigger Resolve Observation API call for Maker (for specific item)
  Future<void> resolveObservation({int? targetItemId}) async {
    final int targetItemObsId =
        targetItemId ?? (observationItem.value?.id ?? 0);
    if (targetItemObsId == 0) return;

    final actionText = actionTakenController.text.trim();
    if (actionText.isEmpty) {
      Get.snackbar(
        "Validation Error",
        "Please describe the fix in Action Taken field.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSubmitting.value = true;
      final userId = await LocalPreference.getUserID();
      final userName = await LocalPreference.getUserName();
      final role = await LocalPreference.getRole();

      // Step 1: Upload attachments if files were selected
      if (actionFiles.isNotEmpty) {
        final uploadUrl =
            "${ApplicationUrl.baseUrlCheckList}observation-items/$targetItemObsId/upload_attachment/";

        debugPrint(
            "Uploading ${actionFiles.length} action attachment(s) to: $uploadUrl");

        for (final file in actionFiles) {
          final uploadResponse = await postHttpTokenAttchement(
            uploadUrl,
            {
              "type": "action",
              "uploaded_by_id": userId.toString(),
              "uploaded_by_name": userName.isNotEmpty
                  ? userName
                  : (isMaker.value ? "KTMaker" : "KTChecker"),
              "uploaded_by_role_name": role.isNotEmpty
                  ? role.toLowerCase()
                  : (isMaker.value ? "maker" : "checker"),
            },
            [file],
            ["file"],
          );
          debugPrint(
              "Upload status code for ${file.path}: ${uploadResponse.statusCode}");
        }
      }

      // Step 2: Call resolve endpoint
      final resolveUrl =
          "${ApplicationUrl.baseUrlCheckList}observation-items/$targetItemObsId/resolve/";

      final bodyData = jsonEncode({
        "action_taken": actionText,
        "performed_by_id": userId,
        "performed_by_name": userName.isNotEmpty
            ? userName
            : (isMaker.value ? "KTMaker" : "KTChecker"),
        "performed_by_role_name": role.isNotEmpty
            ? role.toLowerCase()
            : (isMaker.value ? "maker" : "checker"),
        "remark": "",
      });

      debugPrint("Resolve URL: $resolveUrl");
      debugPrint("Resolve Payload: $bodyData");

      final response = await postHttpToken(resolveUrl, bodyData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        actionTakenController.clear();
        actionFiles.clear();

        // Refresh list items controller if active
        if (Get.isRegistered<ObservationItemsController>()) {
          Get.find<ObservationItemsController>().fetchObservationItems();
        }

        showToastDialog(msg: "Observation item resolved successfully!");
        await fetchObservationDetail();
      } else {
        Get.snackbar(
          "Error",
          "Failed to resolve observation [${response.statusCode}]: ${response.body}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Exception while resolving observation: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Trigger Review Observation API call for Checker (Approve or Reject for specific item)
  Future<void> reviewObservation(
      {required bool isApproved, int? targetItemId}) async {
    final int targetItemObsId =
        targetItemId ?? (observationItem.value?.id ?? 0);
    if (targetItemObsId == 0) return;

    final String remarkText = reviewRemarkController.text.trim();

    try {
      if (isApproved) {
        isApproving.value = true;
      } else {
        isRejecting.value = true;
      }
      isSubmitting.value = true;
      final userId = await LocalPreference.getUserID();
      final userName = await LocalPreference.getUserName();
      final role = await LocalPreference.getRole();

      // Step 1: Upload compliance attachments if any files were selected
      if (complianceFiles.isNotEmpty) {
        final uploadUrl =
            "${ApplicationUrl.baseUrlCheckList}observation-items/$targetItemObsId/upload_attachment/";

        debugPrint(
            "Uploading ${complianceFiles.length} compliance attachment(s) to: $uploadUrl");

        for (final file in complianceFiles) {
          final uploadResponse = await postHttpTokenAttchement(
            uploadUrl,
            {
              "type": "compliance",
              "uploaded_by_id": userId.toString(),
              "uploaded_by_name": userName.isNotEmpty ? userName : "KTChecker",
              "uploaded_by_role_name":
                  role.isNotEmpty ? role.toLowerCase() : "checker",
            },
            [file],
            ["file"],
          );
          debugPrint(
              "Compliance upload status for ${file.path}: ${uploadResponse.statusCode}");
        }
      }

      // Step 2: Call review endpoint
      final reviewUrl =
          "${ApplicationUrl.baseUrlCheckList}observation-items/$targetItemObsId/review/";

      final bodyData = jsonEncode({
        "result": isApproved ? "approved" : "rejected",
        "performed_by_id": userId,
        "performed_by_name": userName.isNotEmpty ? userName : "KTChecker",
        "performed_by_role_name":
            role.isNotEmpty ? role.toLowerCase() : "checker",
        "remark": remarkText,
      });

      debugPrint("Review URL: $reviewUrl");
      debugPrint("Review Payload: $bodyData");

      final response = await postHttpToken(reviewUrl, bodyData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        reviewRemarkController.clear();
        complianceFiles.clear();

        // Refresh list items controller if active
        if (Get.isRegistered<ObservationItemsController>()) {
          Get.find<ObservationItemsController>().fetchObservationItems();
        }

        showToastDialog(
          msg: isApproved
              ? "Observation item approved and closed successfully!"
              : "Observation item rejected (rework requested).",
        );

        await fetchObservationDetail();
      } else {
        Get.snackbar(
          "Error",
          "Failed to review observation [${response.statusCode}]: ${response.body}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Exception while reviewing observation: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApproving.value = false;
      isRejecting.value = false;
      isSubmitting.value = false;
    }
  }

  String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return "${months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}";
    } catch (_) {
      return dateStr;
    }
  }

  String formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';
      final minute = dt.minute.toString().padLeft(2, '0');
      return "${months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year} $hour:$minute $amPm";
    } catch (_) {
      return dateStr;
    }
  }

  String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
      case 'pending':
        return '0xFFFF9800'; // Orange
      case 'in_progress':
      case 'in progress':
      case 'inprogress':
        return '0xFF2196F3'; // Blue
      case 'resolved':
        return '0xFF4CAF50'; // Green
      case 'closed':
      case 'approved':
        return '0xFF2E7D4E'; // Dark Green
      case 'rejected':
      case 'rework':
        return '0xFFF44336'; // Red
      default:
        return '0xFF2196F3';
    }
  }
}
