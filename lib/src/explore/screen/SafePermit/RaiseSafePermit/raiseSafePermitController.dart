import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:konstruct/apiServices/api_services.dart';
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_template_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/contractor_model.dart';
import '../safePermitController.dart';

class RaiseSafePermitController extends GetxController {
  // Maker profile authorization
  var isMaker = false.obs;
  var userRole = ''.obs;
  var isMakerInternal = ''.obs;
  var rawContractorPref = ''.obs;
  var orgName = ''.obs;
  var isRoleLoading = true.obs;

  bool get isInternalMaker =>
      isMaker.value &&
      isMakerInternal.value.trim().toLowerCase() == 'internal';

  bool get isLockedContractor =>
      !isInternalMaker && rawContractorPref.value.trim().isNotEmpty;

  // Templates for Raise Safe Permit dropdown
  var templatesList = <SafetyTemplateModel>[].obs;
  var selectedTemplate = Rxn<SafetyTemplateModel>();
  var isTemplatesLoading = false.obs;
  var templateErrorMessage = ''.obs;

  // Template Detail for Form
  var selectedTemplateDetail = Rxn<SafetyQuestionModel>();
  var isTemplateDetailLoading = false.obs;
  var templateDetailError = ''.obs;

  // Form Profile, Project & Location Fields
  var applicantName = ''.obs;
  var contractorName = ''.obs;
  var projectName = ''.obs;
  var selectedProjectId = 0.obs;

  var reservedPtwNo = ''.obs;
  var reservedPtwId = ''.obs;
  var isReserveNumberLoading = false.obs;

  final typeAndScopeCtrl = TextEditingController();
  final floorCtrl = TextEditingController();
  final areaFlatCtrl = TextEditingController();
  final workmenCountCtrl = TextEditingController();

  // Permit Start & End Time
  var permitStartTime = Rxn<TimeOfDay>();
  var permitEndTime = Rxn<TimeOfDay>();

  String? get formattedStartTime {
    if (permitStartTime.value == null) return null;
    final t = permitStartTime.value!;
    return "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
  }

  String? get formattedEndTime {
    if (permitEndTime.value == null) return null;
    final t = permitEndTime.value!;
    return "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
  }

  String get displayStartTime {
    if (permitStartTime.value == null) return "--:-- --";
    final t = permitStartTime.value!;
    final hour = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? "PM" : "AM";
    return "${hour.toString().padLeft(2, '0')}:$minute $period";
  }

  String get displayEndTime {
    if (permitEndTime.value == null) return "--:-- --";
    final t = permitEndTime.value!;
    final hour = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
    final minute = t.minute.toString().padLeft(2, '0');
    final period = t.hour >= 12 ? "PM" : "AM";
    return "${hour.toString().padLeft(2, '0')}:$minute $period";
  }

  // Contractor Dropdown State
  var contractorList = <ContractorModel>[].obs;
  var isContractorsLoading = false.obs;
  var selectedContractor = 'Internal (Assigned to Internal Team)'.obs;
  final otherContractorCtrl = TextEditingController();

  String get effectiveContractor {
    if (selectedContractor.value == 'Other') {
      return otherContractorCtrl.text.trim().isNotEmpty
          ? otherContractorCtrl.text.trim()
          : 'Other';
    } else if (selectedContractor.value ==
            'Internal (Assigned to Internal Team)' ||
        selectedContractor.value == 'Internal' ||
        selectedContractor.value.isEmpty) {
      return contractorName.value.isNotEmpty
          ? contractorName.value
          : 'Internal';
    } else {
      return selectedContractor.value;
    }
  }

  var selectedWing = 'Select Wing'.obs;
  var wingsList = <String>[
    'Select Wing',
    'Wing A',
    'Wing B',
    'Wing C',
    'Tower 1',
    'Tower 2'
  ].obs;
  var isProjectBuildingLoading = false.obs;

  // PPE Checklist
  final defaultPpeList = [
    'Safety Helmet',
    'Safety Goggles / Face Shield',
    'Ear Plug / Ear Muff',
    'Dust Mask / Canister Mask',
    'Shoulder Pad',
    'Hand Gloves',
    'High Visibility Reflective Jacket',
    'Apron / Boiler Suit',
    'Safety Shoes',
    'Full Body Harness',
    'Fall Arrestor',
  ];
  var selectedPpes = <String, bool>{}.obs;
  var activePpeList = <String>[].obs;

  // Template-configured fields (fields_config) & conditional special_sections
  var configuredExtraFields = <Map<String, dynamic>>[].obs;
  final extraFieldControllers = <String, TextEditingController>{};
  var extraFieldSelectValues = <String, String>{}.obs;
  var extraFieldMultiValues = <String, List<String>>{}.obs;
  var extraFieldBoolValues = <String, bool>{}.obs;
  var configuredLabels = <String, String>{}.obs;
  var configuredRequired = <String, bool>{}.obs;
  var specialSectionSelectValues = <String, String>{}.obs;

  // Questions Responses
  var questionAnswers = <int, String>{}.obs;
  var questionTextAnswers = <int, TextEditingController>{};
  var questionComments = <int, TextEditingController>{};
  var questionPhotos = <int, List<File>>{}.obs;
  var isAllSectionsCollapsed = false.obs;
  var collapsedSections = <String, bool>{}.obs;

  // Special Sections State
  var specialSectionValues = <String, TextEditingController>{};
  var specialSectionToggles = <String, bool>{}.obs;
  var specialSectionRows = <String, List<Map<String, dynamic>>>{}.obs;

  // TBT Attendance State
  var tbtFormatNo = 'ADL-OH&S-F003'.obs;
  var tbtRevisionNo = 'R0'.obs;
  var tbtIssuedDate = '1st September 25'.obs;
  var tbtDateOfTraining = ''.obs;
  final tbtTopicDiscussedCtrl = TextEditingController();
  var tbtAttendanceRows = <Map<String, dynamic>>[].obs;
  var isTbtAttendanceSaved = false.obs;

  // Permit Declaration & Submission State
  var consentAccepted = true.obs;
  var makerSignatureBytes = Rxn<Uint8List>();
  var isSubmitting = false.obs;
  var submitErrorMessage = ''.obs;
  var invalidFieldKey = ''.obs;
  var backendFieldErrors = <String, String>{}.obs;

  void clearValidationError([String? fieldKey]) {
    if (fieldKey == null) {
      invalidFieldKey.value = '';
      backendFieldErrors.clear();
      return;
    }
    if (invalidFieldKey.value == fieldKey) {
      invalidFieldKey.value = '';
    }
    backendFieldErrors.remove(fieldKey);
  }

  /// Check if the currently logged-in user has the Maker profile/role
  Future<bool> checkIsMakerProfile() async {
    try {
      // 1. Check active/selected role in LocalPreference
      final activeRole = (await LocalPreference.getRole()).trim().toUpperCase();
      userRole.value = activeRole;
      if (activeRole.contains("MAKER")) {
        return true;
      }
      // If user has explicitly selected a non-maker role (e.g. CHECKER),
      // respect that role selection
      if (activeRole.isNotEmpty && !activeRole.contains("MAKER")) {
        return false;
      }

      // 2. Check roles list from LocalPreference
      final roleList = await LocalPreference.getRoleList();
      if (roleList != null && roleList.isNotEmpty) {
        if (roleList.any((r) => r.trim().toUpperCase().contains("MAKER"))) {
          if (userRole.value.isEmpty) userRole.value = 'MAKER';
          return true;
        }
        return false;
      }

      // 3. Check selected project roles
      final selectedProj = await LocalPreference.getSelectedProject();
      if (selectedProj != null &&
          selectedProj.roles != null &&
          selectedProj.roles!.isNotEmpty) {
        if (selectedProj.roles!
            .any((r) => r.trim().toUpperCase().contains("MAKER"))) {
          if (userRole.value.isEmpty) userRole.value = 'MAKER';
          return true;
        }
        return false;
      }

      // 4. Check decoded access token
      final token = await ApiServices.accessToken();
      if (token.isNotEmpty) {
        final decoded = JwtDecoder.decode(token);
        final roles = decoded['roles'];
        if (roles is List && roles.isNotEmpty) {
          if (roles.any(
              (r) => r.toString().trim().toUpperCase().contains("MAKER"))) {
            if (userRole.value.isEmpty) userRole.value = 'MAKER';
            return true;
          }
          return false;
        }
      }
    } catch (e) {
      debugPrint(
          "Error checking maker profile in RaiseSafePermitController: $e");
    }
    return false;
  }

  /// Load user details and verify maker profile
  Future<void> initUserAndRole() async {
    try {
      isRoleLoading.value = true;
      isMaker.value = await checkIsMakerProfile();
      isMakerInternal.value =
          (await LocalPreference.getIsMakerInternal()).trim();

      final uName = await LocalPreference.getUserName();
      if (uName.isNotEmpty) {
        applicantName.value = uName;
      } else {
        applicantName.value = 'Permit Maker';
      }

      final cName = (await LocalPreference.getContractorName()).trim();
      rawContractorPref.value = cName;
      if (cName.isNotEmpty) {
        contractorName.value = cName;
      } else {
        contractorName.value = 'Internal';
      }

      try {
        final tok = await ApiServices.accessToken();
        if (tok.isNotEmpty) {
          final decoded = JwtDecoder.decode(tok);
          final resolvedOrgName =
              (decoded['organization_name'] ?? decoded['org_name'] ?? '')
                  .toString()
                  .trim();
          if (resolvedOrgName.isNotEmpty &&
              resolvedOrgName.toLowerCase() != 'null') {
            orgName.value = resolvedOrgName;
          }
          if (isMakerInternal.value.isEmpty && decoded['user_type'] != null) {
            isMakerInternal.value = decoded['user_type'].toString().trim();
          }
          if (rawContractorPref.value.isEmpty &&
              decoded['contractor_name'] != null) {
            final jwtContractor = decoded['contractor_name'].toString().trim();
            if (jwtContractor.isNotEmpty &&
                jwtContractor.toLowerCase() != 'null') {
              rawContractorPref.value = jwtContractor;
              contractorName.value = jwtContractor;
            }
          }
        }
      } catch (_) {}

      if (isLockedContractor) {
        selectedContractor.value = rawContractorPref.value.trim();
      }

      final proj = await LocalPreference.getSelectedProject();
      if (proj?.projectName != null && proj!.projectName!.isNotEmpty) {
        projectName.value = proj.projectName!;
        if (proj.projectId != null) {
          selectedProjectId.value = proj.projectId!;
        }
      }
      debugPrint(
          "RaiseSafePermit User Profile Loaded: User=${applicantName.value}, Role=${userRole.value}, isMaker=${isMaker.value}");
    } catch (e) {
      debugPrint("Error in initUserAndRole: $e");
    } finally {
      isRoleLoading.value = false;
    }
  }

