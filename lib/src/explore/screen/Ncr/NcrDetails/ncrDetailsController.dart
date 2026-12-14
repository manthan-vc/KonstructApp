// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/widget/pdfView/pdf_viewer_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../ncrController.dart';

class NcrDetailsController extends GetxController {
  var userRole = ''.obs;
  var isLoading = false.obs;
  var isSubmitting = false.obs;
  var isCheckVerifying = false.obs;
  var isDownloadingReport = false.obs;
  var isPreviewingReport = false.obs;
  var ncrData = Rxn<Map<String, dynamic>>();

  // Maker response form state
  final correctiveActionController = TextEditingController();
  final preventiveActionController = TextEditingController();
  final correctiveImages = <File>[].obs;
  Rxn<File> get correctiveImage =>
      Rxn<File>(correctiveImages.isNotEmpty ? correctiveImages.first : null);

  // Checker verification form state
  final verificationStatusController = TextEditingController();
  final verificationImages = <File>[].obs;
  Rxn<File> get verificationImage => Rxn<File>(
      verificationImages.isNotEmpty ? verificationImages.first : null);

  Future<File> compressImageIfNeeded(File file,
      {int maxBytes = 400 * 1024}) async {
    try {
      if (!await file.exists()) return file;
      final originalSize = await file.length();
      if (originalSize <= maxBytes) return file;

      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/ncr_comp_${DateTime.now().microsecondsSinceEpoch}_${file.path.hashCode.abs()}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 65,
        minWidth: 1280,
        minHeight: 1280,
        format: CompressFormat.jpeg,
        keepExif: false,
        autoCorrectionAngle: true,
      );

      if (compressedFile != null) {
        return File(compressedFile.path);
      }
      return file;
    } catch (e) {
      debugPrint("Error compressing image: $e");
      return file;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchUserRole();
  }

  Future<void> fetchUserRole() async {
    final role = await LocalPreference.getRole();
    userRole.value = role;
  }

  void resetMakerForm() {
    correctiveActionController.clear();
    preventiveActionController.clear();
    correctiveImages.clear();
  }

  void resetCheckerForm() {
    verificationStatusController.clear();
    verificationImages.clear();
  }

