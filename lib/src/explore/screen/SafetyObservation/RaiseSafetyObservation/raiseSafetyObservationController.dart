// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiservices/api_services.dart';
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/NewSafetyObservation/NewSafetyObservationController.dart';
import 'package:konstruct/src/home/model/project_by_user_model.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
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
  var wings = <String>[].obs;
  final Map<String, int> wingIdByName = {};
  var isLoadingWings = false.obs;
  var selectedWing = Rxn<String>();
  var floors = <String>[].obs;
  final Map<String, int> floorIdByName = {};
  var isLoadingFloors = false.obs;
  var selectedFloor = Rxn<String>();
  final TextEditingController flatAreaCtrl = TextEditingController();

  // Template / Org Context
  int? observationTemplateId;
  Map<String, dynamic>? observationTemplateHeaderMeta;
  int? _jwtOrgId;
  String _jwtOrgName = '';
  String _jwtRole = '';

  // Photo
  var photoAttachment = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  // Hazard / Risk
  var selectedHazards = <String>[].obs;
  var risks = ["Low Risk", "Medium Risk", "High Risk"].obs;
  var selectedRisk = Rxn<String>();

  // Contractor
  var contractors = <String>[].obs;
  final Map<String, int> contractorIdByName = {};
  var selectedContractor = Rxn<String>();
  final TextEditingController otherContractorCtrl = TextEditingController();

  // Target Date/Time
  var targetDate = Rxn<DateTime>();
  var targetTime = Rxn<TimeOfDay>();

  // CA / PA
  final TextEditingController correctiveActionCtrl = TextEditingController();
  final TextEditingController preventiveActionCtrl = TextEditingController();

  final SignatureController signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @override
  void onInit() {
    super.onInit();
    _loadJwtContext();
    fetchProjects();
    fetchContractors();
  }

  Future<void> _loadJwtContext() async {
    try {
      final token = await ApiServices.accessToken();
      if (token.isNotEmpty) {
        final decoded = JwtDecoder.decode(token);
        final rawOrg = decoded['org'];
        if (rawOrg is int) {
          _jwtOrgId = rawOrg;
        } else if (rawOrg != null) {
          _jwtOrgId = int.tryParse(rawOrg.toString());
        }
        _jwtOrgName =
            (decoded['organization_name'] ?? decoded['org_name'] ?? '')
                .toString()
                .trim();
        final roles = decoded['roles'];
        if (roles is List && roles.isNotEmpty) {
          _jwtRole = roles.first.toString().trim();
        }
      }
    } catch (e) {
      debugPrint("Error decoding JWT context: $e");
    }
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

  Future<void> fetchWings({String? projectId}) async {
    try {
      isLoadingWings.value = true;
      wings.clear();
      wingIdByName.clear();
      selectedWing.value = null;
      floors.clear();
      floorIdByName.clear();
      selectedFloor.value = null;

      final targetProjectId =
          projectId ?? selectedProject.value?.id?.toString();

      if (targetProjectId == null ||
          targetProjectId.isEmpty ||
          targetProjectId == '0') {
        return;
      }

      final url =
          "${ApplicationUrl.baseUrlProject}buildings/list/by_project/$targetProjectId/";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];
        if (parsed is List) {
          rawList = parsed;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            rawList = parsed['results'];
          } else if (parsed['data'] is List) {
            rawList = parsed['data'];
          } else if (parsed['buildings'] is List) {
            rawList = parsed['buildings'];
          }
        }

        final seen = <String>{};
        final loaded = <String>[];
        for (final item in rawList) {
          String name = '';
          int? id;
          if (item is Map) {
            name = (item['building_name'] ??
                    item['name'] ??
                    item['wing_name'] ??
                    '')
                .toString()
                .trim();
            final rawId = item['building_id'] ?? item['id'];
            if (rawId is int) {
              id = rawId;
            } else if (rawId != null) {
              id = int.tryParse(rawId.toString());
            }
          } else if (item != null) {
            name = item.toString().trim();
          }
          if (name.isNotEmpty && seen.add(name)) {
            loaded.add(name);
            if (id != null && id > 0) {
              wingIdByName[name] = id;
            }
          }
        }
        wings.assignAll(loaded);
      }
    } catch (e) {
      debugPrint("Error loading wings: $e");
      wings.clear();
      wingIdByName.clear();
    } finally {
      isLoadingWings.value = false;
    }
  }

  Future<void> onWingSelected(String? wingName) async {
    selectedWing.value = wingName;
    selectedFloor.value = null;
    floors.clear();
    floorIdByName.clear();
    if (wingName == null || wingName.trim().isEmpty) return;

    final buildingId = wingIdByName[wingName];
    if (buildingId != null && buildingId > 0) {
      await fetchFloors(buildingId);
    }
  }

  Future<void> fetchFloors(int buildingId) async {
    try {
      isLoadingFloors.value = true;
      floors.clear();
      floorIdByName.clear();
      selectedFloor.value = null;

      final url =
          "${ApplicationUrl.baseUrlProject}levels/by_building/$buildingId/";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];
        if (parsed is List) {
          rawList = parsed;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            rawList = parsed['results'];
          } else if (parsed['data'] is List) {
            rawList = parsed['data'];
          } else if (parsed['levels'] is List) {
            rawList = parsed['levels'];
          } else if (parsed['floors'] is List) {
            rawList = parsed['floors'];
          }
        }

        final seen = <String>{};
        final loaded = <String>[];
        for (final item in rawList) {
          String name = '';
          int? id;
          if (item is Map) {
            name = (item['name'] ??
                    item['level_name'] ??
                    item['floor_name'] ??
                    item['level'] ??
                    '')
                .toString()
                .trim();
            final rawId = item['id'] ?? item['level_id'] ?? item['floor_id'];
            if (rawId is int) {
              id = rawId;
            } else if (rawId != null) {
              id = int.tryParse(rawId.toString());
            }
          } else if (item != null) {
            name = item.toString().trim();
          }
          if (name.isNotEmpty && seen.add(name)) {
            loaded.add(name);
            if (id != null && id > 0) {
              floorIdByName[name] = id;
            }
          }
        }
        floors.assignAll(loaded);
      }
    } catch (e) {
      debugPrint("Error loading floors: $e");
      floors.clear();
      floorIdByName.clear();
    } finally {
      isLoadingFloors.value = false;
    }
  }

  List<ProjectByUserModel> _parseProjectList(dynamic parsed) {
    List<dynamic> rawList = [];
    if (parsed is List) {
      rawList = parsed;
    } else if (parsed is Map) {
      if (parsed['projects'] is List) {
        rawList = parsed['projects'];
      } else if (parsed['results'] is List) {
        rawList = parsed['results'];
      } else if (parsed['data'] is List) {
        rawList = parsed['data'];
      } else {
        rawList = [parsed];
      }
    }

    final seenIds = <int?>{};
    final loaded = <ProjectByUserModel>[];
    for (final e in rawList) {
      if (e is Map) {
        final map = Map<String, dynamic>.from(e);
        if (map['id'] == null && map['project_id'] != null) {
          map['id'] = map['project_id'];
        }
        if (map['name'] == null && map['project_name'] != null) {
          map['name'] = map['project_name'];
        }
        final model = ProjectByUserModel.fromJson(map);
        if ((model.id != null || (model.name ?? '').isNotEmpty) &&
            (model.id == null || seenIds.add(model.id))) {
          loaded.add(model);
        }
      }
    }
    return loaded;
  }

  Future<void> fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      List<ProjectByUserModel> loaded = [];

      final response = await getHttp(ApplicationUrl.projectByUser);
      if (response.statusCode == 200) {
        loaded = _parseProjectList(jsonDecode(response.body));
      }

      if (loaded.isEmpty) {
        final userId = await LocalPreference.getUserID();
        if (userId.toString().isNotEmpty) {
          final fallbackUrl =
              "https://konstruct.world/users/accesses/assigned-projects/?user_id=$userId";
          final fallbackRes = await getHttp(fallbackUrl);
          if (fallbackRes.statusCode == 200) {
            loaded = _parseProjectList(jsonDecode(fallbackRes.body));
          } else if (response.statusCode != 200) {
            showToastDialog(
                msg: "Failed to load projects: ${response.statusCode}");
          }
        } else if (response.statusCode != 200) {
          showToastDialog(
              msg: "Failed to load projects: ${response.statusCode}");
        }
      }

      projects.assignAll(loaded);

      if (projects.isNotEmpty) {
        final firstProject = projects.first;
        selectedProject.value = firstProject;
        isLoadingProjects.value = false;
        await onProjectSelected(firstProject);
      } else {
        selectedProject.value = null;
        wings.clear();
        wingIdByName.clear();
        selectedWing.value = null;
        floors.clear();
        floorIdByName.clear();
        selectedFloor.value = null;
      }
    } catch (e) {
      showToastDialog(msg: "Error loading projects: $e");
    } finally {
      isLoadingProjects.value = false;
    }
  }

  Future<int?> _resolveOrgId() async {
    final projOrg = selectedProject.value?.organizationId;
    if (projOrg != null && projOrg > 0) return projOrg;

    final prefOrg = await LocalPreference.getOrg();
    if (prefOrg > 0) return prefOrg;

    if (_jwtOrgId == null) {
      await _loadJwtContext();
    }
    return _jwtOrgId;
  }

  Future<void> fetchObservationTemplate({String? projectId}) async {
    try {
      final targetProjectId =
          projectId ?? selectedProject.value?.id?.toString();
      if (targetProjectId == null ||
          targetProjectId.isEmpty ||
          targetProjectId == '0') {
        return;
      }

      final orgId = await _resolveOrgId();
      final candidateUrls = <String>[
        if (orgId != null && orgId > 0)
          "${ApplicationUrl.baseUrlCheckList}safety/templates/?org_id=$orgId&project_id=$targetProjectId&template_type=OBSERVATION&status=ACTIVE&is_latest=true",
        if (orgId != null && orgId > 0)
          "${ApplicationUrl.baseUrlCheckList}safety/templates/?org_id=$orgId&project_id=$targetProjectId&status=ACTIVE&is_latest=true",
        "${ApplicationUrl.baseUrlCheckList}safety/templates/?project_id=$targetProjectId&status=ACTIVE&is_latest=true",
      ];

      for (final url in candidateUrls) {
        final response = await getHttp(url);
        if (response.statusCode != 200) continue;

        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];
        if (parsed is List) {
          rawList = parsed;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            rawList = parsed['results'];
          } else if (parsed['data'] is List) {
            rawList = parsed['data'];
          }
        }

        Map<String, dynamic>? matched;
        for (final item in rawList) {
          if (item is! Map) continue;
          final map = Map<String, dynamic>.from(item);
          final type = (map['report_template_type'] ??
                  map['template_type'] ??
                  '')
              .toString()
              .toUpperCase();
          final title = (map['name'] ?? map['title'] ?? '')
              .toString()
              .toLowerCase();
          if (type == 'OBSERVATION' ||
              title.contains('observation') ||
              title.contains('unsafe')) {
            matched = map;
            break;
          }
        }

        if (matched == null &&
            url.contains('template_type=OBSERVATION') &&
            rawList.isNotEmpty &&
            rawList.first is Map) {
          matched = Map<String, dynamic>.from(rawList.first as Map);
        }

        if (matched != null) {
          final rawId = matched['id'];
          observationTemplateId =
              rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
          if (matched['report_header_meta'] is Map) {
            observationTemplateHeaderMeta = Map<String, dynamic>.from(
                matched['report_header_meta'] as Map);
          } else {
            observationTemplateHeaderMeta = null;
          }
          return;
        }
      }
    } catch (e) {
      debugPrint("Error loading observation template: $e");
    }
  }

  Future<void> onProjectSelected(ProjectByUserModel? project) async {
    selectedProject.value = project;
    selectedWing.value = null;
    wings.clear();
    wingIdByName.clear();
    selectedFloor.value = null;
    floors.clear();
    floorIdByName.clear();
    observationTemplateId = null;
    observationTemplateHeaderMeta = null;

    final projectId = project?.id?.toString();
    if (projectId != null && projectId.isNotEmpty && projectId != '0') {
      await Future.wait([
        fetchWings(projectId: projectId),
        fetchContractors(projectId: projectId),
        fetchObservationTemplate(projectId: projectId),
      ]);
    }
  }

  Future<void> fetchContractors({String? projectId}) async {
    try {
      final savedProject = await LocalPreference.getSelectedProject();
      final orgId = await _resolveOrgId();
      final projectID = projectId ??
          selectedProject.value?.id?.toString() ??
          savedProject?.projectId?.toString();
      final orgIdStr = orgId?.toString() ?? '';

      if (projectID == null || projectID.isEmpty) return;

      final url =
          "https://konstruct.world/users/contractors/?org_id=$orgIdStr&project_id=$projectID";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];
        if (parsed is List) {
          rawList = parsed;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            rawList = parsed['results'];
          } else if (parsed['data'] is List) {
            rawList = parsed['data'];
          }
        }

        final mapped = <String>[];
        final seen = <String>{};
        contractorIdByName.clear();

        for (final e in rawList) {
          String name = '';
          int? id;
          if (e is Map) {
            name = (e['name'] ??
                    e['contractor_name'] ??
                    e['company_name'] ??
                    e['first_name'] ??
                    e['username'] ??
                    '')
                .toString()
                .trim();
            final rawId = e['id'] ?? e['contractor_id'] ?? e['org_id'];
            if (rawId is int) {
              id = rawId;
            } else if (rawId != null) {
              id = int.tryParse(rawId.toString());
            }
          } else if (e != null) {
            name = e.toString().trim();
          }
          if (name.isNotEmpty && seen.add(name)) {
            mapped.add(name);
            if (id != null && id > 0) {
              contractorIdByName[name] = id;
            }
          }
        }

        mapped.add("Other(Please specify)");
        contractors.value = mapped;
        if (selectedContractor.value != null &&
            !mapped.contains(selectedContractor.value)) {
          selectedContractor.value = null;
        }
      } else {
        showToastDialog(
            msg: "Failed to load contractors: ${response.statusCode}");
      }
    } catch (e) {
      showToastDialog(msg: "Error loading contractors: $e");
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile =
        await _picker.pickImage(source: source, imageQuality: 70);
    if (pickedFile != null) {
      FocusManager.instance.primaryFocus?.unfocus();
      final markedFile = await Get.to<File?>(
        () => MarkImageScreen(imageFile: File(pickedFile.path)),
      );
      if (markedFile != null) {
        photoAttachment.value = markedFile;
      }
    }
  }

  Future<void> editPhotoAttachment() async {
    final currentFile = photoAttachment.value;
    if (currentFile == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final markedFile = await Get.to<File?>(
      () => MarkImageScreen(imageFile: currentFile),
    );
    if (markedFile != null) {
      photoAttachment.value = markedFile;
    }
  }

  void toggleHazard(String hazard) {
    if (selectedHazards.contains(hazard)) {
      selectedHazards.remove(hazard);
    } else {
      selectedHazards.add(hazard);
    }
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

      String caPa = "<b>Corrective Action:</b>\n${correctiveActionCtrl.text}";
      if (preventiveActionCtrl.text.trim().isNotEmpty) {
        caPa +=
            "\n\n<b>Preventive Action:</b>\n${preventiveActionCtrl.text}";
      }

      if (_jwtOrgName.isEmpty || _jwtRole.isEmpty || _jwtOrgId == null) {
        await _loadJwtContext();
      }

      final resolvedOrgId = await _resolveOrgId();
      final savedProject = await LocalPreference.getSelectedProject();
      final projectIdStr = selectedProject.value?.id?.toString() ??
          savedProject?.projectId?.toString() ??
          '';
      final projectNameStr = selectedProject.value?.name ??
          savedProject?.projectName ??
          '';

      if (observationTemplateId == null && projectIdStr.isNotEmpty) {
        await fetchObservationTemplate(projectId: projectIdStr);
      }

      String activeRole = (await LocalPreference.getRole()).trim();
      if (activeRole.isEmpty) {
        final roles = await LocalPreference.getRoleList();
        if (roles != null && roles.isNotEmpty) {
          activeRole = roles.first.trim();
        }
      }
      if (activeRole.isEmpty) {
        activeRole = _jwtRole.isNotEmpty ? _jwtRole : 'CHECKER';
      }

      final now = DateTime.now();
      final dateOfInspection =
          "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}";
      final Map<String, dynamic> reportHeaderMeta = {
        ...?observationTemplateHeaderMeta,
        'project': projectNameStr,
        'date_of_inspection': dateOfInspection,
        'inspection_report_no':
            observationTemplateHeaderMeta?['inspection_report_no'] ?? '',
      };

      final int? towerId = wingIdByName[selectedWing.value!];
      final int? floorId = floorIdByName[selectedFloor.value!];
      final int? contractorId =
          selectedContractor.value == "Other(Please specify)"
              ? null
              : contractorIdByName[selectedContractor.value!];

      final Map<String, dynamic> fields = {
        'active_role': activeRole,
        if (observationTemplateId != null)
          'template': observationTemplateId.toString(),
        if (resolvedOrgId != null && resolvedOrgId > 0)
          'org_id': resolvedOrgId.toString(),
        if (projectIdStr.isNotEmpty) 'project_id': projectIdStr,
        if (_jwtOrgName.isNotEmpty) 'org_name': _jwtOrgName,
        'project_name': projectNameStr,
        'report_header_meta': jsonEncode(reportHeaderMeta),
        'unsafe_act_condition_category': selectedCategory.value!,
        'unsafe_act_condition_description': descriptionCtrl.text,
        if (towerId != null && towerId > 0) 'tower_id': towerId.toString(),
        'tower_name': selectedWing.value!,
        if (floorId != null && floorId > 0) 'floor_id': floorId.toString(),
        'floor_name': selectedFloor.value!,
        'location_extra': flatAreaCtrl.text,
        'location_combined':
            "${selectedWing.value}, ${selectedFloor.value}, ${flatAreaCtrl.text}",
        'hazard_categories': jsonEncode(selectedHazards),
        'risk': selectedRisk.value!,
        'target_date': dateTimeStr,
        'corrective_action': correctiveActionCtrl.text,
        'preventive_action': preventiveActionCtrl.text,
        'ca_pa_combined': caPa,
        'contractor_name': actualContractor,
        'name_of_contractor': actualContractor,
        if (contractorId != null && contractorId > 0)
          'contractor_id': contractorId.toString(),
      };

      List<File> files = [];
      List<String> fileFieldNames = [];

      if (photoAttachment.value != null) {
        files.add(photoAttachment.value!);
        fileFieldNames.add('photograph_of_unsafe_act');
      }

      if (signatureFile != null) {
        files.add(signatureFile);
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
        if (Get.isRegistered<NewSafetyObservationController>()) {
          Get.find<NewSafetyObservationController>()
              .fetchObservations(isRefresh: true);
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