  Position? _cachedPosition;
  DateTime? _cachedPositionTime;

  Future<void> prefetchLocation() async {
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        _cachedPosition = last;
        _cachedPositionTime = DateTime.now();
      }
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse ||
            perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 3),
            ),
          );
          _cachedPosition = pos;
          _cachedPositionTime = DateTime.now();
        }
      }
    } catch (_) {}
  }

  @override
  void onInit() {
    super.onInit();
    typeAndScopeCtrl.addListener(() {
      if (typeAndScopeCtrl.text.trim().isNotEmpty) {
        clearValidationError('type_scope');
      }
    });
    floorCtrl.addListener(() {
      if (floorCtrl.text.trim().isNotEmpty) {
        clearValidationError('floor');
      }
    });
    areaFlatCtrl.addListener(() {
      if (areaFlatCtrl.text.trim().isNotEmpty) {
        clearValidationError('area_flat');
      }
    });
    workmenCountCtrl.addListener(() {
      if ((int.tryParse(workmenCountCtrl.text.trim()) ?? 0) > 0) {
        clearValidationError('workmen_count');
      }
    });
    otherContractorCtrl.addListener(() {
      if (otherContractorCtrl.text.trim().isNotEmpty) {
        clearValidationError('other_contractor');
      }
    });
    initUserAndRole();
    prefetchLocation();
    if (Get.isRegistered<SafePermitController>()) {
      final safePermitCtrl = Get.find<SafePermitController>();
      if (safePermitCtrl.templatesList.isNotEmpty) {
        templatesList.assignAll(safePermitCtrl.templatesList);
        isTemplatesLoading.value = safePermitCtrl.isTemplatesLoading.value;
        templateErrorMessage.value = safePermitCtrl.templateErrorMessage.value;
      }
      if (safePermitCtrl.apiContractorsList.isNotEmpty) {
        contractorList.assignAll(safePermitCtrl.apiContractorsList);
      }
    }
    fetchContractors();
  }

  /// Fetch Contractors from API (e.g. https://konstruct.world/users/contractors/?org_id=201&project_id=174)
  Future<void> fetchContractors() async {
    if (contractorList.isNotEmpty) return;
    try {
      isContractorsLoading.value = true;
      final selectedProject = await LocalPreference.getSelectedProject();
      final orgId = await LocalPreference.getOrg();
      int? projectId = selectedProject?.projectId;
      if (projectId == null || projectId == 0) {
        final accessList = await LocalPreference.getAccessList();
        if (accessList != null && accessList.isNotEmpty) {
          projectId = accessList.first.projectId;
        }
      }
      final orgIdVal = orgId != 0 ? orgId : 201;
      final projIdVal = (projectId != null && projectId != 0) ? projectId : 174;

      final url =
          "${ApplicationUrl.baseUrlUser}contractors/?org_id=$orgIdVal&project_id=$projIdVal";
      debugPrint(
          "Fetching Contractors in RaiseSafePermitController from URL: $url");

      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is List) {
          final list = parsed
              .map(
                  (v) => ContractorModel.fromJson(Map<String, dynamic>.from(v)))
              .toList();
          contractorList.assignAll(list);
          debugPrint(
              "Loaded ${list.length} contractors in RaiseSafePermitController");
        }
      }
    } catch (e) {
      debugPrint("Error fetching contractors in RaiseSafePermitController: $e");
    } finally {
      isContractorsLoading.value = false;
    }
  }

  @override
  void onClose() {
    typeAndScopeCtrl.dispose();
    floorCtrl.dispose();
    areaFlatCtrl.dispose();
    workmenCountCtrl.dispose();
    otherContractorCtrl.dispose();
    tbtTopicDiscussedCtrl.dispose();
    for (var ctrl in questionComments.values) {
      ctrl.dispose();
    }
    for (var ctrl in specialSectionValues.values) {
      ctrl.dispose();
    }
    permitStartTime.value = null;
    permitEndTime.value = null;
    super.onClose();
  }

  /// Fetch Project Buildings by Project ID for Work Location dropdown
  Future<void> fetchProjectBuildings({int? projectId}) async {
    if (isProjectBuildingLoading.value) return;
    try {
      isProjectBuildingLoading.value = true;

      int targetProjectId = projectId ?? selectedProjectId.value;
      if (targetProjectId == 0) {
        final selectedProject = await LocalPreference.getSelectedProject();
        if (selectedProject != null && selectedProject.projectId != null) {
          targetProjectId = selectedProject.projectId!;
        } else {
          final accessList = await LocalPreference.getAccessList();
          if (accessList != null &&
              accessList.isNotEmpty &&
              accessList.first.projectId != null) {
            targetProjectId = accessList.first.projectId!;
          }
        }
      }

      if (targetProjectId == 0) {
        targetProjectId = 174;
      }
      selectedProjectId.value = targetProjectId;

      final url =
          "${ApplicationUrl.baseUrl}projects/projects/$targetProjectId/";
      debugPrint("Fetching Project Details/Buildings from URL: $url");

      final response = await getHttp(url);
      debugPrint("Project Details API Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic> && parsed['buildings'] is List) {
          final buildings = parsed['buildings'] as List;
          final List<String> loadedWings = ['Select Wing'];
          for (final b in buildings) {
            if (b is Map && b['name'] != null) {
              final bName = b['name'].toString().trim();
              if (bName.isNotEmpty && !loadedWings.contains(bName)) {
                loadedWings.add(bName);
              }
            }
          }
          if (loadedWings.length > 1) {
            wingsList.value = loadedWings;
            if (!wingsList.contains(selectedWing.value)) {
              selectedWing.value = wingsList.first;
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error fetching project buildings: $e");
    } finally {
      isProjectBuildingLoading.value = false;
    }
  }

  /// Fetch Reserved PTW Number via POST API with organization_id, project_id, and template_id
  Future<void> fetchReserveNumber({int? templateId}) async {
    if (isReserveNumberLoading.value) return;
    try {
      isReserveNumberLoading.value = true;

      // Determine Project ID
      int targetProjectId = selectedProjectId.value;
      if (targetProjectId == 0) {
        final selectedProject = await LocalPreference.getSelectedProject();
        if (selectedProject != null && selectedProject.projectId != null) {
          targetProjectId = selectedProject.projectId!;
        } else {
          final accessList = await LocalPreference.getAccessList();
          if (accessList != null &&
              accessList.isNotEmpty &&
              accessList.first.projectId != null) {
            targetProjectId = accessList.first.projectId!;
          }
        }
      }
      if (targetProjectId == 0) targetProjectId = 174;
      selectedProjectId.value = targetProjectId;

      // Determine Organization ID
      int orgId = await LocalPreference.getOrg();
      if (orgId == 0) orgId = 201;

      // Determine Template ID
      final dynamic effectiveTemplateId = templateId ??
          selectedTemplate.value?.id ??
          selectedTemplateDetail.value?.id;

      final Map<String, dynamic> payload = {
        "organization_id": orgId,
        "project_id": targetProjectId,
        "template_id": effectiveTemplateId?.toString() ?? "",
      };

      final url = "${ApplicationUrl.baseUrlCheckList}permits/reserve-number/";
      debugPrint(
          "Fetching Reserve Number from URL: $url with payload: $payload");

      final response = await postHttpToken(url, jsonEncode(payload));
      debugPrint("Reserve Number POST API Status: ${response.statusCode}");
      debugPrint("Reserve Number POST API Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        if (parsed is Map) {
          final ptw = parsed['ptw_no'] ??
              parsed['ptw_number'] ??
              parsed['reserved_number'] ??
              parsed['number'] ??
              parsed['code'] ??
              parsed['data'];
          if (ptw != null && ptw.toString().trim().isNotEmpty) {
            reservedPtwNo.value = ptw.toString().trim();
          }
          final resId = parsed['id'] ??
              parsed['ptw_number_reservation_id'] ??
              parsed['reservation_id'];
          if (resId != null) {
            reservedPtwId.value = resId.toString().trim();
          }
        } else if (parsed is String && parsed.trim().isNotEmpty) {
          reservedPtwNo.value = parsed.trim();
        }
      }

      if (reservedPtwNo.value.isEmpty) {
        reservedPtwNo.value = 'ADL-AN-PTW-BW-37';
      }
    } catch (e) {
      debugPrint("Error fetching reserve number: $e");
      if (reservedPtwNo.value.isEmpty) {
        reservedPtwNo.value = 'ADL-AN-PTW-BW-37';
      }
    } finally {
      isReserveNumberLoading.value = false;
    }
  }

  /// Fetch Templates for Raise Safe Permit dropdown
  Future<void> fetchTemplates() async {
    try {
      isTemplatesLoading.value = true;
      templateErrorMessage.value = '';

      final url = "${ApplicationUrl.baseUrlCheckList}templates/";
      debugPrint("Fetching templates from URL: $url");

      final response = await getHttp(url);
      debugPrint("Templates API Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];

        if (parsed is List) {
          rawList = parsed;
        } else if (parsed is Map &&
            parsed.containsKey('results') &&
            parsed['results'] is List) {
          rawList = parsed['results'];
        } else if (parsed is Map &&
            parsed.containsKey('data') &&
            parsed['data'] is List) {
          rawList = parsed['data'];
        }

        final List<SafetyTemplateModel> list = [];
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            list.add(SafetyTemplateModel.fromJson(item));
          }
        }
        templatesList.value = list;
      } else {
        templateErrorMessage.value = 'Failed to load permit templates.';
      }
    } catch (e) {
      debugPrint("Error fetching templates: $e");
      templateErrorMessage.value = 'Failed to load permit templates: $e';
    } finally {
      isTemplatesLoading.value = false;
    }
  }

  /// Fetch Template Details and Questions by Template ID
  Future<void> fetchTemplateDetail(int templateId) async {
    try {
      isTemplateDetailLoading.value = true;
      templateDetailError.value = '';
      selectedTemplateDetail.value = null;

      final user = await LocalPreference.getUserName();
      if (user.isNotEmpty) {
        applicantName.value = user;
      } else {
        applicantName.value = 'Safety.Maker';
      }
      final cName = await LocalPreference.getContractorName();
      if (cName.isNotEmpty) {
        contractorName.value = cName;
      } else {
        contractorName.value = 'Internal';
      }
      final proj = await LocalPreference.getSelectedProject();
      if (proj != null &&
          proj.projectName != null &&
          proj.projectName!.isNotEmpty) {
        projectName.value = proj.projectName!;
      } else {
        projectName.value = 'Project A';
      }

      selectedPpes.clear();
      activePpeList.assignAll(defaultPpeList);
      for (final ppe in defaultPpeList) {
        selectedPpes[ppe] = false;
      }

      SafetyQuestionModel? detail;
      List<Questions> loadedQuestions = [];

      final url = "${ApplicationUrl.baseUrlCheckList}templates/$templateId/";
      debugPrint("Fetching template detail from URL: $url");

      try {
        final response = await getHttp(url);
        debugPrint("Template Detail API Status: ${response.statusCode}");

        if (response.statusCode == 200) {
          final parsed = jsonDecode(response.body);
          if (parsed is Map) {
            final map = Map<String, dynamic>.from(parsed);
            detail = SafetyQuestionModel.fromJson(map);
            if (detail.questions != null && detail.questions!.isNotEmpty) {
              loadedQuestions = detail.questions!;
            }
          }
        }
      } catch (e) {
        debugPrint("Error fetching template detail: $e");
      }

      detail ??= SafetyQuestionModel(
        id: templateId,
        title: selectedTemplate.value?.name ?? selectedTemplate.value?.title,
        description: selectedTemplate.value?.description,
        questions: loadedQuestions,
      );

      if ((detail.description == null || detail.description!.trim().isEmpty) &&
          selectedTemplate.value?.description != null &&
          selectedTemplate.value!.description!.trim().isNotEmpty) {
        detail.description = selectedTemplate.value!.description;
      }

      selectedTemplateDetail.value = detail;

      final oldControllers = <TextEditingController>[
        ...questionTextAnswers.values,
        ...questionComments.values,
        ...specialSectionValues.values,
      ];
      questionAnswers.clear();
      questionTextAnswers.clear();
      questionComments.clear();
      questionPhotos.clear();
      specialSectionValues.clear();
      specialSectionToggles.clear();
      specialSectionRows.clear();
      specialSectionSelectValues.clear();
      tbtAttendanceRows.clear();
      isTbtAttendanceSaved.value = false;
      tbtTopicDiscussedCtrl.clear();
      _initConfiguredTemplateFields(detail);
      if (oldControllers.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 350), () {
          for (final c in oldControllers) {
            c.dispose();
          }
        });
      }

      for (int i = 0; i < loadedQuestions.length; i++) {
        final q = loadedQuestions[i];
        final qId = q.id ?? (i + 1);
        questionTextAnswers[qId] = TextEditingController();
        questionComments[qId] = TextEditingController();
        questionPhotos[qId] = [];
      }

      // Fetch reserve number with selected template ID and fetch buildings
      fetchReserveNumber(templateId: templateId);
      fetchProjectBuildings();
    } catch (e, stackTrace) {
      debugPrint("Error in fetchTemplateDetail: $e");
      debugPrint("StackTrace: $stackTrace");
      templateDetailError.value = 'Error loading template: $e';
    } finally {
      isTemplateDetailLoading.value = false;
    }
  }

  void _initConfiguredTemplateFields(SafetyQuestionModel detail) {
    final oldExtraControllers = List<TextEditingController>.from(
      extraFieldControllers.values,
    );
    configuredExtraFields.clear();
    extraFieldControllers.clear();
    if (oldExtraControllers.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 350), () {
        for (final c in oldExtraControllers) {
          c.dispose();
        }
      });
    }
    extraFieldSelectValues.clear();
    extraFieldMultiValues.clear();
    extraFieldBoolValues.clear();
    configuredLabels.clear();
    configuredRequired.clear();
    backendFieldErrors.clear();

    const builtInFieldKeys = {
      'permit_applicant',
      'contractor_name',
      'contractor_selection',
      'scope_of_work',
      'location',
      'workmen_count',
      'provided_ppes',
      'start_time',
      'end_time',
    };

    final rawFieldsConfig = detail.rawJson?['fields_config'] ??
        selectedTemplate.value?.rawJson?['fields_config'];

    if (rawFieldsConfig is List && rawFieldsConfig.isNotEmpty) {
      final List<Map<String, dynamic>> sortedConfigs = [];
      for (final item in rawFieldsConfig) {
        if (item is Map) {
          sortedConfigs.add(Map<String, dynamic>.from(item));
        }
      }
      sortedConfigs.sort((a, b) {
        final sa = int.tryParse((a['sort_order'] ?? 0).toString()) ?? 0;
        final sb = int.tryParse((b['sort_order'] ?? 0).toString()) ?? 0;
        return sa.compareTo(sb);
      });

      for (final item in sortedConfigs) {
        final def = item['field_definition'] is Map
            ? Map<String, dynamic>.from(item['field_definition'] as Map)
            : item;
        final String key = (def['key'] ?? item['key'] ?? '').toString().trim();
        if (key.isEmpty) continue;

        final bool isActive = def['is_active'] != false;
        if (!isActive) continue;

        final String sourceType =
            (item['source_type'] ?? def['source_type'] ?? 'maker_input')
                .toString()
                .trim()
                .toLowerCase();
        final String label =
            (def['label'] ?? item['label'] ?? key).toString().trim();
        final String fieldType =
            (def['field_type'] ?? item['field_type'] ?? 'text')
                .toString()
                .trim()
                .toLowerCase();
        final bool isRequired = (item['required_override'] ??
                def['required_default'] ??
                item['required'] ??
                false) ==
            true;
        final rules = def['validation_rules'] is Map
            ? Map<String, dynamic>.from(def['validation_rules'] as Map)
            : (item['validation_rules'] is Map
                ? Map<String, dynamic>.from(item['validation_rules'] as Map)
                : <String, dynamic>{});

        configuredLabels[key] = label;
        configuredRequired[key] = isRequired;

        // Apply configured PPE choices if present on template
        if (key == 'provided_ppes') {
          final rawChoices = rules['choices'] ??
              rules['options'] ??
              def['options'] ??
              item['options'];
          if (rawChoices is List && rawChoices.isNotEmpty) {
            final parsedPpes = rawChoices
                .map((e) => e is Map
                    ? (e['label'] ?? e['value'] ?? e['name'] ?? '')
                        .toString()
                        .trim()
                    : e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList();
            if (parsedPpes.isNotEmpty) {
              activePpeList.assignAll(parsedPpes);
              selectedPpes.clear();
              for (final p in parsedPpes) {
                selectedPpes[p] = false;
              }
            }
          }
          continue;
        }

        if (builtInFieldKeys.contains(key)) {
          continue;
        }

        // Only render maker inputs (or unspecified source_type) on Create Permit form
        if (sourceType.isNotEmpty &&
            sourceType != 'maker_input' &&
            sourceType != 'maker') {
          continue;
        }

        final dynamic rawDefault =
            def['default_value'] ?? item['default_value'];
        final String defaultStr = (rawDefault != null &&
                rawDefault.toString().toLowerCase() != 'null')
            ? rawDefault.toString()
            : '';

        final rawOptions = rules['choices'] ??
            rules['options'] ??
            def['options'] ??
            item['options'];
        final List<Map<String, String>> optionsList = [];
        if (rawOptions is List) {
          for (final opt in rawOptions) {
            if (opt is Map) {
              final val =
                  (opt['value'] ?? opt['label'] ?? '').toString().trim();
              final lbl =
                  (opt['label'] ?? opt['value'] ?? '').toString().trim();
              if (val.isNotEmpty) {
                optionsList
                    .add({'value': val, 'label': lbl.isEmpty ? val : lbl});
              }
            } else if (opt != null) {
              final s = opt.toString().trim();
              if (s.isNotEmpty) optionsList.add({'value': s, 'label': s});
            }
          }
        }

        configuredExtraFields.add({
          'key': key,
          'label': label,
          'field_type': fieldType,
          'required': isRequired,
          'placeholder':
              (def['help_text'] ?? item['placeholder'] ?? '').toString().trim(),
          'default_value': defaultStr,
          'options': optionsList,
        });

        extraFieldControllers[key] = TextEditingController(text: defaultStr);
        if (fieldType == 'boolean' || fieldType == 'checkbox') {
          extraFieldBoolValues[key] =
              defaultStr.toLowerCase() == 'true' || defaultStr == '1';
        } else if (fieldType == 'multi_select') {
          extraFieldMultiValues[key] = <String>[];
        } else if ((fieldType == 'select' || fieldType == 'dropdown') &&
            defaultStr.isNotEmpty) {
          extraFieldSelectValues[key] = defaultStr;
        }
      }
    }

    // Fallback: also inspect ppe_config choices if provided_ppes didn't supply them
    final ppeCfg = detail.rawJson?['ppe_config'];
    if (ppeCfg is Map) {
      final rawChoices = ppeCfg['choices'] ?? ppeCfg['ppes'] ?? ppeCfg['items'];
      if (rawChoices is List && rawChoices.isNotEmpty) {
        final parsedPpes = rawChoices
            .map((e) => e is Map
                ? (e['label'] ?? e['value'] ?? e['name'] ?? '')
                    .toString()
                    .trim()
                : e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (parsedPpes.isNotEmpty) {
          activePpeList.assignAll(parsedPpes);
          selectedPpes.clear();
          for (final p in parsedPpes) {
            selectedPpes[p] = false;
          }
        }
      }
    }

    // Initialize conditional special_sections defaults cleanly
    final specialSecs = detail.specialSections ?? <SpecialSection>[];
    for (int secIdx = 0; secIdx < specialSecs.length; secIdx++) {
      final sec = specialSecs[secIdx];
      final raw = sec.rawJson;
      if (raw == null) continue;
      final bool isConditionalGroup =
          (sec.sectionType == 'conditional_group') ||
              (raw['type'] == 'conditional_group') ||
              (raw['condition_field'] != null);
      if (!isConditionalGroup) continue;

      final String secKey = (sec.key != null && sec.key!.trim().isNotEmpty)
          ? sec.key!.trim()
          : 'spec_sec_${sec.id ?? secIdx}';
      final condField = raw['condition_field'] is Map
          ? Map<String, dynamic>.from(raw['condition_field'] as Map)
          : <String, dynamic>{};
      final String condKey =
          (condField['key'] ?? 'isolation_required').toString();
      final String fullCondKey = '${secKey}_$condKey';
      specialSectionValues[fullCondKey] = TextEditingController(text: 'no');
      specialSectionToggles[fullCondKey] = false;
    }
  }

  void initTbtAttendance(
      {SafetyQuestionModel? detail, SafetyTemplateModel? template}) {
    final now = DateTime.now();
    // Backend expects DD/MM/YYYY (e.g. 23/12/2026)
    tbtDateOfTraining.value =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    tbtFormatNo.value = 'ADL-OH&S-F003';
    tbtRevisionNo.value = 'R0';
    tbtIssuedDate.value = '1st September 25';

    if (tbtTopicDiscussedCtrl.text.trim().isEmpty) {
      tbtTopicDiscussedCtrl.text =
          template?.name ?? detail?.title ?? 'Height Safety';
    }

    if (tbtAttendanceRows.isEmpty) {
      tbtAttendanceRows.add({
        'name': '',
        'contractor': effectiveContractor,
        'designation': 'Workman',
        'has_signature': false,
        'signature_bytes': null,
      });
    } else {
      for (final r in tbtAttendanceRows) {
        if (r['contractor'] == null ||
            r['contractor'].toString().trim().isEmpty) {
          r['contractor'] = effectiveContractor;
        }
      }
    }
  }

  /// Compress image bytes safely to reduce payload size
  Future<Uint8List> compressImageBytes(Uint8List bytes) async {
    try {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 500,
        minHeight: 250,
        quality: 75,
        format: CompressFormat.png,
      );
      if (compressed.isNotEmpty) {
        return compressed;
      }
      return bytes;
    } catch (e) {
      debugPrint("Image compression fallback: $e");
      return bytes;
    }
  }

  /// Validate form inputs and submit Safe Permit (Draft or Submit Now)
  BuildContext? _activeSubmitContext;

  Future<bool> submitSafePermit({
    required BuildContext context,
    bool isDraft = false,
  }) async {
    if (isSubmitting.value) return false;
    invalidFieldKey.value = '';
    submitErrorMessage.value = '';
    backendFieldErrors.clear();
    _activeSubmitContext = context;

    // Strict Maker profile authorization check
    final canRaise = await checkIsMakerProfile();
    if (!canRaise) {
      _showErrorSnackbar(
        'Access Restricted: Permit to Work can only be raised by an active Maker profile.',
        title: 'Access Restricted',
        context: context.mounted ? context : null,
      );
      return false;
    }

    final template = selectedTemplate.value;
    final detail = selectedTemplateDetail.value;
    final templateId = template?.id ?? detail?.id ?? 0;

    if (templateId == 0) {
      return _failValidation(
        'template',
        'Please select a permit type to proceed.',
      );
    }

    if (!isDraft) {
      if (typeAndScopeCtrl.text.trim().isEmpty) {
        return _failValidation(
          'type_scope',
          'Please enter the Type & Scope of Work.',
        );
      }

      // Validate template-configured extra fields (e.g. equipment_machineries)
      for (final field in configuredExtraFields) {
        if (field['required'] != true) continue;
        final key = field['key'].toString();
        final label = field['label'].toString();
        final fType = field['field_type'].toString();
        if (fType == 'multi_select') {
          if ((extraFieldMultiValues[key] ?? []).isEmpty) {
            return _failValidation(
              'extra_field_$key',
              'Please select $label.',
            );
          }
        } else if (fType == 'select' || fType == 'dropdown') {
          final v = (extraFieldSelectValues[key] ??
                  extraFieldControllers[key]?.text ??
                  '')
              .trim();
          if (v.isEmpty) {
            return _failValidation(
              'extra_field_$key',
              'Please select $label.',
            );
          }
        } else if (fType != 'boolean' && fType != 'checkbox') {
          final v = (extraFieldControllers[key]?.text ?? '').trim();
          if (v.isEmpty) {
            return _failValidation(
              'extra_field_$key',
              'Please enter $label.',
            );
          }
        }
      }

      if (selectedWing.value == 'Select Wing' ||
          selectedWing.value.trim().isEmpty ||
          selectedWing.value == 'No buildings available') {
        return _failValidation(
          'wing',
          'Please select a work location Wing.',
        );
      }

      if (floorCtrl.text.trim().isEmpty) {
        return _failValidation(
          'floor',
          'Please enter the work Floor.',
        );
      }

      if (areaFlatCtrl.text.trim().isEmpty) {
        return _failValidation(
          'area_flat',
          'Please enter the Area / Flat.',
        );
      }

      final workmenRaw = workmenCountCtrl.text.trim();
      if (workmenRaw.isEmpty) {
        return _failValidation(
          'workmen_count',
          'Please enter the Workmen Count.',
        );
      }
      if ((int.tryParse(workmenRaw) ?? 0) <= 0) {
        return _failValidation(
          'workmen_count',
          'Please enter a valid Workmen Count (at least 1).',
        );
      }

      if (!isLockedContractor && selectedContractor.value.trim().isEmpty) {
        return _failValidation(
          'contractor',
          'Please select a Contractor.',
        );
      }

      if (!isLockedContractor &&
          selectedContractor.value == 'Other' &&
          otherContractorCtrl.text.trim().isEmpty) {
        return _failValidation(
          'other_contractor',
          'Please enter the Contractor Name.',
        );
      }

      if (permitStartTime.value == null) {
        return _failValidation(
          'start_time',
          'Please select Permit Start Time.',
        );
      }

      if (permitEndTime.value == null) {
        return _failValidation(
          'end_time',
          'Please select Permit End Time.',
        );
      }

      final bool ppesRequired = configuredRequired['provided_ppes'] ?? true;
      final hasPpe = selectedPpes.values.any((v) => v == true);
      if (ppesRequired && !hasPpe) {
        return _failValidation(
          'ppes',
          'Please select at least one required PPE.',
        );
      }

      // Validate active conditional special sections (e.g. isolation_list)
      final specialSecsForValidation =
          detail?.specialSections ?? <SpecialSection>[];
      for (int secIdx = 0; secIdx < specialSecsForValidation.length; secIdx++) {
        final sec = specialSecsForValidation[secIdx];
        final raw = sec.rawJson;
        if (raw == null) continue;
        final bool isConditionalGroup =
            (sec.sectionType == 'conditional_group') ||
                (raw['type'] == 'conditional_group') ||
                (raw['condition_field'] != null);
        if (!isConditionalGroup) continue;

        final String secKey = (sec.key != null && sec.key!.trim().isNotEmpty)
            ? sec.key!.trim()
            : 'spec_sec_${sec.id ?? secIdx}';
        final condField = raw['condition_field'] is Map
            ? Map<String, dynamic>.from(raw['condition_field'] as Map)
            : <String, dynamic>{};
        final String condKey =
            (condField['key'] ?? 'isolation_required').toString();
        final String fullCondKey = '${secKey}_$condKey';
        final showWhen = raw['show_when'] is Map
            ? Map<String, dynamic>.from(raw['show_when'] as Map)
            : <String, dynamic>{};
        final String showWhenVal =
            (showWhen['value'] ?? 'yes').toString().toLowerCase().trim();
        final bool isYes = specialSectionToggles[fullCondKey] ??
            (specialSectionValues[fullCondKey]?.text.toLowerCase().trim() ==
                'yes');
        final String currentCondVal = isYes ? 'yes' : 'no';
        if (currentCondVal != showWhenVal) continue;

        final fieldsList = (raw['fields'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        for (final field in fieldsList) {
          if (field['required'] != true) continue;
          final fShowWhen = field['show_when'] is Map
              ? Map<String, dynamic>.from(field['show_when'] as Map)
              : null;
          if (fShowWhen != null) {
            final targetField = fShowWhen['field']?.toString() ?? '';
            final targetVal =
                (fShowWhen['value'] ?? '').toString().toLowerCase().trim();
            final actualVal =
                (specialSectionSelectValues['${secKey}_$targetField'] ??
                        specialSectionValues['${secKey}_$targetField']?.text ??
                        '')
                    .toLowerCase()
                    .trim();
            if (actualVal != targetVal) continue;
          }
          final fKey = field['key']?.toString() ?? '';
          if (fKey.isEmpty) continue;
          final rawLbl = (field['label'] ?? fKey).toString().trim();
          final cleanLbl = rawLbl.endsWith('*')
              ? rawLbl.substring(0, rawLbl.length - 1).trim()
              : rawLbl;
          final val = (specialSectionSelectValues['${secKey}_$fKey'] ??
                  specialSectionValues['${secKey}_$fKey']?.text ??
                  '')
              .trim();
          if (val.isEmpty) {
            return _failValidation(
              'special_${secKey}_$fKey',
              'Please provide $cleanLbl.',
            );
          }
        }
      }

      final orderedQuestions = _getQuestionsInDisplayOrder(detail);
      for (int i = 0; i < orderedQuestions.length; i++) {
        final entry = orderedQuestions[i];
        final q = entry.question;
        final qId = q.id ?? entry.displayNum;
        final bool isRequired = q.isRequired ?? q.required ?? true;
        final String qInputType = (q.rawJson?['input_type'] ??
                q.inputType ??
                q.type ??
                'single_choice')
            .toString()
            .trim()
            .toLowerCase();
        final bool isTextQuestion =
            qInputType == 'text' || qInputType == 'textarea';
        final String ans =
            (questionAnswers[qId] ?? questionTextAnswers[qId]?.text ?? '')
                .trim();
        if (isRequired && ans.isEmpty) {
          final qText = q.text ?? q.question ?? 'Checklist Point';
          return _failValidation(
            'question_$qId',
            isTextQuestion
                ? 'Please enter an answer for Question #${entry.displayNum} ("$qText").'
                : 'Please select an answer for Question #${entry.displayNum} ("$qText").',
          );
        }
      }

      if (!consentAccepted.value) {
        return _failValidation(
          'consent',
          'Please accept and confirm the safety declaration checkbox.',
        );
      }

      if (makerSignatureBytes.value == null ||
          makerSignatureBytes.value!.isEmpty) {
        return _failValidation(
          'signature',
          'Please provide the Applicant / Maker signature.',
        );
      }
    }

    try {
      isSubmitting.value = true;
      submitErrorMessage.value = '';

      final token = await ApiServices.accessToken();
      int orgId = await LocalPreference.getOrg();
      if (orgId == 0) orgId = 201;

      int targetProjectId = selectedProjectId.value;
      if (targetProjectId == 0) {
        final selectedProject = await LocalPreference.getSelectedProject();
        if (selectedProject != null && selectedProject.projectId != null) {
          targetProjectId = selectedProject.projectId!;
        } else {
          final accessList = await LocalPreference.getAccessList();
          if (accessList != null &&
              accessList.isNotEmpty &&
              accessList.first.projectId != null) {
            targetProjectId = accessList.first.projectId!;
          }
        }
      }
      if (targetProjectId == 0) targetProjectId = 174;

      // ─── 1. Build form_data JSON ──────────────────────────────────
      final List<String> ppes = selectedPpes.entries
          .where((e) => e.value == true)
          .map((e) => e.key)
          .toList();

      final Map<String, dynamic> locationMap = {
        "wing": selectedWing.value == 'Select Wing' ? '' : selectedWing.value,
        "floor": floorCtrl.text.trim(),
        "flat": areaFlatCtrl.text.trim(),
      };

      final bool templateHasContractorSelection =
          configuredLabels.containsKey('contractor_selection');
      final String contractorSelection;
      final String effectiveContractor;

      if (isLockedContractor) {
        effectiveContractor = rawContractorPref.value.trim();
        contractorSelection = effectiveContractor;
      } else if (selectedContractor.value == 'Other') {
        contractorSelection = otherContractorCtrl.text.trim().isNotEmpty
            ? otherContractorCtrl.text.trim()
            : 'Other';
        effectiveContractor = contractorSelection;
      } else if (selectedContractor.value ==
              'Internal (Assigned to Internal Team)' ||
          selectedContractor.value == 'Internal' ||
          selectedContractor.value.isEmpty) {
        final String fallbackInternalName =
            (contractorName.value.trim().isNotEmpty &&
                    contractorName.value.trim() != 'Internal')
                ? contractorName.value.trim()
                : (orgName.value.trim().isNotEmpty
                    ? orgName.value.trim()
                    : 'Internal');
        contractorSelection = fallbackInternalName;
        effectiveContractor = fallbackInternalName;
      } else {
        contractorSelection = selectedContractor.value.trim();
        effectiveContractor = selectedContractor.value.trim();
      }

      final Map<String, dynamic> formData = {
        "permit_applicant": applicantName.value,
        "contractor_name": effectiveContractor,
        "location": locationMap,
        "scope_of_work": typeAndScopeCtrl.text.trim(),
        "workmen_count": int.tryParse(workmenCountCtrl.text.trim()) ?? 1,
        "provided_ppes": ppes,
        if (!isLockedContractor && templateHasContractorSelection)
          "contractor_selection": contractorSelection,
        if (formattedStartTime != null) "start_time": formattedStartTime!,
        if (formattedEndTime != null) "end_time": formattedEndTime!,
      };

      // Include template-configured extra fields (e.g., equipment_machineries)
      for (final field in configuredExtraFields) {
        final key = field['key'].toString();
        final fType = field['field_type'].toString();
        if (fType == 'boolean' || fType == 'checkbox') {
          formData[key] = extraFieldBoolValues[key] ?? false;
        } else if (fType == 'multi_select') {
          formData[key] =
              List<String>.from(extraFieldMultiValues[key] ?? const []);
        } else if (fType == 'select' || fType == 'dropdown') {
          final v = (extraFieldSelectValues[key] ??
                  extraFieldControllers[key]?.text ??
                  '')
              .trim();
          if (v.isNotEmpty) formData[key] = v;
        } else if (fType == 'number' ||
            fType == 'integer' ||
            fType == 'decimal') {
          final rawNum = (extraFieldControllers[key]?.text ?? '').trim();
          if (rawNum.isNotEmpty) {
            formData[key] = num.tryParse(rawNum) ?? rawNum;
          }
        } else {
          final v = (extraFieldControllers[key]?.text ?? '').trim();
          if (v.isNotEmpty) formData[key] = v;
        }
      }

      // Handle Gas test rows if present
      final gasRowsData = <String, dynamic>{};
      const standardGasKeys = [
        'explosivity',
        'carbon_monoxide',
        'oxygen',
        'carbon_dioxide',
        'h2s',
        'temperature',
      ];

      for (int i = 0; i < standardGasKeys.length; i++) {
        final gasKey = standardGasKeys[i];
        String readingText = '';
        String remarkText = '';

        for (final entry in specialSectionValues.entries) {
          final k = entry.key;
          if (k.endsWith('_gas_${i}_reading') ||
              k == 'gas_${i}_reading' ||
              k == 'gas_testing_gas_${i}_reading' ||
              k == 'gas_test_gas_${i}_reading') {
            final val = entry.value.text.trim();
            if (val.isNotEmpty) readingText = val;
          }
          if (k.endsWith('_gas_${i}_remark') ||
              k == 'gas_${i}_remark' ||
              k == 'gas_testing_gas_${i}_remark' ||
              k == 'gas_test_gas_${i}_remark') {
            final val = entry.value.text.trim();
            if (val.isNotEmpty) remarkText = val;
          }
        }

        if (readingText.isNotEmpty || remarkText.isNotEmpty) {
          final num? readingNum = num.tryParse(readingText);
          gasRowsData[gasKey] = {
            "reading": readingNum ?? (readingText.isNotEmpty ? readingText : 0),
            if (remarkText.isNotEmpty) "remark": remarkText,
            "enabled": true,
            "disabled": false,
          };
        }
      }

      if (gasRowsData.isNotEmpty) {
        formData["gas_test"] = {"rows": gasRowsData};
      }

      // Handle Conditional Group special sections dynamically (e.g., isolation_list)
      bool handledConditionalSection = false;
      final specialSecsForPayload =
          detail?.specialSections ?? <SpecialSection>[];
      for (int secIdx = 0; secIdx < specialSecsForPayload.length; secIdx++) {
        final sec = specialSecsForPayload[secIdx];
        final raw = sec.rawJson;
        if (raw == null) continue;
        final bool isConditionalGroup =
            (sec.sectionType == 'conditional_group') ||
                (raw['type'] == 'conditional_group') ||
                (raw['condition_field'] != null);
        if (!isConditionalGroup) continue;

        handledConditionalSection = true;
        final String secKey = (sec.key != null && sec.key!.trim().isNotEmpty)
            ? sec.key!.trim()
            : 'spec_sec_${sec.id ?? secIdx}';
        final String payloadKey =
            (sec.key != null && sec.key!.trim().isNotEmpty)
                ? sec.key!.trim()
                : 'isolation_list';
        final condField = raw['condition_field'] is Map
            ? Map<String, dynamic>.from(raw['condition_field'] as Map)
            : <String, dynamic>{};
        final String condKey =
            (condField['key'] ?? 'isolation_required').toString();
        final String fullCondKey = '${secKey}_$condKey';

        final bool isCondYes = specialSectionToggles[fullCondKey] ??
            (specialSectionValues[fullCondKey]?.text.toLowerCase().trim() ==
                'yes');
        final Map<String, dynamic> sectionPayload = {
          condKey: isCondYes ? "yes" : "no",
        };

        final showWhen = raw['show_when'] is Map
            ? Map<String, dynamic>.from(raw['show_when'] as Map)
            : <String, dynamic>{};
        final String showWhenVal =
            (showWhen['value'] ?? 'yes').toString().toLowerCase().trim();

        if ((isCondYes ? 'yes' : 'no') == showWhenVal) {
          final fieldsList = (raw['fields'] as List? ?? [])
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();

          if (fieldsList.isNotEmpty) {
            for (final field in fieldsList) {
              final fKey = field['key']?.toString() ?? '';
              if (fKey.isEmpty) continue;

              final fShowWhen = field['show_when'] is Map
                  ? Map<String, dynamic>.from(field['show_when'] as Map)
                  : null;
              if (fShowWhen != null) {
                final targetField = fShowWhen['field']?.toString() ?? '';
                final targetValue =
                    (fShowWhen['value'] ?? '').toString().toLowerCase().trim();
                final parentVal =
                    (specialSectionSelectValues['${secKey}_$targetField'] ??
                            specialSectionValues['${secKey}_$targetField']
                                ?.text ??
                            '')
                        .toLowerCase()
                        .trim();
                if (parentVal != targetValue) continue;
              }

              final val = (specialSectionSelectValues['${secKey}_$fKey'] ??
                      specialSectionValues['${secKey}_$fKey']?.text ??
                      '')
                  .trim();
              if (val.isNotEmpty || field['required'] == true) {
                sectionPayload[fKey] = val;
              }
            }
          } else {
            // Legacy fallback
            String comp = '';
            String type = '';
            String status = '';
            for (final entry in specialSectionValues.entries) {
              final k = entry.key;
              if (k.endsWith('_component') ||
                  k.endsWith('component_to_be_isolated')) {
                comp = entry.value.text.trim();
              } else if (k.endsWith('_type') ||
                  k.endsWith('type_of_isolation')) {
                type = entry.value.text.trim();
              } else if (k.endsWith('_status') ||
                  k.endsWith('status_of_isolation')) {
                status = entry.value.text.trim();
              }
            }
            sectionPayload["component_to_be_isolated"] = comp;
            sectionPayload["type_of_isolation"] = type;
            sectionPayload["status_of_isolation"] = status;
          }
        }

        formData[payloadKey] = sectionPayload;
      }

      if (!handledConditionalSection) {
        bool? isIsolationYes;
        for (final entry in specialSectionToggles.entries) {
          if (entry.key.contains('isolation_required')) {
            isIsolationYes = entry.value;
            break;
          }
        }
        if (isIsolationYes == null) {
          for (final entry in specialSectionValues.entries) {
            if (entry.key.contains('isolation_required')) {
              isIsolationYes = entry.value.text.trim().toLowerCase() == 'yes';
              break;
            }
          }
        }
        if (isIsolationYes != null) {
          String comp = '';
          String type = '';
          String status = '';
          for (final entry in specialSectionValues.entries) {
            final k = entry.key;
            if (k.endsWith('_component') ||
                k.endsWith('component_to_be_isolated')) {
              comp = entry.value.text.trim();
            } else if (k.endsWith('_type') || k.endsWith('type_of_isolation')) {
              type = entry.value.text.trim();
            } else if (k.endsWith('_status') ||
                k.endsWith('status_of_isolation')) {
              status = entry.value.text.trim();
            }
          }
          formData["isolation_list"] = {
            "isolation_required": isIsolationYes ? "yes" : "no",
            "component_to_be_isolated": comp,
            "type_of_isolation": type,
            "status_of_isolation": status,
          };
        }
      }

      // ─── 2. Build checklist_response JSON ────────────────────────
      final questions = detail?.questions ?? [];
      final List<Map<String, dynamic>> checklistResponse = [];
      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        final qId = q.id ?? (i + 1);
        final answer =
            (questionAnswers[qId] ?? questionTextAnswers[qId]?.text ?? '')
                .trim();
        final remark = questionComments[qId]?.text.trim() ?? '';
        checklistResponse.add({
          "question_id": qId,
          "answer": answer,
          "remarks": remark,
        });
      }

      // â”€â”€â”€ 3. Fetch device coordinates for site geo-fence validation â”€â”€â”€
      Position? devicePos = _cachedPosition;
      final isFresh = _cachedPositionTime != null &&
          DateTime.now().difference(_cachedPositionTime!).inMinutes < 15;
      if (devicePos == null || !isFresh) {
        try {
          devicePos = await Geolocator.getLastKnownPosition();
          if (devicePos == null) {
            bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
            if (serviceEnabled) {
              LocationPermission perm = await Geolocator.checkPermission();
              if (perm == LocationPermission.denied) {
                perm = await Geolocator.requestPermission();
              }
              if (perm == LocationPermission.whileInUse ||
                  perm == LocationPermission.always) {
                devicePos = await Geolocator.getCurrentPosition(
                  locationSettings: const LocationSettings(
                    accuracy: LocationAccuracy.medium,
                    timeLimit: Duration(milliseconds: 1200),
                  ),
                );
              }
            }
          }
        } catch (locErr) {
          debugPrint("Error acquiring location for geo-fence: $locErr");
        }
      }

      // ─── 4. Send Multipart Request for Create Permit ─────────────
      final url = "${ApplicationUrl.baseUrlCheckList}permits/";
      debugPrint("Creating Safe Permit at URL: $url (Draft: $isDraft)");

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      if (devicePos != null) {
        final latStr = devicePos.latitude.toString();
        final lngStr = devicePos.longitude.toString();
        final accStr = devicePos.accuracy.toString();
        request.headers['x-latitude'] = latStr;
        request.headers['x-longitude'] = lngStr;
        request.headers['x-accuracy'] = accStr;
        request.fields['x-latitude'] = latStr;
        request.fields['x-longitude'] = lngStr;
        request.fields['x-accuracy'] = accStr;
      }

      request.fields['template_id'] = templateId.toString();
      request.fields['project_id'] = targetProjectId.toString();
      request.fields['organization_id'] = orgId.toString();
      if (formattedStartTime != null) {
        request.fields['start_time'] = formattedStartTime!;
      }
      if (formattedEndTime != null) {
        request.fields['end_time'] = formattedEndTime!;
      }
      request.fields['submit_now'] = isDraft ? 'false' : 'true';
      request.fields['form_data'] = jsonEncode(formData);
      request.fields['checklist_response'] = jsonEncode(checklistResponse);
      request.fields['ptw_no'] = reservedPtwNo.value.isNotEmpty
          ? reservedPtwNo.value
          : 'ADL-AN-PTW-BW-37';
      request.fields['ptw_number_reservation_id'] =
          reservedPtwId.value.isNotEmpty
              ? reservedPtwId.value
              : templateId.toString();
      request.fields['consent_accepted'] =
          consentAccepted.value ? 'true' : 'false';
      request.fields['compact'] = '1';

      // Attach Maker Signature (fast pass-through for small canvas signatures)
      if (makerSignatureBytes.value != null &&
          makerSignatureBytes.value!.isNotEmpty) {
        final rawSig = makerSignatureBytes.value!;
        final sigBytes = (rawSig.lengthInBytes > 80 * 1024)
            ? await compressImageBytes(rawSig)
            : rawSig;
        request.files.add(http.MultipartFile.fromBytes(
          "maker_signature",
          sigBytes,
          filename:
              "maker_signature_${DateTime.now().millisecondsSinceEpoch}.png",
          contentType: MediaType("image", "png"),
        ));
      }

      // Parallel Compress and add Question photos
      final photoFutures = <Future<http.MultipartFile?>>[];
      for (final entry in questionPhotos.entries) {
        final qId = entry.key;
        final filesList = entry.value;
        for (int fIdx = 0; fIdx < filesList.length; fIdx++) {
          final file = filesList[fIdx];
          photoFutures.add(() async {
            if (await file.exists()) {
              final bytes = await file.readAsBytes();
              final compBytes = (bytes.lengthInBytes > 100 * 1024)
                  ? await compressImageBytes(bytes)
                  : bytes;
              return http.MultipartFile.fromBytes(
                "question_photo_${qId}_$fIdx",
                compBytes,
                filename: "photo_${qId}_$fIdx.png",
                contentType: MediaType("image", "png"),
              );
            }
            return null;
          }());
        }
      }
      if (photoFutures.isNotEmpty) {
        final processed = await Future.wait(photoFutures);
        for (final p in processed) {
          if (p != null) request.files.add(p);
        }
      }

      // Attach inline TBT Attendance (tbt_sheet, tbt_rows, tbt_signature_*) matching web create-permit payload
      final orderedForTbt = _getQuestionsInDisplayOrder(detail);
      final int firstQuestionId =
          (orderedForTbt.isNotEmpty && orderedForTbt.first.question.id != null)
              ? orderedForTbt.first.question.id!
              : ((detail?.questions?.isNotEmpty == true &&
                      detail!.questions!.first.id != null)
                  ? detail.questions!.first.id!
                  : 1);

      final List<Map<String, dynamic>> inlineTbtRows = [];
      final List<Uint8List?> inlineTbtSigs = [];
      for (int i = 0; i < tbtAttendanceRows.length; i++) {
        final row = tbtAttendanceRows[i];
        final personName = ((row['name']?.toString().trim().isNotEmpty == true)
                    ? row['name']
                    : specialSectionValues['tbt_person_${i}_name']?.text)
                ?.toString()
                .trim() ??
            '';
        final contractor = ((row['contractor']?.toString().trim().isNotEmpty ==
                        true)
                    ? row['contractor']
                    : specialSectionValues['tbt_person_${i}_contractor']?.text)
                ?.toString()
                .trim() ??
            effectiveContractor;
        final designation =
            ((row['designation']?.toString().trim().isNotEmpty == true)
                        ? row['designation']
                        : specialSectionValues['tbt_person_${i}_desig']?.text)
                    ?.toString()
                    .trim() ??
                'Workman';
        final Uint8List? sigData = row['signature_bytes'] as Uint8List?;
        final bool hasSig = row['has_signature'] == true &&
            sigData != null &&
            sigData.isNotEmpty;

        if (personName.isEmpty && !hasSig) continue;

        inlineTbtRows.add({
          "question_id": firstQuestionId,
          "person_name":
              personName.isNotEmpty ? personName : 'Workman ${i + 1}',
          "contractor_name":
              contractor.isNotEmpty ? contractor : effectiveContractor,
          "designation": designation.isNotEmpty ? designation : 'Workman',
        });
        inlineTbtSigs.add(hasSig ? sigData : null);
      }

      final bool hasInlineTbt =
          inlineTbtRows.isNotEmpty || isTbtAttendanceSaved.value;
      if (hasInlineTbt && inlineTbtRows.isNotEmpty) {
        final now = DateTime.now();
        final String fallbackDate =
            '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
        final String tbtDate = _normalizeTbtDateDmy(
          tbtDateOfTraining.value.isNotEmpty
              ? tbtDateOfTraining.value
              : fallbackDate,
        );
        final tbtSheetMap = {
          "topic": tbtTopicDiscussedCtrl.text.trim().isNotEmpty
              ? tbtTopicDiscussedCtrl.text.trim()
              : (selectedTemplate.value?.name ?? "Safety Training"),
          "format_no": tbtFormatNo.value.isNotEmpty
              ? tbtFormatNo.value
              : "ADL-OH&S-F003",
          "revision_no":
              tbtRevisionNo.value.isNotEmpty ? tbtRevisionNo.value : "R0",
          "issued_date_text": tbtIssuedDate.value.isNotEmpty
              ? tbtIssuedDate.value
              : "1st September 25",
          "date_of_training": tbtDate,
          "project_name":
              projectName.value.isNotEmpty ? projectName.value : "Project A",
          "training_conducted_by_name": applicantName.value,
        };
        request.fields['tbt_sheet'] = jsonEncode(tbtSheetMap);
        request.fields['tbt_rows'] = jsonEncode(inlineTbtRows);
        debugPrint(
            "Attached inline tbt_sheet & ${inlineTbtRows.length} tbt_rows");

        for (int i = 0; i < inlineTbtSigs.length; i++) {
          final sigBytesRaw = inlineTbtSigs[i];
          if (sigBytesRaw != null && sigBytesRaw.isNotEmpty) {
            final compSig = (sigBytesRaw.lengthInBytes > 80 * 1024)
                ? await compressImageBytes(sigBytesRaw)
                : sigBytesRaw;
            request.files.add(http.MultipartFile.fromBytes(
              'tbt_signature_$i',
              compSig,
              filename:
                  'tbt_signature_${i + 1}_${DateTime.now().millisecondsSinceEpoch}.png',
              contentType: MediaType('image', 'png'),
            ));
          }
        }
      }

      debugPrint("─── Create Permit Request Start ───");
      debugPrint("URL: ${request.method} ${request.url}");
      debugPrint("Headers: ${request.headers.map((k, v) => MapEntry(k, k.toLowerCase() == 'authorization' ? 'Bearer ***' : v))}");
      request.fields.forEach((key, value) {
        debugPrint("Field [$key]: $value");
      });
      for (final f in request.files) {
        debugPrint("File [${f.field}]: filename=${f.filename}, length=${f.length}, contentType=${f.contentType}");
      }
      debugPrint("─── Create Permit Request End ─────");

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      debugPrint("Create Permit API Status: ${response.statusCode}");
      debugPrint("Create Permit API Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        dynamic createdPermitId;
        if (parsed is Map) {
          createdPermitId =
              parsed['id'] ?? parsed['data']?['id'] ?? parsed['permit_id'];
        }

        // Fallback: if permit created without inline TBT rows saved on server, submit via TBT endpoint
        final bool serverSavedTbt = parsed is Map &&
            parsed['tbt_attendance'] is Map &&
            (parsed['tbt_attendance']['rows'] is List &&
                (parsed['tbt_attendance']['rows'] as List).isNotEmpty);

        if (createdPermitId != null &&
            inlineTbtRows.isNotEmpty &&
            !serverSavedTbt &&
            !(request.fields.containsKey('tbt_rows'))) {
          await _submitTbtAttendance(
              createdPermitId, token, effectiveContractor);
        }

        // Refresh Permit List in SafePermitController
        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }

        if (Get.isSnackbarOpen) {
          Get.closeAllSnackbars();
        }

        if (context.mounted) {
          await _showSuccessDialog(
            context,
            reservedPtwNo.value,
            isDraft: isDraft,
          );
        }

        // After closing the success dialog, navigate back to the Permit List page
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        } else if (Get.key.currentState?.canPop() ?? false) {
          Get.back(result: true);
        }
        return true;
      } else if (response.statusCode == 400) {
        final bodyLower = response.body.toLowerCase();
        if (bodyLower.contains('geo-fence') ||
            bodyLower.contains('geofence') ||
            bodyLower.contains('boundary') ||
            bodyLower.contains('outside site')) {
          String msg = 'User location is outside site geo-fence boundary.';
          try {
            final errObj = jsonDecode(response.body);
            if (errObj is Map) {
              if (errObj['detail'] != null) {
                msg = errObj['detail'].toString();
              }
              final geo = errObj['geofence'];
              if (geo is Map) {
                final dist = geo['distance_meters'];
                final maxDist = geo['max_allowed_radius'];
                if (dist != null && maxDist != null) {
                  msg +=
                      '\n\nMeasured Distance: ${dist}m\nPermitted Boundary: ${maxDist}m';
                }
              }
            }
          } catch (_) {}
          if (context.mounted) {
            _showGeoFenceDialog(context, msg);
          }
          return false;
        }

        final String parsedError = _handleBackendSubmissionError(
          response.body,
          response.statusCode,
        );
        submitErrorMessage.value = parsedError;
        _showErrorSnackbar(
          parsedError,
          title: isDraft ? 'Draft Save Failed' : 'Submission Error',
          context: context.mounted ? context : null,
        );
        return false;
      } else {
        final String parsedError = _handleBackendSubmissionError(
          response.body,
          response.statusCode,
        );
        submitErrorMessage.value = parsedError;
        _showErrorSnackbar(
          parsedError,
          title: isDraft ? 'Draft Save Failed' : 'Submission Error',
          context: context.mounted ? context : null,
        );
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint("Error submitting safe permit: $e");
      debugPrint("StackTrace: $stackTrace");
      final err = _formatExceptionMessage(e);
      submitErrorMessage.value = err;
      _showErrorSnackbar(
        err,
        title: isDraft ? 'Draft Save Failed' : 'Submission Error',
        context: context.mounted ? context : null,
      );
      return false;
    } finally {
      isSubmitting.value = false;
      _activeSubmitContext = null;
    }
  }

  String _normalizeTbtDateDmy(String raw) {
    final s = raw.trim();
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(s);
    if (m != null) {
      final first = int.tryParse(m.group(1) ?? '') ?? 0;
      final second = int.tryParse(m.group(2) ?? '') ?? 0;
      final year = m.group(3)!;
      // Convert MM/DD/YYYY -> DD/MM/YYYY if second part > 12 (clearly day)
      if (second > 12 && first >= 1 && first <= 12) {
        return '${second.toString().padLeft(2, '0')}/${first.toString().padLeft(2, '0')}/$year';
      }
      return '${first.toString().padLeft(2, '0')}/${second.toString().padLeft(2, '0')}/$year';
    }
    return s;
  }

  /// Submit TBT Attendance API for the created permit ID
  Future<void> _submitTbtAttendance(
      dynamic permitId, String token, String defaultContractor) async {
    try {
      final tbtUrl =
          "${ApplicationUrl.baseUrlCheckList}permits/$permitId/tbt-attendance/";
      debugPrint("Submitting TBT Attendance to URL: $tbtUrl");

      final tbtReq = http.MultipartRequest('POST', Uri.parse(tbtUrl));
      tbtReq.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      final now = DateTime.now();
      final sheetMap = {
        "project_name":
            projectName.value.isNotEmpty ? projectName.value : "Project A",
        "format_no":
            tbtFormatNo.value.isNotEmpty ? tbtFormatNo.value : "ADL-OH&S-F003",
        "revision_no":
            tbtRevisionNo.value.isNotEmpty ? tbtRevisionNo.value : "R0",
        "issued_date_text": tbtIssuedDate.value.isNotEmpty
            ? tbtIssuedDate.value
            : "1st September 25",
        "date_of_training": _normalizeTbtDateDmy(
          tbtDateOfTraining.value.isNotEmpty
              ? tbtDateOfTraining.value
              : '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
        ),
        "training_conducted_by_name": applicantName.value,
        "topic": tbtTopicDiscussedCtrl.text.trim().isNotEmpty
            ? tbtTopicDiscussedCtrl.text.trim()
            : (selectedTemplate.value?.name ?? "Safety Training"),
      };

      final List<Map<String, dynamic>> tbtRowsList = [];
      final questions = selectedTemplateDetail.value?.questions ?? [];
      final int firstQId = (questions.isNotEmpty && questions.first.id != null)
          ? questions.first.id!
          : 1;

      for (int i = 0; i < tbtAttendanceRows.length; i++) {
        final row = tbtAttendanceRows[i];
        final personName = (row['name']?.toString().trim().isNotEmpty == true
                    ? row['name']
                    : specialSectionValues['tbt_person_${i}_name']?.text)
                ?.toString()
                .trim() ??
            '';
        final contractor = (row['contractor']?.toString().trim().isNotEmpty ==
                        true
                    ? row['contractor']
                    : specialSectionValues['tbt_person_${i}_contractor']?.text)
                ?.toString()
                .trim() ??
            defaultContractor;
        final designation =
            (row['designation']?.toString().trim().isNotEmpty == true
                        ? row['designation']
                        : specialSectionValues['tbt_person_${i}_desig']?.text)
                    ?.toString()
                    .trim() ??
                'Workman';

        tbtRowsList.add({
          "question_id": firstQId,
          "person_name":
              personName.isNotEmpty ? personName : 'Workman ${i + 1}',
          "contractor_name":
              contractor.isNotEmpty ? contractor : defaultContractor,
          "designation": designation.isNotEmpty ? designation : 'Workman',
        });

        // Attach compressed attendee signature if present
        final Uint8List? sigData = row['signature_bytes'] as Uint8List?;
        if (sigData != null && sigData.isNotEmpty) {
          final compAttendeeSig = await compressImageBytes(sigData);
          tbtReq.files.add(http.MultipartFile.fromBytes(
            'signature_$i',
            compAttendeeSig,
            filename:
                'tbt_signature_${i + 1}_${DateTime.now().millisecondsSinceEpoch}.png',
            contentType: MediaType('image', 'png'),
          ));
        }
      }

      tbtReq.fields['sheet'] = jsonEncode(sheetMap);
      tbtReq.fields['rows'] = jsonEncode(tbtRowsList);

      final streamedTbtResp = await tbtReq.send();
      final tbtResp = await http.Response.fromStream(streamedTbtResp);
      debugPrint("TBT Attendance API Status: ${tbtResp.statusCode}");
      debugPrint("TBT Attendance API Body: ${tbtResp.body}");
    } catch (e) {
      debugPrint("Error submitting TBT Attendance: $e");
    }
  }

  bool _failValidation(String fieldKey, String message) {
    invalidFieldKey.value = fieldKey;
    _showErrorSnackbar(message);
    return false;
  }

  List<({Questions question, int displayNum})> _getQuestionsInDisplayOrder(
      SafetyQuestionModel? detail) {
    final allQuestions = detail?.questions ?? [];
    if (allQuestions.isEmpty) return [];

    final definedSections = detail?.sections ?? [];
    final Map<dynamic, List<Questions>> groups = {};
    for (final q in allQuestions) {
      final key = q.sectionId ?? q.section ?? 'default';
      groups.putIfAbsent(key, () => []).add(q);
    }

    final Set<dynamic> processedKeys = {};
    final List<({Questions question, int displayNum})> ordered = [];

    for (final sec in definedSections) {
      final secId = sec.id;
      final qList = List<Questions>.from(groups[secId] ??
          groups[secId?.toString()] ??
          (secId is int ? groups[int.tryParse(secId.toString())] : null) ??
          []);
      processedKeys.add(secId);
      processedKeys.add(secId?.toString());
      qList.sort((a, b) {
        final orderA = a.sortOrder ?? a.orderIndex ?? a.id ?? 0;
        final orderB = b.sortOrder ?? b.orderIndex ?? b.id ?? 0;
        return orderA.compareTo(orderB);
      });
      for (int i = 0; i < qList.length; i++) {
        ordered.add((question: qList[i], displayNum: i + 1));
      }
    }

    groups.forEach((key, qList) {
      if (processedKeys.contains(key) ||
          processedKeys.contains(key.toString())) {
        return;
      }
      final sorted = List<Questions>.from(qList)
        ..sort((a, b) {
          final orderA = a.sortOrder ?? a.orderIndex ?? a.id ?? 0;
          final orderB = b.sortOrder ?? b.orderIndex ?? b.id ?? 0;
          return orderA.compareTo(orderB);
        });
      for (int i = 0; i < sorted.length; i++) {
        ordered.add((question: sorted[i], displayNum: i + 1));
      }
    });

    return ordered;
  }

  String _formatExceptionMessage(Object e) {
    if (e is SocketException) {
      return 'No internet connection. Please check your network and try again.';
    }
    final raw = e.toString().trim();
    if (raw.toLowerCase().contains('timed out') ||
        raw.toLowerCase().contains('timeout')) {
      return 'Request timed out while communicating with server. Please try again.';
    }
    return raw.replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  String _humanizeErrorKey(String key) {
    final cleaned = key.replaceAll('_', ' ').trim();
    if (cleaned.isEmpty) return '';
    return cleaned
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  void _collectBackendErrorMessages(
      dynamic node, String prefix, List<String> out) {
    if (node == null) return;
    if (node is String) {
      final s = node.trim();
      if (s.isNotEmpty && s.toLowerCase() != 'null') {
        final line = prefix.isNotEmpty ? '$prefix: $s' : s;
        if (!out.contains(line)) out.add(line);
      }
      return;
    }
    if (node is num || node is bool) {
      final s = node.toString().trim();
      final line = prefix.isNotEmpty ? '$prefix: $s' : s;
      if (!out.contains(line)) out.add(line);
      return;
    }
    if (node is List) {
      for (final item in node) {
        _collectBackendErrorMessages(item, prefix, out);
      }
      return;
    }
    if (node is Map) {
      const topPriorityKeys = [
        'detail',
        'message',
        'error',
        'msg',
        'non_field_errors',
      ];
      const skipKeys = {
        'status',
        'status_code',
        'code',
        'success',
        'ok',
        'geofence',
      };

      for (final k in topPriorityKeys) {
        if (node.containsKey(k)) {
          _collectBackendErrorMessages(node[k], '', out);
        }
      }

      for (final entry in node.entries) {
        final rawKey = entry.key.toString();
        final lowerKey = rawKey.toLowerCase();
        if (topPriorityKeys.contains(lowerKey) || skipKeys.contains(lowerKey)) {
          continue;
        }
        final nextPrefix = (lowerKey == 'errors' || lowerKey == 'data')
            ? prefix
            : (prefix.isNotEmpty
                ? '$prefix • ${_humanizeErrorKey(rawKey)}'
                : _humanizeErrorKey(rawKey));
        _collectBackendErrorMessages(entry.value, nextPrefix, out);
      }
    }
  }

  String _handleBackendSubmissionError(String body, int statusCode) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return 'Server returned an error (HTTP $statusCode). Please try again.';
    }
    if (trimmed.startsWith('<')) {
      return 'Server error (HTTP $statusCode). Please try again in a moment.';
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        final List<String> messages = [];

        // 1. Parse backend special_section_errors (e.g., gas_test / isolation_list)
        final rawSpecialErrs = decoded['special_section_errors'];
        if (rawSpecialErrs is List && rawSpecialErrs.isNotEmpty) {
          for (final item in rawSpecialErrs) {
            if (item is! Map) continue;
            final secKey = (item['section_key'] ?? '').toString().trim();
            final rowKey = (item['row_key'] ?? '').toString().trim();
            final colKey = (item['column_key'] ?? item['field_key'] ?? '')
                .toString()
                .trim();
            final secLabel = (item['section_label'] ?? '').toString().trim();
            final fieldLabel = (item['field_label'] ?? '').toString().trim();
            String msg = (item['message'] ?? '').toString().trim();
            if (msg.isEmpty) {
              msg =
                  [secLabel, fieldLabel].where((e) => e.isNotEmpty).join(': ');
            }
            if (msg.isEmpty) continue;

            if (!messages.contains(msg)) {
              messages.add(msg);
            }

            if (rowKey.isNotEmpty) {
              final rowErrKey = secKey.isNotEmpty
                  ? 'special_row_${secKey}_$rowKey'
                  : 'special_row_gas_test_$rowKey';
              backendFieldErrors[rowErrKey] = msg;
              backendFieldErrors['special_row_gas_test_$rowKey'] = msg;
              if (colKey.isNotEmpty) {
                backendFieldErrors['${rowErrKey}_$colKey'] = msg;
              }
              if (invalidFieldKey.value.isEmpty) {
                invalidFieldKey.value = rowErrKey;
              }
            } else if (colKey.isNotEmpty) {
              final specialKey = secKey.isNotEmpty
                  ? 'special_${secKey}_$colKey'
                  : 'special_$colKey';
              backendFieldErrors[specialKey] = msg;
              if (invalidFieldKey.value.isEmpty) {
                invalidFieldKey.value = specialKey;
              }
            }
          }
        }

        // 2. Parse generic field errors & top-level messages if no special_section_errors
        if (messages.isEmpty) {
          _collectBackendErrorMessages(decoded, '', messages);
        } else {
          // Still bind any extra top-level field errors (excluding detail & special_section_errors)
          final clone = Map<String, dynamic>.from(decoded);
          clone.remove('special_section_errors');
          clone.remove('detail');
          if (clone.isNotEmpty) {
            _collectBackendErrorMessages(clone, '', messages);
          }
        }

        // Bind known form field keys for auto-scroll when applicable
        if (invalidFieldKey.value.isEmpty) {
          if (decoded.containsKey('scope_of_work')) {
            invalidFieldKey.value = 'type_scope';
          } else if (decoded.containsKey('workmen_count')) {
            invalidFieldKey.value = 'workmen_count';
          } else if (decoded.containsKey('start_time')) {
            invalidFieldKey.value = 'start_time';
          } else if (decoded.containsKey('end_time')) {
            invalidFieldKey.value = 'end_time';
          } else if (decoded.containsKey('provided_ppes')) {
            invalidFieldKey.value = 'ppes';
          } else if (decoded.containsKey('consent_accepted')) {
            invalidFieldKey.value = 'consent';
          } else if (decoded.containsKey('maker_signature')) {
            invalidFieldKey.value = 'signature';
          }
        }

        if (messages.isNotEmpty) {
          return messages.take(4).join('\n');
        }
      } else {
        final List<String> messages = [];
        _collectBackendErrorMessages(decoded, '', messages);
        if (messages.isNotEmpty) {
          return messages.take(4).join('\n');
        }
      }
    } catch (_) {
      if (trimmed.length <= 280) {
        return trimmed;
      }
    }
    return 'Submission failed (HTTP $statusCode). Please review your entries and try again.';
  }

  void _showErrorSnackbar(
    String message, {
    String title = 'Required Field Missing',
    BuildContext? context,
  }) {
    final ctx = context ?? _activeSubmitContext ?? Get.context;
    if (ctx != null && ctx.mounted) {
      try {
        final messenger = ScaffoldMessenger.of(ctx);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFDC2626),
            margin: const EdgeInsets.all(14),
            duration: const Duration(seconds: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            content: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.white,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                          height: 1.35,
                        ),
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        return;
      } catch (_) {}
    }

    try {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        margin: const EdgeInsets.all(14),
        borderRadius: 10,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        duration: const Duration(seconds: 5),
      );
    } catch (_) {}
  }

  void _showGeoFenceDialog(BuildContext context, String message) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF2F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.location_off_rounded,
                  color: Color(0xFFEF4444),
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Outside Site Boundary",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Understood",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  Future<void> _showSuccessDialog(BuildContext context, String ptwNo,
      {bool isDraft = false}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: isDraft
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDraft
                      ? Icons.bookmark_added_rounded
                      : Icons.check_circle_rounded,
                  color: isDraft
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF16A34A),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isDraft
                    ? "Safe Permit Saved as Draft"
                    : "Safe Permit Raised Successfully",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isDraft
                    ? "PTW No: $ptwNo\nSafe permit has been saved as a draft. You can continue editing or submit it later from My Permits tab."
                    : "PTW No: $ptwNo\nSafe permit request has been submitted successfully for safety checker review.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A22),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
