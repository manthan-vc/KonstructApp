// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import '../../../apiServices/core_http.dart';
import '../../../constant/application_url.dart';
import '../../../widget/toast_dialog.dart';
import '../../checklist/model/check_list_model_csm.dart';
import '../../checklist/model/init_context_model.dart' as init;

class FloorLevelChecklistController extends GetxController {
  final RxMap<int, int> selectedOptionIds = <int, int>{}.obs;
  final RxMap<int, String> remarks = <int, String>{}.obs;
  final RxMap<int, bool> loading = <int, bool>{}.obs;
  bool isLoading(int itemId) => loading[itemId] ?? false;
  int? selectedOptionId(int itemId) => selectedOptionIds[itemId];

  final RxMap<int, List<File>> images = <int, List<File>>{}.obs;

  void setRemark(int itemId, String value) {
    remarks[itemId] = value;
  }

  final RxSet<int> submittedItemIds = <int>{}.obs;

  void selectOption({
    required int itemId,
    required int optionId,
  }) {
    selectedOptionIds[itemId] = optionId;
  }

  Future<void> submitAnswer({
    required int itemId,
  }) async {
    final optionId = selectedOptionIds[itemId];
    if (optionId == null) return;
    final role = await LocalPreference.getRole();
    loading[itemId] = true;
    showToastDialog(msg: "Please wait...");

    // Prepare fields for multipart request
    Map<String, String> fields = {
      "checklist_item_id": itemId.toString(),
      "role": role.toLowerCase(),
      "option_id": optionId.toString(),
      "check_remark": remarks[itemId] ?? "",
    };

    // Prepare files (if any)
    final files = images[itemId] ?? [];
    List<String> fileFieldNames = List.filled(
        files.length, 'checker_media_multi'); // all files use same field name

    try {
      String url = ApplicationUrl.submitSchedule;

      // Use your custom API call for multipart/form-data
      final response = await patchHttpTokenAttachments(
        url,
        fields,
        files,
        fileFieldNames,
      );

      // Handle response
      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        showToastDialog(msg: "Answer Submitted Successfully!");
        submittedItemIds.add(itemId);
        remarks.remove(itemId);
        images.remove(itemId); // clear uploaded images
      } else {
        showToastDialog(
            msg: "Failed to submit. Status: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error: ${e.toString()}");
    } finally {
      loading[itemId] = false;
    }
  }

  Future<void> submitMakerAnswer({
    required int itemId,
  }) async {
    loading[itemId] = true;
    showToastDialog(msg: "Please wait...");

    try {
      String url = "${ApplicationUrl.baseUrlCheckList}done-maker/";

      // Prepare fields
      Map<String, String> fields = {
        'checklist_item_id': itemId.toString(),
        'maker_remark': remarks[itemId] ?? "",
        'remark': remarks[itemId] ?? "",
      };

      // Prepare files
      List<File> files = images[itemId] ?? [];
      List<String> fileFieldNames = List.filled(
          files.length, 'maker_media_multi'); // all files use same field name

      // Use your custom API call
      var response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      // Check response
      if (response.statusCode == 200 || response.statusCode == 201) {
        _handleSuccess(itemId);
        images.remove(itemId);
        showToastDialog(msg: "Submitted successfully!");
      } else {
        showToastDialog(
            msg: "Failed to submit. Status: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error: ${e.toString()}");
    } finally {
      loading[itemId] = false;
    }
  }

  void _handleSuccess(int itemId) {
    showToastDialog(msg: "Submitted");
    submittedItemIds.add(itemId);
    remarks.remove(itemId);
    selectedOptionIds.remove(itemId);
  }

  var floorChecklistResponse = Rxn<CheckListModelCSM>();
  var floorNotificationCount = 0.obs;
  var floorNotificationLoading = false.obs;
  var role = "".obs;

  Future<void> fetchTowerChecklistData({
    required String projectId,
    required String towerId,
    required String buildingId,
    required String phaseId,
    required String levelId,
  }) async {
    try {
      role.value = await LocalPreference.getRole();
      floorNotificationLoading.value = true;
      final url = "${ApplicationUrl.baseUrl}checklists/transfer-getchchklist/"
          "?project_id=$projectId"
          "&tower_id=$towerId"
          "&building_id=$buildingId"
          "&phase_id=$phaseId"
          "&level_id=$levelId"
          "&role_id=$role"
          "&limit=50"
          "&offset=0";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (role.value.trim().toLowerCase() == "intializer" ||
            role.value.trim().toLowerCase() == "maker") {
          initializerList.value = (jsonData['results'] as List)
              .map((e) => Checklist.fromJson(e))
              .toList();
        }
        final model = CheckListModelCSM.fromJson(jsonData);
        floorChecklistResponse.value = model;
        floorNotificationCount.value = model.count ?? 0;
      } else {
        _setEmptyTowerChecklist();
      }
    } catch (e) {
      _setEmptyTowerChecklist();
    } finally {
      floorNotificationLoading.value = false;
    }
  }

