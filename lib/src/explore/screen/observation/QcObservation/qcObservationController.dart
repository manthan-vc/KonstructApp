// Dart imports:
import 'dart:async';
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

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../checklist/model/add/checklist_category_model.dart';
import '../../new_forms/model/assign_user_model.dart';
import '../../new_forms/model/assign_user_role_model.dart';
import '../../new_forms/model/manual_floor_model.dart';
import '../../new_forms/model/manual_phase_model.dart';
import '../../new_forms/model/manual_stage_model.dart';
import '../../new_forms/model/manual_tower_model.dart';
import '../observation_items_controller.dart';
import '../observation_list_items_screen.dart';

class ObservationItemDraft {
  final TextEditingController gapTypeController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();
  final TextEditingController repetitionController = TextEditingController();
  final TextEditingController resolutionController = TextEditingController();
  var selectedAssignees = <AssignUserRoleModel>[].obs;
  var attachments = <File>[].obs;

  void dispose() {
    gapTypeController.dispose();
    remarkController.dispose();
    repetitionController.dispose();
    resolutionController.dispose();
  }
}

class QcObservationController extends GetxController {
  var isLoading = false.obs;
  var isSubmitting = false.obs;
  RxString submitStatus = "".obs;
  var isLoadingProjects = false.obs;
  var isLoadingCategories = false.obs;
  var isLoadingTowers = false.obs;
  var isLoadingFloors = false.obs;

  var checklistName = "".obs;

  // Project list fetched from by_ownership API
  var projects = <ProjectByUserModel>[].obs;
  var selectedProject = Rxn<ProjectByUserModel>();

  var phaseList = <ManualPhaseModel>[].obs;
  var selectedPhase = Rxn<ManualPhaseModel>();

  var stageList = <ManualStageModel>[].obs;
  var selectedStage = Rxn<ManualStageModel>();

  var categoryList = <ChecklistCategoryModel>[].obs;
  var selectedCategory = Rxn<ChecklistCategoryModel>();

  var towerList = <ManualTowerModel>[].obs;
  var selectedTower = Rxn<ManualTowerModel>();

  var floorList = <ManualFloorModel>[].obs;
  var selectedFloor = Rxn<ManualFloorModel>();

  var isChecker = false.obs;
  var userList = <AssignUserRoleModel>[].obs;
  var userSearchQuery = "".obs;
  final TextEditingController userSearchController = TextEditingController();

  final TextEditingController customLocationController =
      TextEditingController();
  final TextEditingController observationNameController =
      TextEditingController();

  // Dynamic list of observation items
  var items = <ObservationItemDraft>[].obs;

  @override
  void onInit() {
    super.onInit();
    checkUserRole();
    // Default the checklist name with date
    final dateStr = DateTime.now().toString().split(' ')[0];
    checklistName.value = "QC Observation on $dateStr";

    // Add at least one default item
    addItem();

    // Load project context and drop downs
    loadInitialData();
  }

  Future<void> checkUserRole() async {
    final String role = (await LocalPreference.getRole()).trim().toUpperCase();
    if (role.contains("CHECKER")) {
      isChecker.value = true;
    } else {
      isChecker.value = false;
    }
  }

  void addItem() {
    items.add(ObservationItemDraft());
  }

  void removeItem(int index) {
    if (items.length > 1) {
      items[index].dispose();
      items.removeAt(index);
    } else {
      showToastDialog(msg: "At least one observation item is required");
    }
  }

  Future<void> loadInitialData() async {
    isLoading.value = true;
    // fetchProjects() auto-selects the first project and loads
    // categories, towers, and users on success.
    await fetchProjects();
    isLoading.value = false;
  }

  /// Fetch assigned projects for the current user.
  /// On success, auto-selects the first project and immediately
  /// fetches categories, towers, and users for that project.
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

