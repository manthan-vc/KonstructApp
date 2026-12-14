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
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/Ncr/ncr.dart';
import 'package:konstruct/src/explore/screen/Ncr/ncrController.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/src/project/model/tower_model.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';

class NewNcrController extends GetxController {
  final formKey = GlobalKey<FormState>();

  var isLoadingProjects = false.obs;
  var isLoadingTowers = false.obs;
  var isLoadingUsers = false.obs;
  var isSubmitting = false.obs;

  var projects = <ProjectByUserModel>[].obs;
  var towers = <TowerModel>[].obs;

  var selectedProject = Rxn<ProjectByUserModel>();
  var selectedTower = Rxn<TowerModel>();
  var selectedUsers = <Map<String, dynamic>>[].obs;

  var ncrType = "Major".obs;
  var photoAttachments = <File>[].obs;
  File? get photoAttachment =>
      photoAttachments.isNotEmpty ? photoAttachments.first : null;

  bool isUserSelected(Map<String, dynamic> user) {
    final id = user["id"]?.toString();
    return selectedUsers.any((u) => u["id"]?.toString() == id);
  }

  void toggleUserSelection(Map<String, dynamic> user) {
    final id = user["id"]?.toString();
    final index = selectedUsers.indexWhere((u) => u["id"]?.toString() == id);
    if (index >= 0) {
      selectedUsers.removeAt(index);
    } else {
      selectedUsers.add(user);
    }
  }

  void removeSelectedUser(Map<String, dynamic> user) {
    final id = user["id"]?.toString();
    selectedUsers.removeWhere((u) => u["id"]?.toString() == id);
  }

  void selectAllUsers() {
    selectedUsers.assignAll(usersList);
  }

  void clearSelectedUsers() {
    selectedUsers.clear();
  }

