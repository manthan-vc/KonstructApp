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
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../safety_observation_controller.dart';

class RaiseSafetyObservationController extends GetxController {
  final formKey = GlobalKey<FormState>();

  var isLoadingProjects = false.obs;
  var isSubmitting = false.obs;

  var projects = <ProjectByUserModel>[].obs;
  var selectedProject = Rxn<ProjectByUserModel>();

  // Category
  var categories = [
    "Unsafe Act",
    "Unsafe Condition",
  ].obs;
  var selectedCategory = Rxn<String>();
  final TextEditingController descriptionCtrl = TextEditingController();

  // Location
  var wings = ["A", "B", "C", "D", "E", "F", "G", "NTA"].obs;
  var selectedWing = Rxn<String>();
  var floors = [
    "Basement 3",
    "Basement 2",
    "Basement 1",
    "Ground Floor",
    "1st Floor",
    "2nd Floor",
    "3rd Floor",
    "4th Floor",
    "5th Floor",
    "6th Floor",
    "7th Floor",
    "8th Floor",
    "9th Floor",
    "10th Floor",
    "11th Floor",
    "12th Floor",
    "13th Floor",
    "14th Floor",
    "15th Floor",
    "16th Floor",
    "17th Floor",
    "18th Floor",
    "19th Floor",
    "20th Floor",
    "21st Floor",
    "22nd Floor",
    "Terrace"
  ].obs;
  var selectedFloor = Rxn<String>();
  final TextEditingController flatAreaCtrl = TextEditingController();

  // Photo
  var photoAttachment = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  // Hazard / Risk
  var selectedHazards = <String>[].obs;
  var risks = ["Low Risk", "Medium Risk", "High Risk"].obs;
  var selectedRisk = Rxn<String>();

  // Contractor
  var contractors = <String>[].obs;
  var selectedContractor = Rxn<String>();
  final TextEditingController otherContractorCtrl = TextEditingController();

  // Target Date/Time
  var targetDate = Rxn<DateTime>();
  var targetTime = Rxn<TimeOfDay>();

  // CA / PA
  final TextEditingController correctiveActionCtrl = TextEditingController();
  final TextEditingController preventiveActionCtrl = TextEditingController();

  // Makers
  var makers = <Map<String, dynamic>>[].obs;
  var selectedMakers = <Map<String, dynamic>>[].obs;
  var isMakerDropdownOpen = false.obs;

  final SignatureController signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @override
  void onInit() {
    super.onInit();
    fetchProjects();
    fetchContractors();
    fetchMakers();
  }

  @override
  void onClose() {
    descriptionCtrl.dispose();
    flatAreaCtrl.dispose();
    otherContractorCtrl.dispose();
    correctiveActionCtrl.dispose();
    preventiveActionCtrl.dispose();
    signatureController.dispose();
    super.onClose();
  }

