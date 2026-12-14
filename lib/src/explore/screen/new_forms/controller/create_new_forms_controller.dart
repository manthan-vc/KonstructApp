// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/src/explore/screen/new_forms/model/manual_template_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../../sessions/local_preference.dart';
import '../model/assign_user_model.dart';
import '../model/assign_user_role_model.dart';
import '../model/manual_floor_model.dart';
import '../model/manual_phase_model.dart';
import '../model/manual_stage_model.dart';
import '../model/manual_tower_model.dart';
import '../screen/new_form_screen.dart';
import 'manual_checklist_controller.dart';

class CreateNewFormsController extends GetxController {
  var manualChecklist = <ManualTemplateModel>[].obs;
  var isLoading = false.obs;

  final TextEditingController locationController = TextEditingController();

  /// Checklist Date & Time
  var selectedChecklistDate = DateTime.now().obs;
  var selectedChecklistTime = TimeOfDay.now().obs;

  String get formattedChecklistDate {
    final d = selectedChecklistDate.value;
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  String get formattedChecklistTime {
    final t = selectedChecklistTime.value;
    return "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
  }

  String get displayChecklistDate {
    final d = selectedChecklistDate.value;
    return "${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}";
  }

  String get displayChecklistTime {
    final t = selectedChecklistTime.value;
    final hour = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? "PM" : "AM";
    return "${hour.toString().padLeft(2, '0')}:$minute $period";
  }

  /// selected template
  Rxn<ManualTemplateModel> selectedTemplate = Rxn<ManualTemplateModel>();

  /// selected answers
  var selectedAnswers = <int, int>{}.obs;

  /// attachment path
  var attachments = <int, String>{}.obs;

  /// photo path
  var photos = <int, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPhase();
    fetchManualChecklist();
    fetchUser();
  }

  var phaseModel = <ManualPhaseModel>[].obs;
  var selectedPhase = Rxn<ManualPhaseModel>();

  void selectPhase(ManualPhaseModel? value) {
    selectedPhase.value = value;
  }