  void _setEmptyTowerChecklist() {
    floorChecklistResponse.value = CheckListModelCSM(
      count: 0,
      results: [],
      userGeneratedChecklists: [],
    );
    floorNotificationCount.value = 0;
  }

  var initContext = Rxn<init.InitContextModel>();

  Future<void> fetchInitConTText(
      {required String projectID,
      required String phaseID,
      required String towerID,
      required String levelID}) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}init-context/?project_id=$projectID&phase_id=$phaseID&building_id=$towerID&tower_id=$towerID&level_id=$levelID";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        initContext.value = init.InitContextModel.fromJson(parsed);
        if (initContext.value?.message == "Template found") {
          await createLiveCheckList(
            buildingID: initContext.value?.buildingId.toString() ?? "",
            levelID: levelID,
            phaseID: phaseID,
            projectID: projectID,
            purposeID: initContext.value?.purposeId.toString() ?? "",
            stageID: initContext.value?.stageId.toString() ?? "",
          );
        }
      } else {
        log("${response.statusCode}");
      }
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> createLiveCheckList({
    required String projectID,
    required String purposeID,
    required String phaseID,
    required String stageID,
    required String buildingID,
    required String levelID,
  }) async {
    try {
      String url =
          "${ApplicationUrl.baseUrlCheckList}create-live-checklist-from-template/";
      final body = {
        "building_id": buildingID,
        "level_id": levelID,
        "phase_id": phaseID,
        "project_id": projectID,
        "purpose_id": purposeID,
        "stage_id": stageID,
        "tower_id": buildingID
      };
      final response = await postHttpToken(url, jsonEncode(body));
      if (response.statusCode == 201) {
      } else {}
    } catch (e) {}
  }

  var initializerList = <Checklist>[].obs;
  final RxSet<String> initializedChecklistIds = <String>{}.obs;

  Future<void> fetchInitializerData(
      String projectID, String towerID, String phaseID, String levelID) async {
    try {
      final role = await LocalPreference.getRole();
      final response = await getHttp(
          "${ApplicationUrl.baseUrlCheckList}transfer-getchchklist/?project_id=$projectID&tower_id=$towerID&building_id=$towerID&limit=50&offset=0&role_id=$role&phase_id=$phaseID&level_id=$levelID");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> initializeChecklist(String checklistId) async {
    try {
      showToastDialog(msg: "please wait...");
      final body = jsonEncode({});

      final response = await postHttp(
        "${ApplicationUrl.baseUrlCheckList}start-checklist/$checklistId/",
        body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Checklist Initialized");
        initializedChecklistIds.add(checklistId);
      } else {
        showToastDialog(msg: "${response.statusCode} Something went wrong");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    }
  }

  Future<void> initializeChecklistItem({
    required String checklistId,
    required String itemId,
  }) async {
    try {
      showToastDialog(msg: "please wait...");
      final body = jsonEncode({});

      final response = await postHttp(
        "${ApplicationUrl.baseUrlCheckList}start-checklist-item/$checklistId/$itemId/",
        body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Question Initialized");

        final checklistIndex = initializerList.indexWhere(
          (c) => c.id.toString() == checklistId,
        );

        if (checklistIndex != -1) {
          final checklist = initializerList[checklistIndex];
          final updatedItems = checklist.items?.map((item) {
            if (item.id.toString() == itemId) {
              return Items(
                id: item.id,
                title: item.title,
                description: item.description,
                status: "in_progress",
                options: item.options,
                submissions: item.submissions,
              );
            }
            return item;
          }).toList();

          initializerList[checklistIndex] = Checklist(
            id: checklist.id,
            name: checklist.name,
            status: checklist.status,
            items: updatedItems,
          );

          initializerList.refresh();
        }
      } else {
        showToastDialog(msg: "${response.statusCode} Something went wrong");
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    }
  }
}
