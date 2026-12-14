// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/sessions/local_preference.dart';

class MakerViewObservationController extends GetxController {
  var observationData = {}.obs;
  var userRole = "".obs;

  // Rectification Form State
  var closerPhotograph = Rx<File?>(null);
  final closerCommentsCtrl = TextEditingController();
  final signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );
  var isSubmitting = false.obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments['observation'] != null) {
      observationData.value = Get.arguments['observation'];
    }
    _initRole();
  }

  @override
  void onClose() {
    closerCommentsCtrl.dispose();
    signatureController.dispose();
    super.onClose();
  }

  Future<void> _initRole() async {
    final role = await LocalPreference.getRole();
    userRole.value = role ?? "";
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        closerPhotograph.value = File(pickedFile.path);
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> submitRectification() async {
    if (closerPhotograph.value == null) {
      Get.snackbar("Error", "Please provide a closure photograph.",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }
    if (signatureController.isEmpty) {
      Get.snackbar("Error", "Please provide your signature.",
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      isSubmitting.value = true;
      final obsId = observationData['id'];
      final checkerId = observationData['checker_id'];
      final url =
          "https://konstruct.world/checklists/safety/observations/$obsId/";

      final fields = <String, String>{
        'status': 'PENDING_CHECKER',
        'closer_photographs_comments': closerCommentsCtrl.text.trim(),
        'checker_remarks': '',
      };

      if (checkerId != null) {
        fields['checker_id'] = checkerId.toString();
      }

      final files = <File>[];
      final fileFieldNames = <String>[];

      // Attach Closer Photograph
      if (closerPhotograph.value != null) {
        files.add(closerPhotograph.value!);
        fileFieldNames.add('closer_photographs');
      }

      // Attach Signature
      if (signatureController.isNotEmpty) {
        final signatureImage = await signatureController.toPngBytes();
        if (signatureImage != null) {
          final tempDir = await getTemporaryDirectory();
          final signatureFile =
              File('${tempDir.path}/maker_rectify_signature.png');
          await signatureFile.writeAsBytes(signatureImage);
          files.add(signatureFile);
          fileFieldNames.add('maker_rectify_signature');
        }
      }

      final response = await patchHttpTokenAttachments(
        url,
        fields,
        files,
        fileFieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "Observation rectified successfully!",
            backgroundColor: Colors.green, colorText: Colors.white);
        Get.back(result: true); // Return true so previous page can refresh
      } else {
        Get.snackbar(
            "Error (${response.statusCode})",
            response.body.length > 100
                ? response.body.substring(0, 100)
                : response.body,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 10));
        debugPrint("Error payload: ${response.body}");
      }
    } catch (e) {
      Get.snackbar("Exception", e.toString(),
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 10));
      debugPrint("Submit Exception: $e");
    } finally {
      isSubmitting.value = false;
    }
  }
}