      // ── On success: auto-select first project and load categories, towers, and users ──
      if (projects.isNotEmpty) {
        final first = projects.first;
        selectedProject.value = first;
        final projectIdStr = first.id.toString();
        await Future.wait([
          fetchCategories(projectIdStr),
          fetchTowers(projectIdStr),
          fetchUsers(projectIdStr),
        ]);
      }
    } else {
      showToastDialog(msg: "Failed to load projects: ${response.statusCode}");
    }
    isLoadingProjects.value = false;
  }

  /// Called when the user selects a project from the dropdown.
  /// Reloads categories, towers, and users for the new project.
  Future<void> onProjectSelected(ProjectByUserModel project) async {
    selectedProject.value = project;
    // Clear dependents
    selectedCategory.value = null;
    selectedTower.value = null;
    selectedFloor.value = null;
    categoryList.clear();
    towerList.clear();
    floorList.clear();
    userList.clear();

    final projectIdStr = project.id.toString();
    await Future.wait([
      fetchCategories(projectIdStr),
      fetchTowers(projectIdStr),
      fetchUsers(projectIdStr),
    ]);
  }

  Future<void> fetchPhases(String projectId) async {
    final token = await LocalPreference.getAccessToken();
    String url = "${ApplicationUrl.baseUrlProject}phases/list/$projectId/";
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      phaseList.value =
          (parsed as List).map((v) => ManualPhaseModel.fromJson(v)).toList();
    }
  }

  Future<void> fetchStages(String phaseId) async {
    stageList.clear();
    selectedStage.value = null;
    final token = await LocalPreference.getAccessToken();
    String url =
        "${ApplicationUrl.baseUrlProject}stages/list/by_phase/$phaseId/";
    final response = await http.get(
      Uri.parse(url),
      headers: <String, String>{
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    );
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      stageList.value =
          (parsed as List).map((v) => ManualStageModel.fromJson(v)).toList();
    }
  }

  Future<void> fetchCategories(String projectId) async {
    isLoadingCategories.value = true;
    categoryList.clear();
    selectedCategory.value = null;
    // URL: .../projects/category-tree-by-project/?project={projectId}
    final url = "${ApplicationUrl.checkListCategory}$projectId";
    final response = await getHttp(url);
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      categoryList.value = (parsed as List)
          .map((v) => ChecklistCategoryModel.fromJson(v))
          .toList();
    } else {
      debugPrint("Error fetching categories [${response.statusCode}]");
    }
    isLoadingCategories.value = false;
  }

  /// Called when the user selects a category from the dropdown.
  void onCategorySelected(ChecklistCategoryModel category) {
    selectedCategory.value = category;
  }

  /// Fetch towers passing projectId in request.
  Future<void> fetchTowers(String projectId) async {
    isLoadingTowers.value = true;
    towerList.clear();
    selectedTower.value = null;
    selectedFloor.value = null;
    floorList.clear();
    String url =
        "${ApplicationUrl.baseUrlProject}buildings/list/by_project/$projectId/";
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
        } else if (parsed.containsKey('buildings')) {
          dynamicList = parsed['buildings'];
        } else {
          dynamicList = [parsed];
        }
      }
      towerList.value = dynamicList
          .map((v) => ManualTowerModel.fromJson(v as Map<String, dynamic>))
          .toList();
    } else {
      debugPrint("Error fetching buildings [${response.statusCode}]");
    }
    isLoadingTowers.value = false;
  }

  /// Called when the user selects a tower from the dropdown.
  /// Triggers fetching of floors passing the selected towerId.
  Future<void> onTowerSelected(ManualTowerModel tower) async {
    selectedTower.value = tower;
    selectedFloor.value = null;
    floorList.clear();

    final towerIdStr = tower.buildingId?.toString() ?? '';
    if (towerIdStr.isNotEmpty) {
      await fetchFloors(towerIdStr);
    }
  }

  /// Fetch floors passing towerId in request.
  Future<void> fetchFloors(String towerId) async {
    isLoadingFloors.value = true;
    floorList.clear();
    selectedFloor.value = null;
    String url = "${ApplicationUrl.baseUrlProject}levels/by_building/$towerId/";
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
        } else if (parsed.containsKey('levels')) {
          dynamicList = parsed['levels'];
        } else if (parsed.containsKey('floors')) {
          dynamicList = parsed['floors'];
        } else {
          dynamicList = [parsed];
        }
      }
      floorList.value = dynamicList
          .map((v) => ManualFloorModel.fromJson(v as Map<String, dynamic>))
          .toList();
    } else {
      debugPrint("Error fetching levels [${response.statusCode}]");
    }
    isLoadingFloors.value = false;
  }

  Future<void> fetchUsers(String projectId) async {
    await checkUserRole();
    final currentUserId = await LocalPreference.getUserID();
    String url =
        "${ApplicationUrl.baseUrlUser}user-list/list/?project_id=$projectId";
    final response = await getHttp(url);
    if (response.statusCode == 200) {
      final parsed = jsonDecode(response.body);
      List dynamicList = [];
      if (parsed is List) {
        dynamicList = parsed;
      } else if (parsed is Map &&
          parsed.containsKey('results') &&
          parsed['results'] is List) {
        dynamicList = parsed['results'];
      } else if (parsed is Map &&
          parsed.containsKey('data') &&
          parsed['data'] is List) {
        dynamicList = parsed['data'];
      }

      final users =
          dynamicList.map((v) => AssignUserModel.fromJson(v)).toList();

      List<AssignUserRoleModel> flattenedUsers = [];
      for (final user in users) {
        if (user.userId != null &&
            user.userId.toString() == currentUserId.toString()) {
          continue;
        }
        final roles = user.roles ?? [];
        for (final role in roles) {
          final roleLower = role.toLowerCase();
          if (roleLower.contains('checker') || roleLower.contains('maker')) {
            flattenedUsers.add(
              AssignUserRoleModel(
                userId: user.userId,
                firstName: user.firstName,
                lastName: user.lastName,
                role: role,
              ),
            );
          }
        }
      }
      userList.value = flattenedUsers;
    }
  }

  Future<File> compressImageIfNeeded(File file,
      {int maxBytes = 150 * 1024}) async {
    try {
      if (!await file.exists()) return file;
      final originalSize = await file.length();
      if (originalSize <= maxBytes) return file;

      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/qc_obs_${DateTime.now().microsecondsSinceEpoch}_${file.path.hashCode.abs()}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 60,
        minWidth: 1024,
        minHeight: 1024,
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

  Future<void> pickImage(ObservationItemDraft item,
      {required bool fromCamera}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final picker = ImagePicker();
      if (fromCamera) {
        final XFile? image = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 70,
          maxWidth: 1280,
          maxHeight: 1280,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        if (image != null) {
          final markedFile = await Get.to<File?>(
            () => MarkImageScreen(imageFile: File(image.path)),
          );
          FocusManager.instance.primaryFocus?.unfocus();
          final rawFile = markedFile ?? File(image.path);
          final compressedFile = await compressImageIfNeeded(rawFile);
          item.attachments.add(compressedFile);
        }
      } else {
        final List<XFile> pickedList = await picker.pickMultiImage(
          imageQuality: 70,
          maxWidth: 1280,
          maxHeight: 1280,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        if (pickedList.isNotEmpty) {
          if (pickedList.length == 1) {
            final xFile = pickedList.first;
            final markedFile = await Get.to<File?>(
              () => MarkImageScreen(imageFile: File(xFile.path)),
            );
            FocusManager.instance.primaryFocus?.unfocus();
            final rawFile = markedFile ?? File(xFile.path);
            final compressedFile = await compressImageIfNeeded(rawFile);
            item.attachments.add(compressedFile);
          } else {
            // Bulk gallery selection: compress all images concurrently
            final compressedFiles = await Future.wait(
              pickedList
                  .map((xFile) => compressImageIfNeeded(File(xFile.path))),
            );
            item.attachments.addAll(compressedFiles);
          }
        }
      }
    } catch (e) {
      showToastDialog(msg: "Error picking image: $e");
    } finally {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void removeAttachment(ObservationItemDraft item, int index) {
    if (index >= 0 && index < item.attachments.length) {
      item.attachments.removeAt(index);
    }
  }

  void toggleAssignee(ObservationItemDraft item, AssignUserRoleModel user) {
    final exists = item.selectedAssignees.any(
      (e) => e.userId == user.userId && e.role == user.role,
    );
    if (exists) {
      item.selectedAssignees.removeWhere(
        (e) => e.userId == user.userId && e.role == user.role,
      );
    } else {
      item.selectedAssignees.add(user);
    }
  }

  Future<void> submitObservation() async {
    if (observationNameController.text.trim().isEmpty) {
      showToastDialog(msg: "Observation Name is required");
      return;
    }
    if (selectedProject.value == null) {
      showToastDialog(msg: "Please select a Project");
      return;
    }
    if (selectedCategory.value == null) {
      showToastDialog(msg: "Please select a Category");
      return;
    }

    // Validate items
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.remarkController.text.trim().isEmpty) {
        showToastDialog(msg: "Description is required for item #${i + 1}");
        return;
      }
      if (item.selectedAssignees.isEmpty) {
        showToastDialog(
            msg: "At least one assignee is required for item #${i + 1}");
        return;
      }
    }

    isSubmitting.value = true;
    submitStatus.value = "Optimizing images...";

    try {
      final project = selectedProject.value;
      final role = await LocalPreference.getRole();
      final userName = await LocalPreference.getUserName();
      final userId = await LocalPreference.getUserID();

      final token = await LocalPreference.getAccessToken();
      String url =
          "${ApplicationUrl.baseUrlCheckList}observations/submit_form/";

      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      request.fields['observation_name'] =
          observationNameController.text.trim();
      request.fields['project'] = project?.id?.toString() ?? '';
      request.fields['project_name'] = project?.name ?? '';
      request.fields['category'] = selectedCategory.value?.id?.toString() ?? '';
      request.fields['category_name'] = selectedCategory.value?.name ?? '';
      request.fields['tower'] =
          selectedTower.value?.buildingId?.toString() ?? '';
      request.fields['tower_name'] = selectedTower.value?.buildingName ?? '';
      request.fields['floor'] = selectedFloor.value?.id?.toString() ?? '';
      request.fields['floor_name'] = selectedFloor.value?.name ?? '';
      request.fields['attendees'] = '[]';
      request.fields['created_by_id'] = userId.toString();
      request.fields['created_by_name'] = userName;
      request.fields['created_by_role_name'] = role;

      // Fast check and compress any remaining uncompressed attachments
      final allCompressFutures = <Future<void>>[];
      for (final item in items) {
        for (int k = 0; k < item.attachments.length; k++) {
          final index = k;
          allCompressFutures.add(() async {
            item.attachments[index] =
                await compressImageIfNeeded(item.attachments[index]);
          }());
        }
      }
      if (allCompressFutures.isNotEmpty) {
        await Future.wait(allCompressFutures);
      }

      submitStatus.value = "Preparing payload...";

      final fileFutures = <Future<http.MultipartFile>>[];

      for (int i = 0; i < items.length; i++) {
        final item = items[i];
        request.fields['items[$i][repetition]'] =
            item.repetitionController.text.trim();
        request.fields['items[$i][gap_type]'] =
            item.gapTypeController.text.trim();
        request.fields['items[$i][description]'] =
            item.remarkController.text.trim();
        request.fields['items[$i][resolution_advised]'] =
            item.resolutionController.text.trim();

        for (int j = 0; j < item.selectedAssignees.length; j++) {
          final assignee = item.selectedAssignees[j];
          final first = (assignee.firstName ?? '').trim();
          final last = (assignee.lastName ?? '').trim();
          final String formattedName;
          if (first.isEmpty && last.isEmpty) {
            formattedName = assignee.role ?? '';
          } else if (first.isEmpty) {
            formattedName = last;
          } else if (last.isEmpty) {
            formattedName = first;
          } else if (first.toLowerCase() == last.toLowerCase()) {
            formattedName = first;
          } else {
            formattedName = '$first $last';
          }

          request.fields['items[$i][assignments][$j][user_id]'] =
              assignee.userId.toString();
          request.fields['items[$i][assignments][$j][user_name]'] =
              formattedName;
          request.fields['items[$i][assignments][$j][role_name]'] =
              assignee.role ?? '';
        }

        for (int k = 0; k < item.attachments.length; k++) {
          final filePath = item.attachments[k].path;
          final lower = filePath.toLowerCase();
          MediaType contentType;
          if (lower.endsWith('.png')) {
            contentType = MediaType('image', 'png');
          } else if (lower.endsWith('.webp')) {
            contentType = MediaType('image', 'webp');
          } else {
            contentType = MediaType('image', 'jpeg');
          }

          request.fields['items[$i][attachments][$k][type]'] = 'observation';
          fileFutures.add(
            http.MultipartFile.fromPath(
              'items[$i][attachments][$k][file]',
              filePath,
              contentType: contentType,
            ),
          );
        }
      }

      if (fileFutures.isNotEmpty) {
        final multipartFiles = await Future.wait(fileFutures);
        request.files.addAll(multipartFiles);
      }

      submitStatus.value = request.files.isNotEmpty
          ? "Uploading ${request.files.length} images..."
          : "Uploading observation...";

      debugPrint("--- SUBMITTING QC OBSERVATION REQUEST ---");
      debugPrint("URL: $url");
      debugPrint("Files count: ${request.files.length}");
      debugPrint("------------------------------------------");

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 120),
        onTimeout: () {
          throw TimeoutException(
              "Connection timed out. Please check your internet connection.");
        },
      );
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("--- QC OBSERVATION SUBMIT RESPONSE ---");
      debugPrint("Response Status: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");
      debugPrint("----------------------------------------");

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
                    "Observation Created Successfully",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Your QC observation has been logged and assigned successfully.",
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
                      onPressed: () {
                        Get.back(); // close dialog
                        if (Get.isRegistered<ObservationItemsController>()) {
                          Get.find<ObservationItemsController>()
                              .fetchObservationItems();
                          Get.back(result: true);
                        } else {
                          Get.off(() => const ObservationListItemsScreen());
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
      } else {
        showToastDialog(msg: "Failed to submit: Status ${response.statusCode}");
      }
    } on SocketException catch (e) {
      debugPrint("SocketException in submitObservation: $e");
      showToastDialog(
          msg: "Network error: Connection failed. Please try again.");
    } on TimeoutException catch (e) {
      debugPrint("TimeoutException in submitObservation: $e");
      showToastDialog(msg: "Request timed out. Please try again.");
    } catch (e) {
      debugPrint("Error in submitObservation: $e");
      showToastDialog(msg: "Failed to submit observation: $e");
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    for (final item in items) {
      item.dispose();
    }
    customLocationController.dispose();
    observationNameController.dispose();
    userSearchController.dispose();
    super.onClose();
  }
}