  final TextEditingController dateControllerA = TextEditingController(
      text:
          "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}");
  final TextEditingController targetDateController = TextEditingController(
    text: () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      return "${tomorrow.day.toString().padLeft(2, '0')}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.year}";
    }(),
  );
  final TextEditingController nonConformityRelatedToCtrl =
      TextEditingController();
  final TextEditingController identificationCtrl = TextEditingController();
  final TextEditingController locationCtrl = TextEditingController();
  final TextEditingController ncrNoCtrl = TextEditingController();
  final TextEditingController rootCauseCtrl = TextEditingController();
  final TextEditingController correctionCtrl = TextEditingController();
  final TextEditingController correctiveActionCtrl = TextEditingController();
  final TextEditingController preventiveActionCtrl = TextEditingController();
  final TextEditingController followUpCtrl = TextEditingController();
  final TextEditingController verificationCtrl = TextEditingController();

  final SignatureController signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  var usersList = <Map<String, dynamic>>[].obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    fetchProjects();
  }

  @override
  void onClose() {
    dateControllerA.dispose();
    targetDateController.dispose();
    nonConformityRelatedToCtrl.dispose();
    identificationCtrl.dispose();
    locationCtrl.dispose();
    ncrNoCtrl.dispose();
    rootCauseCtrl.dispose();
    correctionCtrl.dispose();
    correctiveActionCtrl.dispose();
    preventiveActionCtrl.dispose();
    followUpCtrl.dispose();
    verificationCtrl.dispose();
    signatureController.dispose();
    super.onClose();
  }

  Future<File> _compressImageIfNeeded(File file,
      {int maxBytes = 400 * 1024}) async {
    try {
      final originalSize = await file.length();
      if (originalSize <= maxBytes) return file;

      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/ncr_compressed_${DateTime.now().microsecondsSinceEpoch}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70,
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

  Future<void> pickImage(ImageSource source) async {
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      if (source == ImageSource.camera) {
        final pickedFile = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 75,
        );
        if (pickedFile != null) {
          final markedFile = await Get.to<File?>(
            () => MarkImageScreen(imageFile: File(pickedFile.path)),
          );
          if (markedFile != null) {
            final compressed = await _compressImageIfNeeded(markedFile);
            photoAttachments.add(compressed);
          }
        }
      } else {
        final List<XFile> pickedFiles = await _picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 75,
        );
        if (pickedFiles.isNotEmpty) {
          for (final xFile in pickedFiles) {
            final markedFile = await Get.to<File?>(
              () => MarkImageScreen(imageFile: File(xFile.path)),
            );
            if (markedFile != null) {
              final compressed = await _compressImageIfNeeded(markedFile);
              photoAttachments.add(compressed);
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> editAttachment(int index) async {
    if (index < 0 || index >= photoAttachments.length) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final File currentFile = photoAttachments[index];
    final File? markedFile = await Get.to<File?>(
      () => MarkImageScreen(imageFile: currentFile),
    );
    if (markedFile != null) {
      final compressed = await _compressImageIfNeeded(markedFile);
      photoAttachments[index] = compressed;
    }
  }

  void removeAttachment(int index) {
    if (index >= 0 && index < photoAttachments.length) {
      photoAttachments.removeAt(index);
    }
  }

  Future<void> fetchProjects() async {
    isLoadingProjects.value = true;
    final userId = await LocalPreference.getUserID();
    final url =
        "https://konstruct.world/users/accesses/assigned-projects/?user_id=$userId";
    final response = await getHttp(url);
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      List dynamicList = [];
      if (parsed is List) {
        dynamicList = parsed;
      } else if (parsed is Map) {
        if (parsed.containsKey('projects')) {
          dynamicList = parsed['projects'];
        } else if (parsed.containsKey('results')) {
          dynamicList = parsed['results'];
        } else if (parsed.containsKey('data')) {
          dynamicList = parsed['data'];
        } else {
          dynamicList = [parsed];
        }
      }
      projects.value = dynamicList
          .map((e) => ProjectByUserModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      showToastDialog(msg: "Failed to load projects: ${response.statusCode}");
    }
    isLoadingProjects.value = false;
  }

  Future<void> fetchTowers(String projectId) async {
    isLoadingTowers.value = true;
    towers.clear();
    selectedTower.value = null;

    String url =
        "https://konstruct.world/projects/buildings/by_project/$projectId/";
    final response = await getHttp(url);
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      List dynamicList = [];
      if (parsed is List) {
        dynamicList = parsed;
      } else if (parsed is Map) {
        if (parsed.containsKey('results')) {
          dynamicList = parsed['results'];
        } else if (parsed.containsKey('data')) {
          dynamicList = parsed['data'];
        } else {
          dynamicList = [parsed];
        }
      }
      towers.value = dynamicList
          .map((v) => TowerModel.fromJson(v as Map<String, dynamic>))
          .toList();
    } else {
      showToastDialog(msg: "Failed to load towers: ${response.statusCode}");
    }
    isLoadingTowers.value = false;
  }

  Future<void> fetchUsers(String projectId) async {
    isLoadingUsers.value = true;
    usersList.clear();
    selectedUsers.clear();

    final currentUserId = await LocalPreference.getUserID();
    final url =
        "https://konstruct.world/users/by-project/?project_id=$projectId";
    final response = await getHttp(url);

    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      if (parsed is List) {
        final allUsers = parsed.map((e) => e as Map<String, dynamic>).toList();
        usersList.value = allUsers.where((user) {
          final userId = user["id"] ?? user["user_id"] ?? user["userId"];
          if (userId != null && userId.toString() == currentUserId.toString()) {
            return false;
          }
          final role = user["role"]?.toString().toLowerCase() ?? "";
          final roles = user["roles"];
          if (role.contains("maker") || role.contains("checker")) {
            return true;
          }
          if (roles is List) {
            for (final r in roles) {
              final rLower = r.toString().toLowerCase();
              if (rLower.contains("maker") || rLower.contains("checker")) {
                return true;
              }
            }
          }
          return false;
        }).toList();
      }
    } else {
      showToastDialog(msg: "Failed to load users: ${response.statusCode}");
    }
    isLoadingUsers.value = false;
  }

  Future<void> submitNcr() async {
    if (!formKey.currentState!.validate()) {
      showToastDialog(msg: "Please fill all required fields");
      return;
    }

    if (selectedProject.value == null) {
      showToastDialog(msg: "Please select a project");
      return;
    }

    if (selectedTower.value == null) {
      showToastDialog(msg: "Please select a tower");
      return;
    }

    if (selectedUsers.isEmpty) {
      showToastDialog(msg: "Please assign at least one user");
      return;
    }

    if (signatureController.isEmpty) {
      showToastDialog(msg: "Please provide a digital signature");
      return;
    }

    isSubmitting.value = true;

    final signatureBytes = await signatureController.toPngBytes();
    File? signatureFile;
    if (signatureBytes != null) {
      final tempDir = await getTemporaryDirectory();
      signatureFile = await File('${tempDir.path}/signature.png').create();
      await signatureFile.writeAsBytes(signatureBytes);
    }

    var request = http.MultipartRequest(
        'POST', Uri.parse('https://konstruct.world/checklists/ncr/'));

    final token = await LocalPreference.getAccessToken();
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    final orgId = await LocalPreference.getOrg();
    if (orgId.toString().isNotEmpty) {
      request.fields['organization_id'] = orgId.toString();
    }

    request.fields['date'] = dateControllerA.text;
    request.fields['project_id'] = selectedProject.value!.id.toString();
    request.fields['project_name'] = selectedProject.value!.name ?? '';
    request.fields['tower_id'] = selectedTower.value!.id.toString();
    request.fields['tower_name'] = selectedTower.value!.name ?? '';
    request.fields['location_text'] = locationCtrl.text;
    request.fields['ncr_no'] = ncrNoCtrl.text;
    request.fields['non_conformity_related_to'] =
        nonConformityRelatedToCtrl.text;
    request.fields['identification_of_non_conformance'] =
        identificationCtrl.text;
    request.fields['classification'] = ncrType.value.toLowerCase();
    request.fields['root_cause_analysis'] = rootCauseCtrl.text;
    request.fields['correction'] = correctionCtrl.text;
    request.fields['corrective_action'] = correctiveActionCtrl.text;
    request.fields['preventive_action'] = preventiveActionCtrl.text;
    request.fields['follow_up_responsibility'] = followUpCtrl.text;
    request.fields['verification_responsibility'] = verificationCtrl.text;
    request.fields['target_date_of_compliance'] = targetDateController.text;

    List<Map<String, dynamic>> assignedMakers = selectedUsers.map((user) {
      return {
        "maker_id": user["id"]?.toString() ?? "",
        "maker_name": user["username"] ?? user["name"] ?? "",
        "maker_role": user["role"] ?? "MAKER",
      };
    }).toList();
    request.fields['assigned_makers'] = jsonEncode(assignedMakers);

    if (signatureFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'checker_signature', signatureFile.path,
          filename: 'signature.png', contentType: MediaType('image', 'png')));
    }

    if (photoAttachments.isNotEmpty) {
      // Compress all attachments in parallel to keep payload tiny (< 300KB each) and avoid 413
      final compressedFiles = await Future.wait(
        photoAttachments
            .map((f) => _compressImageIfNeeded(f, maxBytes: 350 * 1024)),
      );

      for (int i = 0; i < compressedFiles.length; i++) {
        var file = compressedFiles[i];
        String path = file.path;
        String extension = path.split('.').last.toLowerCase();
        if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
          extension = 'jpg'; // fallback extension
        }
        String mimeSubtype = extension == 'jpg' ? 'jpeg' : extension;
        request.files.add(await http.MultipartFile.fromPath(
            'identification_images', path,
            filename:
                'photo_${i}_${DateTime.now().millisecondsSinceEpoch}.$extension',
            contentType: MediaType('image', mimeSubtype)));
      }
    }

    var response = await request.send();
    var responseData = await response.stream.bytesToString();

    if (response.statusCode == 200 || response.statusCode == 201) {
      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green.shade600,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "NCR Created Successfully",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Your Non-Conformance Report has been recorded and submitted.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      Get.back(); // close dialog
                      if (Get.isRegistered<NcrController>()) {
                        await Get.find<NcrController>().fetchNcrList();
                        Get.back(result: true);
                      } else {
                        Get.off(() => const Ncr());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "OK",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: false,
      );
    } else if (response.statusCode == 413) {
      showToastDialog(
        msg: "Payload too large. Please reduce number of images.",
      );
    } else {
      try {
        final parsed = jsonDecode(responseData);
        final msg = parsed['message'] ??
            parsed['detail'] ??
            parsed['error'] ??
            "Failed to submit NCR: ${response.statusCode}";
        showToastDialog(msg: "$msg");
      } catch (_) {
        showToastDialog(msg: "Failed to submit NCR: ${response.statusCode}");
      }
    }
    isSubmitting.value = false;
  }
}