  Future<void> fetchNcrDetails(int id) async {
    if (id <= 0) return;
    isLoading.value = true;
    try {
      await fetchUserRole();
      final url = "https://konstruct.world/checklists/ncr/$id/";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic>) {
          ncrData.value = parsed;
        }
      } else {
        debugPrint("Error fetching NCR details: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error in fetchNcrDetails: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> previewPdf(int ncrId) async {
    if (ncrId <= 0) return;
    try {
      isPreviewingReport.value = true;
      final url =
          "https://konstruct.world/checklists/ncr/$ncrId/download-report/";
      debugPrint("Previewing NCR Report from: $url");

      final response = await getHttp(url);
      debugPrint("Preview NCR Report Status: ${response.statusCode}");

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
                    '${tempDir.path}/NCR_Report_${ncrId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
                final file = File(filePath);
                await file.writeAsBytes(pdfResponse.bodyBytes);

                Get.to(() => PdfViewerScreen(
                      filePath: filePath,
                      fileName: 'NCR_Report_$ncrId.pdf',
                      isPreviewFile: true,
                      onDownload: () => downloadReport(ncrId),
                    ));
                return;
              } else {
                await launchUrl(Uri.parse(fileUrl.toString()),
                    mode: LaunchMode.externalApplication);
                return;
              }
            }
          } catch (e) {
            debugPrint("JSON parse error for NCR report preview: $e");
          }
        }

        // Response is raw PDF bytes
        final tempDir = await getTemporaryDirectory();
        final filePath =
            '${tempDir.path}/NCR_Report_${ncrId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        Get.to(() => PdfViewerScreen(
              filePath: filePath,
              fileName: 'NCR_Report_$ncrId.pdf',
              isPreviewFile: true,
              onDownload: () => downloadReport(ncrId),
            ));
      } else {
        Get.snackbar(
          "Preview Failed",
          "Failed to preview NCR report [Status ${response.statusCode}]",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Error previewing NCR report: $e");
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

  Future<void> downloadReport(int ncrId) async {
    if (ncrId <= 0) return;
    try {
      isDownloadingReport.value = true;
      final url =
          "https://konstruct.world/checklists/ncr/$ncrId/download-report/";
      debugPrint("Downloading NCR Report from: $url");

      final response = await getHttp(url);
      debugPrint("Download NCR Report Status: ${response.statusCode}");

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
                    '${tempDir.path}/NCR_Report_${ncrId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
                final file = File(filePath);
                await file.writeAsBytes(pdfResponse.bodyBytes);

                Get.to(() => PdfViewerScreen(
                      filePath: filePath,
                      fileName: 'NCR_Report_$ncrId.pdf',
                    ));
                return;
              } else {
                await launchUrl(Uri.parse(fileUrl.toString()),
                    mode: LaunchMode.externalApplication);
                return;
              }
            }
          } catch (e) {
            debugPrint("JSON parse error for NCR report download: $e");
          }
        }

        // Response is raw PDF bytes
        final tempDir = await getTemporaryDirectory();
        final filePath =
            '${tempDir.path}/NCR_Report_${ncrId}_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        Get.to(() => PdfViewerScreen(
              filePath: filePath,
              fileName: 'NCR_Report_$ncrId.pdf',
            ));
      } else {
        Get.snackbar(
          "Download Failed",
          "Failed to download NCR report [Status ${response.statusCode}]",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("Error downloading NCR report: $e");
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

  /// Submit the maker response for an NCR.
  /// [id]                   — NCR id
  /// [correctiveAction]     — corrective_action_taken (text, required)
  /// [preventiveAction]     — preventive_action_taken (text, required)
  /// [signatureFile]        — maker_signature (PNG file, required)
  /// [correctiveImages]     — list of corrective image files (optional)
  /// [correctiveImage]      — single corrective image file (optional, backward compatibility)
  ///
  /// Returns true on success, false on failure.
  Future<bool> submitMakerResponse({
    required int id,
    required String correctiveAction,
    required String preventiveAction,
    required File signatureFile,
    List<File>? correctiveImages,
    File? correctiveImage,
  }) async {
    isSubmitting.value = true;
    try {
      final token = await LocalPreference.getAccessToken();
      final uri =
          Uri.parse("https://konstruct.world/checklists/ncr/$id/maker-submit/");

      final request = http.MultipartRequest("POST", uri)
        ..headers["Authorization"] = "Bearer $token"
        ..headers["Accept"] = "application/json"
        ..fields["corrective_action_taken"] = correctiveAction
        ..fields["preventive_action_taken"] = preventiveAction
        ..files.add(await http.MultipartFile.fromPath(
          "maker_signature",
          signatureFile.path,
          filename: "maker_signature.png",
          contentType: MediaType('image', 'png'),
        ));

      final List<File> filesToSend = correctiveImages ??
          (correctiveImage != null ? [correctiveImage] : []);

      // Compress all attachments in parallel to ensure tiny payload (<400KB) and fast upload
      final compressedFiles = await Future.wait(
        filesToSend.map((f) => compressImageIfNeeded(f)),
      );

      for (int i = 0; i < compressedFiles.length; i++) {
        final file = compressedFiles[i];
        final path = file.path;
        String extension = path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
          extension = 'jpg';
        }
        final subtype = extension == 'jpg' ? 'jpeg' : extension;
        request.files.add(await http.MultipartFile.fromPath(
          "corrective_images",
          path,
          filename:
              'corrective_${i}_${DateTime.now().millisecondsSinceEpoch}.$extension',
          contentType: MediaType('image', subtype),
        ));
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      debugPrint("maker-submit status: ${streamedResponse.statusCode}");
      debugPrint("maker-submit body: $responseBody");

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        // Refresh the NCR data so the page reflects the updated state
        await fetchNcrDetails(id);
        if (Get.isRegistered<NcrController>()) {
          Get.find<NcrController>().fetchNcrList();
        }
        return true;
      } else {
        debugPrint(
            "maker-submit failed [${streamedResponse.statusCode}]: $responseBody");
        final errorMsg = _extractErrorMessage(responseBody);
        showToastDialog(msg: errorMsg);
        return false;
      }
    } catch (e) {
      debugPrint("Error in submitMakerResponse: $e");
      showToastDialog(msg: "Error submitting response: $e");
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Submit the checker verification for a maker-submitted NCR.
  /// [id]                       — NCR id
  /// [result]                   — 'closed' (Accept) or 'rejected' (Reject)
  /// [verificationStatus]       — verification_status_of_remedial (text, required)
  /// [signatureFile]            — checker_signature (PNG file, required)
  /// [verificationImages]       — list of verification image files (optional)
  /// [verificationImage]        — single verification image file (optional, backward compatibility)
  ///
  /// Returns true on success, false on failure.
  Future<bool> submitCheckerVerification({
    required int id,
    required String result,
    required String verificationStatus,
    required File signatureFile,
    List<File>? verificationImages,
    File? verificationImage,
  }) async {
    isCheckVerifying.value = true;
    try {
      final token = await LocalPreference.getAccessToken();
      final uri = Uri.parse(
          "https://konstruct.world/checklists/ncr/$id/checker-verify/");

      final request = http.MultipartRequest("POST", uri)
        ..headers["Authorization"] = "Bearer $token"
        ..headers["Accept"] = "application/json"
        ..fields["result"] = result
        ..fields["verification_status_of_remedial"] = verificationStatus
        ..files.add(await http.MultipartFile.fromPath(
          "checker_signature",
          signatureFile.path,
          filename: "checker_signature.png",
          contentType: MediaType('image', 'png'),
        ));

      final List<File> filesToSend = verificationImages ??
          (verificationImage != null ? [verificationImage] : []);

      // Compress all verification images in parallel to ensure tiny payload (<400KB) and fast upload
      final compressedFiles = await Future.wait(
        filesToSend.map((f) => compressImageIfNeeded(f)),
      );

      for (int i = 0; i < compressedFiles.length; i++) {
        final file = compressedFiles[i];
        final path = file.path;
        String extension = path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
          extension = 'jpg';
        }
        final subtype = extension == 'jpg' ? 'jpeg' : extension;
        request.files.add(await http.MultipartFile.fromPath(
          "verification_images",
          path,
          filename:
              'verification_${i}_${DateTime.now().millisecondsSinceEpoch}.$extension',
          contentType: MediaType('image', subtype),
        ));
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      debugPrint("checker-verify status: ${streamedResponse.statusCode}");
      debugPrint("checker-verify body: $responseBody");

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        await fetchNcrDetails(id);
        if (Get.isRegistered<NcrController>()) {
          Get.find<NcrController>().fetchNcrList();
        }
        return true;
      } else {
        debugPrint(
            "checker-verify failed [${streamedResponse.statusCode}]: $responseBody");
        final errorMsg = _extractErrorMessage(responseBody);
        showToastDialog(msg: errorMsg);
        return false;
      }
    } catch (e) {
      debugPrint("Error in submitCheckerVerification: $e");
      showToastDialog(msg: "Error verifying NCR: $e");
      return false;
    } finally {
      isCheckVerifying.value = false;
    }
  }

  String _extractErrorMessage(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('non_field_errors') &&
            decoded['non_field_errors'] is List &&
            (decoded['non_field_errors'] as List).isNotEmpty) {
          return decoded['non_field_errors'].first.toString();
        }
        if (decoded.containsKey('detail')) {
          return decoded['detail'].toString();
        }
        if (decoded.containsKey('message')) {
          return decoded['message'].toString();
        }
        if (decoded.containsKey('error')) {
          return decoded['error'].toString();
        }
        for (final entry in decoded.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            return "${entry.key}: ${(entry.value as List).first}";
          }
          if (entry.value is String) {
            return "${entry.key}: ${entry.value}";
          }
        }
      } else if (decoded is List && decoded.isNotEmpty) {
        return decoded.first.toString();
      }
    } catch (_) {}
    return "Action failed. Please check your permissions and try again.";
  }
}