  Future<void> fetchPhase() async {
    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.baseUrlProject}phases/list/${selectedProject?.projectId.toString()}/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        phaseModel.value =
            (parsed as List).map((v) => ManualPhaseModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  var stageModel = <ManualStageModel>[].obs;
  var selectedStage = Rxn<ManualStageModel>();

  void selectStage(ManualStageModel? value) {
    selectedStage.value = value;
  }

  Future<void> fetchStage(String phaseID) async {
    try {
      stageModel.clear();
      selectedStage.value = null;
      String url =
          "${ApplicationUrl.baseUrlProject}stages/list/by_phase/$phaseID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        stageModel.value =
            (parsed as List).map((v) => ManualStageModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  var towerModel = <ManualTowerModel>[].obs;
  var selectedTower = Rxn<ManualTowerModel>();

  void selectTower(ManualTowerModel? value) {
    selectedTower.value = value;
  }

  Future<void> fetchTower() async {
    try {
      towerModel.clear();
      selectedTower.value = null;
      final selectedProject = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.baseUrlProject}buildings/list/by_project/${selectedProject?.projectId.toString()}/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        towerModel.value =
            (parsed as List).map((v) => ManualTowerModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  var floorModel = <ManualFloorModel>[].obs;
  var selectedFloor = Rxn<ManualFloorModel>();

  void selectFloor(ManualFloorModel? value) {
    selectedFloor.value = value;
  }

  Future<void> fetchFloor(String towerID) async {
    try {
      floorModel.clear();
      selectedFloor.value = null;
      String url =
          "${ApplicationUrl.baseUrlProject}levels/by_building/$towerID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        floorModel.value =
            (parsed as List).map((v) => ManualFloorModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  var userList = <AssignUserRoleModel>[].obs;

  /// selected user-role combinations
  var selectedUsers = <AssignUserRoleModel>[].obs;

  void toggleUserSelection(AssignUserRoleModel user) {
    final exists = selectedUsers.any(
      (e) => e.userId == user.userId && e.role == user.role,
    );

    if (exists) {
      selectedUsers.removeWhere(
        (e) => e.userId == user.userId && e.role == user.role,
      );
    } else {
      selectedUsers.add(user);
    }
  }

  Future<void> fetchUser() async {
    try {
      final project = await LocalPreference.getSelectedProject();
      // ─── Get current logged-in user ID ───────────────────
      final currentUserId = await LocalPreference.getUserID();

      String url =
          "${ApplicationUrl.baseUrlUser}user-list/list/?project_id=${project?.projectId.toString()}";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        final users =
            (parsed as List).map((v) => AssignUserModel.fromJson(v)).toList();

        List<AssignUserRoleModel> flattenedUsers = [];
        List<AssignUserRoleModel> currentUserEntries = [];

        for (final user in users) {
          for (final role in user.roles ?? []) {
            final entry = AssignUserRoleModel(
              userId: user.userId,
              firstName: user.firstName,
              lastName: user.lastName,
              role: role,
            );

            if (user.userId == currentUserId) {
              // ─── Current user: auto-add to selectedUsers, hide from list ───
              currentUserEntries.add(entry);
            } else {
              flattenedUsers.add(entry);
            }
          }
        }

        // Assign only other users to the visible list
        userList.value = flattenedUsers;

        // Auto-select all role entries of the current user
        if (currentUserEntries.isNotEmpty) {
          for (final entry in currentUserEntries) {
            final alreadyAdded = selectedUsers.any(
              (e) => e.userId == entry.userId && e.role == entry.role,
            );
            if (!alreadyAdded) {
              selectedUsers.add(entry);
            }
          }
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> submitChecklist() async {
    try {
      if (locationController.text.trim().isEmpty) {
        showToastDialog(
          msg: "Location field is mandatory",
        );
        return;
      }
      isLoading.value = true;

      final project = await LocalPreference.getSelectedProject();
      final role = await LocalPreference.getRole();
      final userName = await LocalPreference.getUserName();

      final answersPayload = [];

      for (final section in selectedTemplate.value?.sections ?? []) {
        for (final question in section.questions ?? []) {
          answersPayload.add({
            "question": question.id,
            "assigned_to": selectedUsers.map((user) {
              return {
                "user_id": user.userId,
                "name": "${user.firstName} ${user.lastName}",
                "role": user.role,
              };
            }).toList(),
          });
        }
      }

      final payload = {
        "template": selectedTemplate.value?.id.toString(),
        "project_id": project?.projectId.toString(),
        "project_name": project?.projectName ?? "",
        "phase_id": selectedPhase.value?.phaseId.toString(),
        "phase_name": selectedPhase.value?.phaseName ?? "",
        "stage_id": selectedStage.value?.stageId.toString(),
        "stage_name": selectedStage.value?.stageName ?? "",
        "tower_id": selectedTower.value?.buildingId.toString(),
        "tower_name": selectedTower.value?.buildingName ?? "",
        "floor_id": selectedFloor.value?.id.toString(),
        "floor_name": selectedFloor.value?.name ?? "",
        "location_text": locationController.text,
        "checklist_date": formattedChecklistDate,
        "checklist_time": formattedChecklistTime,
        "role": role,
        "created_by_name": userName,
        "answers": jsonEncode(answersPayload),
      };

      String url =
          "${ApplicationUrl.baseUrlCheckList}manual-checklists/create/";

      http.Response response = await postHttpToken(
        url,
        jsonEncode(payload),
      );

      // Fallback to multipart/form-data if server expects form-data
      if (response.statusCode != 200 && response.statusCode != 201) {
        final multipartResponse = await postHttpTokenAttchement(
          url,
          payload,
          [],
          [],
        );
        if (multipartResponse.statusCode == 200 ||
            multipartResponse.statusCode == 201) {
          response = multipartResponse;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Checklist submitted successfully");
        _clearForm();
        if (Get.isRegistered<ManualChecklistController>()) {
          Get.find<ManualChecklistController>().fetchManualChecklist();
          Get.back(result: true);
        } else {
          Get.off(() => const NewFormScreen());
        }
      } else {
        log(response.body);
        showToastDialog(
            msg: "${response.statusCode} Failed to submit checklist");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _clearForm() {
    selectedTemplate.value = null;

    selectedPhase.value = null;
    selectedStage.value = null;
    selectedTower.value = null;
    selectedFloor.value = null;

    selectedUsers.clear();

    selectedAnswers.clear();

    attachments.clear();
    photos.clear();

    locationController.clear();

    selectedChecklistDate.value = DateTime.now();
    selectedChecklistTime.value = TimeOfDay.now();
  }

  Future<void> fetchManualChecklist() async {
    try {
      isLoading.value = true;
      final selectedProject = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.baseUrlCheckList}manual-checklist-templates/?project_id=${selectedProject?.projectId.toString()}";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        manualChecklist.value = (parsed as List)
            .map((v) => ManualTemplateModel.fromJson(v))
            .toList();
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void selectTemplate(ManualTemplateModel? value) {
    selectedTemplate.value = value;
  }

  void selectAnswer(int questionId, int optionId) {
    selectedAnswers[questionId] = optionId;
  }

  void setAttachment(int questionId, String path) {
    attachments[questionId] = path;
  }

  void setPhoto(int questionId, String path) {
    photos[questionId] = path;
  }

  @override
  void dispose() {
    super.dispose();
    locationController.dispose();
  }
}
