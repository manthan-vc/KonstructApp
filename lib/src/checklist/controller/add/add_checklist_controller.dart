// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:ndialog/ndialog.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/src/checklist/model/add/checklist_category_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_phase_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_purpose_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_room_model.dart';
import 'package:konstruct/src/checklist/model/add/checklist_stage_model.dart';
import 'package:konstruct/src/project/model/flat_level_model.dart';
import '../../../../sessions/local_preference.dart';
import '../../../../widget/camera/custom_camera.dart';
import '../../../../widget/loading_dialog.dart';
import '../../../../widget/photo_annotation_screen.dart';
import '../../../../widget/toast_dialog.dart';
import '../../../project/model/tower_model.dart';
import '../../model/add/checklist_item.dart';

import 'package:konstruct/src/checklist/model/add/checklist_tfu_model.dart'
    hide Flats;

class AddChecklistController extends GetxController {
  final TextEditingController titleController = TextEditingController();

  var checkListStatus = Rxn<ChecklistTFUModel>();
  var purpose = <ChecklistPurposeModel>[].obs;
  var selectedPurpose = Rxn<ChecklistPurposeModel>();

  var phase = <ChecklistPhaseModel>[].obs;
  var selectedPhase = Rxn<ChecklistPhaseModel>();

  var stage = <ChecklistStageModel>[].obs;
  var selectedStage = Rxn<ChecklistStageModel>();

  var category = <ChecklistCategoryModel>[].obs;
  var selectedCategory = Rxn<ChecklistCategoryModel>();

  var rooms = <ChecklistRoomModel>[].obs;
  var selectedRooms = <ChecklistRoomModel>[].obs;

  var level1Items = <Level1>[].obs;
  var selectedLevel1 = Rxn<Level1>();

  var level2Items = <Level2>[].obs;
  var selectedLevel2 = Rxn<Level2>();

  var level3Items = <Level3>[].obs;
  var selectedLevel3 = Rxn<Level3>();

  var level4Items = <Level4>[].obs;
  var selectedLevel4 = Rxn<Level4>();

  var level5Items = <Level5>[].obs;
  var selectedLevel5 = Rxn<Level5>();

  var level6Items = <Level6>[].obs;
  var selectedLevel6 = Rxn<Level6>();

  void clearAllLevels() {
    selectedLevel1.value = null;
    selectedLevel2.value = null;
    selectedLevel3.value = null;
    selectedLevel4.value = null;
    selectedLevel5.value = null;
    selectedLevel6.value = null;
  }

  var options = <OptionModel>[].obs;

  void addOption() {
    options.add(OptionModel());
  }

  void removeOption(int index) {
    if (options.length > index) {
      options.removeAt(index);
    }
  }

  void clearOptions() {
    options.clear();
  }

  RxList<ChecklistItem> questions = <ChecklistItem>[].obs;

  void addQuestion({File? defaultImage}) {
    questions.add(
      ChecklistItem(
        initialAttachments: defaultImage != null ? [defaultImage] : [],
      ),
    );
  }

  void removeQuestion(int index) {
    if (questions.length > index) {
      questions.removeAt(index);
    }
  }

  Future<void> captureQuestionImage(
    ChecklistItem question,
  ) async {
    final result = await Get.to(
      () => const CameraScreen(
        isFrontCamera: false,
      ),
    );

    if (result == null) return;

    final annotatedBytes = await Get.to(
      () => PhotoAnnotationScreen(
        imagePath: result.path,
      ),
    );

    if (annotatedBytes == null) return;

    final file = File(
        '${Directory.systemTemp.path}/${DateTime.now().millisecondsSinceEpoch}.png');

    await file.writeAsBytes(annotatedBytes);

    question.attachments.add(file);
  }