  Future<void> fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      final response = await getHttp(ApplicationUrl.projectByUser);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        projects.value = (parsed as List)
            .map((e) => ProjectByUserModel.fromJson(e))
            .toList();
      } else {
        showToastDialog(msg: "Failed to load projects: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error loading projects: $e");
    } finally {
      isLoadingProjects.value = false;
    }
  }

  Future<void> fetchContractors() async {
    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      final orgId = await LocalPreference.getOrg();
      final projectID = selectedProject?.projectId?.toString();
      final orgIdStr = orgId?.toString();

      final url =
          "https://konstruct.world/users/contractors/?org_id=$orgIdStr&project_id=$projectID";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is List) {
          final mapped = parsed
              .map((e) {
                if (e is Map) {
                  return (e['name'] ??
                          e['first_name'] ??
                          e['company_name'] ??
                          e['username'] ??
                          e.toString())
                      .toString();
                }
                return e.toString();
              })
              .toList()
              .cast<String>();
          mapped.add("Other(Please specify)");
          contractors.value = mapped;
        }
      } else {
        showToastDialog(
            msg: "Failed to load contractors: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error loading contractors: $e");
    }
  }

  Future<void> fetchMakers() async {
    try {
      final selectedProject = await LocalPreference.getSelectedProject();
      final projectID = selectedProject?.projectId?.toString();
      final url =
          "https://konstruct.world/users/by-project/?project_id=$projectID";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is List) {
          final allUsers =
              parsed.map((e) => e as Map<String, dynamic>).toList();
          makers.value = allUsers.where((user) {
            final role = user["role"];
            final roles = user["roles"];
            if (role == "MAKER") return true;
            if (roles is List && roles.contains("MAKER")) return true;
            return false;
          }).toList();
        }
      } else {
        showToastDialog(msg: "Failed to load makers: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error loading makers: $e");
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile =
        await _picker.pickImage(source: source, imageQuality: 70);
    if (pickedFile != null) {
      photoAttachment.value = File(pickedFile.path);
    }
  }

  void toggleHazard(String hazard) {
    if (selectedHazards.contains(hazard)) {
      selectedHazards.remove(hazard);
    } else {
      selectedHazards.add(hazard);
    }
  }

  void toggleMaker(Map<String, dynamic> maker) {
    if (selectedMakers.contains(maker)) {
      selectedMakers.remove(maker);
    } else {
      selectedMakers.add(maker);
    }
  }

  void selectAllMakers() {
    selectedMakers.assignAll(makers);
  }

  void clearMakers() {
    selectedMakers.clear();
  }

  Future<void> submitObservation() async {
    if (selectedCategory.value == null || descriptionCtrl.text.isEmpty) {
      showToastDialog(msg: "Please provide category and description");
      return;
    }
    if (selectedWing.value == null ||
        selectedFloor.value == null ||
        flatAreaCtrl.text.isEmpty) {
      showToastDialog(msg: "Please provide complete location details");
      return;
    }
    if (photoAttachment.value == null) {
      showToastDialog(msg: "Please attach a photograph");
      return;
    }
    if (selectedHazards.isEmpty || selectedRisk.value == null) {
      showToastDialog(msg: "Please select hazards and risk");
      return;
    }
    if (selectedContractor.value == null) {
      showToastDialog(msg: "Please select a contractor");
      return;
    }
    if (selectedContractor.value == "Other(Please specify)" &&
        otherContractorCtrl.text.isEmpty) {
      showToastDialog(msg: "Please specify the other contractor");
      return;
    }
    if (targetDate.value == null || targetTime.value == null) {
      showToastDialog(msg: "Please select target date and time");
      return;
    }
    if (correctiveActionCtrl.text.isEmpty) {
      showToastDialog(msg: "Please provide corrective action");
      return;
    }
    if (signatureController.isEmpty) {
      showToastDialog(msg: "Please provide creator signature");
      return;
    }
    if (selectedMakers.isEmpty) {
      showToastDialog(msg: "Please assign to at least one maker");
      return;
    }

    try {
      isSubmitting.value = true;

      final signatureBytes = await signatureController.toPngBytes();
      File? signatureFile;
      if (signatureBytes != null) {
        final tempDir = await getTemporaryDirectory();
        signatureFile = await File('${tempDir.path}/signature.png').create();
        await signatureFile.writeAsBytes(signatureBytes);
      }

      final actualContractor =
          selectedContractor.value == "Other(Please specify)"
              ? otherContractorCtrl.text
              : selectedContractor.value!;

      final date = targetDate.value!;
      final time = targetTime.value!;
      final dateTimeStr =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}T${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

      String ca_pa = "<b>Corrective Action:</b> \n${correctiveActionCtrl.text}";
      if (preventiveActionCtrl.text.isNotEmpty) {
        ca_pa +=
            "<br><br><b>Preventive Action:</b>\n${preventiveActionCtrl.text}";
      }

      Map<String, dynamic> fields = {
        'template': "98",
        'org_id': "183",
        'project_id': selectedProject?.value?.id.toString() ?? '146',
        'project_name': selectedProject.value?.name ?? 'KT-3',
        'status': "PENDING_MAKER",
        'unsafe_act_condition_category': selectedCategory.value!,
        'unsafe_act_condition_description': descriptionCtrl.text,
        'location_wing': selectedWing.value!,
        'location_floor': selectedFloor.value!,
        'location_flat_area': flatAreaCtrl.text,
        'location_combined':
            "${selectedWing.value}, ${selectedFloor.value}, ${flatAreaCtrl.text}",
        'hazard_categories': jsonEncode(selectedHazards),
        'risk': selectedRisk.value!,
        'name_of_contractor': actualContractor,
        '_contractor_selection': selectedContractor.value!,
        'target_date': dateTimeStr,
        'ca_pa_combined': ca_pa,
        'maker_ids': jsonEncode(selectedMakers.map((m) => m['id']).toList()),
      };

      List<File> files = [];
      List<String> fileFieldNames = [];

      if (photoAttachment.value != null) {
        files.add(photoAttachment.value!);
        fileFieldNames.add('photograph_of_unsafe_act');
      }

      if (signatureFile != null) {
        files.add(signatureFile!);
        fileFieldNames.add('creator_signature');
      }

      final response = await postHttpTokenAttchement(
        'https://konstruct.world/checklists/safety/observations/',
        fields,
        files,
        fileFieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Observation Submitted Successfully");

        if (Get.isRegistered<SafetyObservationWebController>()) {
          Get.find<SafetyObservationWebController>().fetchMobileLoginUrl();
          Get.find<SafetyObservationWebController>().fetchObservations();
        }

        Get.back();
      } else {
        showToastDialog(
            msg: "Failed to submit observation: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error submitting observation: $e");
    } finally {
      isSubmitting.value = false;
    }
  }
}
