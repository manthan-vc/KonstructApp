// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

// Project imports:
import 'package:konstruct/apiServices/api_services.dart';
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/create/contractor_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_template_model.dart';
import '../safePermitController.dart';

class RaiseSafePermitController extends GetxController {
  // Maker profile authorization
  var isMaker = false.obs;
  var userRole = ''.obs;
  var isRoleLoading = true.obs;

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

  // Questions Responses
  var questionAnswers = <int, String>{}.obs;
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

      final uName = await LocalPreference.getUserName();
      if (uName.isNotEmpty) {
        applicantName.value = uName;
      } else {
        applicantName.value = 'Permit Maker';
      }

      final cName = await LocalPreference.getContractorName();
      if (cName.isNotEmpty) {
        contractorName.value = cName;
      } else {
        contractorName.value = 'Internal';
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

      questionAnswers.clear();
      questionComments.clear();
      questionPhotos.clear();
      specialSectionValues.clear();
      specialSectionToggles.clear();
      specialSectionRows.clear();

      for (int i = 0; i < loadedQuestions.length; i++) {
        final q = loadedQuestions[i];
        final qId = q.id ?? (i + 1);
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

  void initTbtAttendance(
      {SafetyQuestionModel? detail, SafetyTemplateModel? template}) {
    final now = DateTime.now();
    tbtDateOfTraining.value =
        '${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}/${now.year}';

    tbtFormatNo.value = detail?.reportHeaderMeta?.formatNo ??
        detail?.rawJson?['format_no']?.toString() ??
        template?.rawJson?['format_no']?.toString() ??
        'ADL-OH&S-F003';
    tbtRevisionNo.value = detail?.reportHeaderMeta?.revisionNo ??
        detail?.rawJson?['revision_no']?.toString() ??
        template?.rawJson?['revision_no']?.toString() ??
        'R0';
    tbtIssuedDate.value = detail?.reportHeaderMeta?.issuedDate ??
        detail?.rawJson?['issued_date_text']?.toString() ??
        template?.rawJson?['issued_date_text']?.toString() ??
        '1st September 25';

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
  Future<bool> submitSafePermit({
    required BuildContext context,
    bool isDraft = false,
  }) async {
    if (isSubmitting.value) return false;

    // Strict Maker profile authorization check
    final canRaise = await checkIsMakerProfile();
    if (!canRaise) {
      _showErrorSnackbar(
          'Access Restricted: Permit to Work can only be raised by an active Maker profile.');
      return false;
    }

    final template = selectedTemplate.value;
    final detail = selectedTemplateDetail.value;
    final templateId = template?.id ?? detail?.id ?? 0;

    if (templateId == 0) {
      _showErrorSnackbar('Please select a permit type to proceed.');
      return false;
    }

    if (!isDraft) {
      if (typeAndScopeCtrl.text.trim().isEmpty) {
        _showErrorSnackbar('Please enter the Type & Scope of Work.');
        return false;
      }

      if (selectedWing.value == 'Select Wing' || selectedWing.value.isEmpty) {
        _showErrorSnackbar('Please select a work location Wing.');
        return false;
      }

      if (floorCtrl.text.trim().isEmpty) {
        _showErrorSnackbar('Please enter the work Floor.');
        return false;
      }

      if (areaFlatCtrl.text.trim().isEmpty) {
        _showErrorSnackbar('Please enter the Area / Flat.');
        return false;
      }

      if (workmenCountCtrl.text.trim().isEmpty) {
        _showErrorSnackbar('Please enter the Workmen Count.');
        return false;
      }

      if (selectedContractor.value == 'Other' &&
          otherContractorCtrl.text.trim().isEmpty) {
        _showErrorSnackbar('Please enter the Contractor Name.');
        return false;
      }

      if (permitStartTime.value == null) {
        _showErrorSnackbar('Please select Permit Start Time.');
        return false;
      }

      if (permitEndTime.value == null) {
        _showErrorSnackbar('Please select Permit End Time.');
        return false;
      }

      final hasPpe = selectedPpes.values.any((v) => v == true);
      if (!hasPpe) {
        _showErrorSnackbar('Please select at least one required PPE.');
        return false;
      }

      final questions = detail?.questions ?? [];
      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        final qId = q.id ?? (i + 1);
        final ans = questionAnswers[qId];
        if (ans == null || ans.trim().isEmpty) {
          final qText = q.text ?? q.question ?? 'Checklist Point';
          _showErrorSnackbar(
              'Please select an answer for Question #${i + 1} ("$qText").');
          return false;
        }
      }

      if (makerSignatureBytes.value == null ||
          makerSignatureBytes.value!.isEmpty) {
        _showErrorSnackbar('Please provide the Applicant / Maker signature.');
        return false;
      }

      if (!consentAccepted.value) {
        _showErrorSnackbar(
            'Please accept and confirm the safety declaration checkbox.');
        return false;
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

      final String contractorSelection;
      final String effectiveContractor;

      if (selectedContractor.value == 'Other') {
        contractorSelection = 'Other';
        effectiveContractor = otherContractorCtrl.text.trim().isNotEmpty
            ? otherContractorCtrl.text.trim()
            : 'Other';
      } else if (selectedContractor.value ==
              'Internal (Assigned to Internal Team)' ||
          selectedContractor.value == 'Internal' ||
          selectedContractor.value.isEmpty) {
        contractorSelection = 'Internal';
        effectiveContractor =
            contractorName.value.isNotEmpty ? contractorName.value : 'Internal';
      } else {
        contractorSelection = selectedContractor.value;
        effectiveContractor = selectedContractor.value;
      }

      final Map<String, dynamic> formData = {
        "permit_applicant": applicantName.value,
        "contractor_name": effectiveContractor,
        "location": locationMap,
        "contractor_selection": contractorSelection,
        "scope_of_work": typeAndScopeCtrl.text.trim(),
        "workmen_count": int.tryParse(workmenCountCtrl.text.trim()) ?? 1,
        "provided_ppes": ppes,
        "_contractor_selection": contractorSelection,
        if (formattedStartTime != null) "start_time": formattedStartTime!,
        if (formattedEndTime != null) "end_time": formattedEndTime!,
      };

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

      // Handle Conditional Group Isolation List if present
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

      // ─── 2. Build checklist_response JSON ────────────────────────
      final questions = detail?.questions ?? [];
      final List<Map<String, dynamic>> checklistResponse = [];
      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        final qId = q.id ?? (i + 1);
        final answer = questionAnswers[qId] ?? '';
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

        // ─── 5. Submit TBT Attendance if rows exist ─────────────────
        final hasTbtRows = tbtAttendanceRows.any((r) =>
            (r['name']?.toString().trim().isNotEmpty ?? false) ||
            r['has_signature'] == true);

        if (createdPermitId != null && hasTbtRows) {
          await _submitTbtAttendance(
              createdPermitId, token, effectiveContractor);
        }

        // Refresh Permit List in SafePermitController
        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }

        if (context.mounted) {
          _showSuccessDialog(context, reservedPtwNo.value, isDraft: isDraft);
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

        final errorText =
            'Submission failed (${response.statusCode}): ${response.body}';
        submitErrorMessage.value = errorText;
        _showErrorSnackbar(errorText);
        return false;
      } else {
        final errorText =
            'Submission failed (${response.statusCode}): ${response.body}';
        submitErrorMessage.value = errorText;
        _showErrorSnackbar(errorText);
        return false;
      }
    } catch (e, stackTrace) {
      debugPrint("Error submitting safe permit: $e");
      debugPrint("StackTrace: $stackTrace");
      final err = 'Failed to submit safe permit: $e';
      submitErrorMessage.value = err;
      _showErrorSnackbar(err);
      return false;
    } finally {
      isSubmitting.value = false;
    }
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
        "date_of_training": tbtDateOfTraining.value.isNotEmpty
            ? tbtDateOfTraining.value
            : '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}',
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

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Required Field Missing',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFEF4444),
      colorText: Colors.white,
      margin: const EdgeInsets.all(14),
      borderRadius: 10,
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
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

  void _showSuccessDialog(BuildContext context, String ptwNo,
      {bool isDraft = false}) {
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
                    Get.back(); // close dialog
                    Navigator.of(context)
                        .pop(true); // pop raise screen with success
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
      barrierDismissible: false,
    );
  }
}