  Future<void> fetchCheckListTFUStatus(int projectId) async {
    try {
      String url = "${ApplicationUrl.checkListTFU}$projectId/nested/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        checkListStatus.value = ChecklistTFUModel.fromJson(parsed);
      } else {
        log('Failed to fetch checklist data: ${response.statusCode}');
      }
    } catch (e) {
      log('Checklist fetch error: $e');
    }
  }

  var selectedTower = Rxn<TowerModel>();
  var selectedFloor = Rxn<FlatLevelModel>();
  var selectedFlat = Rxn<Flats>();
  var tower = <TowerModel>[].obs;

  Future<void> fetchTower() async {
    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      String url =
          "${ApplicationUrl.baseUrlProject}buildings/by_project/${selectedProject?.projectId.toString()}/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        tower.value =
            (parsed as List).map((v) => TowerModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  var floor = <FlatLevelModel>[].obs;

  Future<void> fetchFloor(String towerID) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlProject}levels-with-flats/$towerID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        floor.value =
            (parsed as List).map((v) => FlatLevelModel.fromJson(v)).toList();
      } else {}
    } catch (e) {}
  }

  Future<void> fetchPurpose(
    String projectID, {
    String? initialPhaseId,
    String? initialPhaseName,
  }) async {
    try {
      String url = "${ApplicationUrl.checkListPurpose}$projectID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        purpose.value = (parsed as List)
            .map((v) => ChecklistPurposeModel.fromJson(v))
            .toList();

        if (purpose.isNotEmpty) {
          final autoPurpose =
              purpose.firstWhereOrNull((p) => p.isCurrent == true) ??
                  purpose.first;
          selectedPurpose.value = autoPurpose;
          await fetchPhase(
            autoPurpose.id.toString(),
            initialPhaseId: initialPhaseId,
            initialPhaseName: initialPhaseName,
          );
        }
      } else {}
    } catch (e) {
      log("Error fetching purpose: $e");
    }
  }

  Future<void> fetchPhase(
    String purposeID, {
    String? initialPhaseId,
    String? initialPhaseName,
  }) async {
    try {
      String url = "${ApplicationUrl.checkListPhase}$purposeID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        phase.value = (parsed as List)
            .map((v) => ChecklistPhaseModel.fromJson(v))
            .toList();

        if (phase.isNotEmpty) {
          ChecklistPhaseModel? matchedPhase;
          if (initialPhaseId != null && initialPhaseId.isNotEmpty) {
            matchedPhase = phase.firstWhereOrNull(
              (p) => p.id?.toString() == initialPhaseId.toString(),
            );
          }
          if (matchedPhase == null &&
              initialPhaseName != null &&
              initialPhaseName.isNotEmpty) {
            matchedPhase = phase.firstWhereOrNull(
              (p) =>
                  p.name?.trim().toLowerCase() ==
                  initialPhaseName.trim().toLowerCase(),
            );
          }

          if (matchedPhase != null) {
            selectedPhase.value = matchedPhase;
            await fetchStage(matchedPhase.id.toString());
          } else if (phase.length == 1) {
            selectedPhase.value = phase.first;
            await fetchStage(phase.first.id.toString());
          }
        }
      } else {}
    } catch (e) {
      log("Error fetching phase: $e");
    }
  }

  Future<void> fetchStage(String phaseID) async {
    try {
      selectedStage.value = null;
      stage.clear();
      String url = "${ApplicationUrl.checkListStage}$phaseID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        stage.value = (parsed as List)
            .map((v) => ChecklistStageModel.fromJson(v))
            .toList();

        if (stage.length == 1) {
          selectedStage.value = stage.first;
        } else {
          selectedStage.value = null;
        }
      } else {
        selectedStage.value = null;
      }
    } catch (e) {
      selectedStage.value = null;
      log("Error fetching stage: $e");
    }
  }

  Future<void> fetchCategory(String projectID) async {
    try {
      String url = "${ApplicationUrl.checkListCategory}$projectID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        category.value = (parsed as List)
            .map((v) => ChecklistCategoryModel.fromJson(v))
            .toList();
      } else {}
    } catch (e) {}
  }

  Future<void> fetchRoom(
    String projectID, {
    int? initialRoomId,
    String? initialRoomName,
  }) async {
    try {
      String url = "${ApplicationUrl.checkListRooms}$projectID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        rooms.value = (parsed as List)
            .map((v) => ChecklistRoomModel.fromJson(v))
            .toList();

        if (rooms.isNotEmpty &&
            (initialRoomId != null ||
                (initialRoomName != null && initialRoomName.isNotEmpty))) {
          ChecklistRoomModel? matchedRoom;
          if (initialRoomId != null) {
            matchedRoom = rooms.firstWhereOrNull((r) => r.id == initialRoomId);
          }
          if (matchedRoom == null &&
              initialRoomName != null &&
              initialRoomName.isNotEmpty) {
            matchedRoom = rooms.firstWhereOrNull(
              (r) =>
                  r.rooms?.trim().toLowerCase() ==
                  initialRoomName.trim().toLowerCase(),
            );
          }
          if (matchedRoom != null && !selectedRooms.contains(matchedRoom)) {
            selectedRooms.add(matchedRoom);
          }
        }
      } else {}
    } catch (e) {}
  }

  List<File> allFiles = [];
  List<String> fieldNames = [];

  Future<void> submitUserChecklist(
    String projectID,
    String flatID,
    String towerID,
    String levelID,
  ) async {
    /// VALIDATION
    if (titleController.text.trim().isEmpty) {
      showToastDialog(msg: "Please enter checklist title");
      return;
    }

    if (selectedPurpose.value == null) {
      showToastDialog(msg: "Please select purpose");
      return;
    }

    if (selectedPhase.value == null) {
      showToastDialog(msg: "Please select phase");
      return;
    }

    if (selectedStage.value == null) {
      showToastDialog(msg: "Please select stage");
      return;
    }

    if (selectedCategory.value == null) {
      showToastDialog(msg: "Please select category");
      return;
    }

    /// IMPORTANT FIX
    if (flatID.isNotEmpty && selectedRooms.isEmpty) {
      showToastDialog(
        msg: "Please select at least one room",
      );
      return;
    }

    if (questions.isEmpty) {
      showToastDialog(msg: "Please add at least one question");
      return;
    }

    final CustomProgressDialog pd =
        loadingPleaseWaitDialog(context: Get.context!);

    pd.show();

    try {
      String url = ApplicationUrl.submitUserCreatedChecklist;

      final Map<String, dynamic> bodyMap = {
        "project_id": projectID,
        "name": titleController.text.trim(),
        "description": "User generated checklist",
        "category": selectedCategory.value?.id.toString() ?? "",
        "checker_remarks": "Initial inspection by checker",
        "purpose_id": selectedPurpose.value?.id.toString() ?? "",
        "phase_id": selectedPhase.value?.id.toString() ?? "",
        "stage_id": selectedStage.value?.id.toString() ?? "",
      };

      /// BUILDING
      if (towerID.isNotEmpty) {
        bodyMap["building_id"] = towerID;
      }

      /// LEVEL
      if (levelID.isNotEmpty) {
        bodyMap["level_id"] = levelID;
      }

      /// FLAT
      if (flatID.isNotEmpty) {
        bodyMap["flat_id"] = flatID;
      }

      /// CATEGORY LEVELS
      if (selectedLevel1.value != null) {
        bodyMap["level_1"] = selectedLevel1.value!.id.toString();
      }

      if (selectedLevel2.value != null) {
        bodyMap["level_2"] = selectedLevel2.value!.id.toString();
      }

      if (selectedLevel3.value != null) {
        bodyMap["level_3"] = selectedLevel3.value!.id.toString();
      }

      if (selectedLevel4.value != null) {
        bodyMap["level_4"] = selectedLevel4.value!.id.toString();
      }

      if (selectedLevel5.value != null) {
        bodyMap["level_5"] = selectedLevel5.value!.id.toString();
      }

      if (selectedLevel6.value != null) {
        bodyMap["level_6"] = selectedLevel6.value!.id.toString();
      }

      /// ROOM IDS
      for (int i = 0; i < selectedRooms.length; i++) {
        bodyMap["room_ids"] = jsonEncode(
          selectedRooms.map((e) => e.id).toList(),
        );
      }

      /// DEBUG
      debugPrint("========== ROOMS ==========");
      for (var room in selectedRooms) {
        debugPrint(
          "Room ID => ${room.id}",
        );
      }
      debugPrint("===========================");

      List<Map<String, dynamic>> items = [];

      List<File> allFiles = [];
      List<String> fileFieldNames = [];

      int imageCounter = 1;

      for (int qIndex = 0; qIndex < questions.length; qIndex++) {
        final question = questions[qIndex];

        List<String> imageKeys = [];

        for (int imgIndex = 0;
            imgIndex < question.attachments.length;
            imgIndex++) {
          final imageKey = "cat$imageCounter";

          imageKeys.add(imageKey);

          allFiles.add(
            question.attachments[imgIndex],
          );

          fileFieldNames.add(imageKey);

          imageCounter++;
        }

        items.add({
          "title": question.controller.text.trim(),
          "description": "",
          "photo_required": question.attachments.isNotEmpty,
          "ignore_now": false,
          "images": imageKeys,
          "options": [
            {
              "name": "Pass",
              "choice": "P",
            },
            {
              "name": "Fail",
              "choice": "F",
            }
          ]
        });
      }

      bodyMap["items"] = jsonEncode(items);

      debugPrint("========== REQUEST ==========");
      bodyMap.forEach((key, value) {
        debugPrint("$key : $value");
      });

      debugPrint("Files => $fileFieldNames");
      debugPrint("=============================");

      final response = await postHttpTokenAttchement(
        url,
        bodyMap,
        allFiles,
        fileFieldNames,
      );

      if (pd.isShowed) {
        pd.dismiss();
      }

      debugPrint("STATUS => ${response.statusCode}");
      debugPrint("BODY => ${response.body}");

      final parsed = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.back();

        showToastDialog(
          msg: parsed["message"] ?? "Checklist Created Successfully",
        );
      } else {
        showToastDialog(
          msg: parsed["error"] ??
              parsed["detail"] ??
              parsed["message"] ??
              "Something went wrong",
        );
      }
    } catch (e) {
      if (pd.isShowed) {
        pd.dismiss();
      }

      debugPrint("CHECKLIST ERROR => $e");

      showToastDialog(
        msg: e.toString(),
      );
    }
  }

  init() async {}

  @override
  void onInit() {
    super.onInit();
    init();
  }
}
