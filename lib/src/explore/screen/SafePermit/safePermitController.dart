// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/apiServices/api_services.dart';
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/create/contractor_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_template_model.dart';
import 'SafeModel/safeModel.dart';

class SafePermitController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var permitList = <Map<String, dynamic>>[].obs;
  var ptwModelList = <PtwModel>[].obs;

  // Maker profile authorization
  var isMaker = false.obs;
  var userRole = ''.obs;
  var loggedInUserId = 0.obs;
  var loggedInUserName = ''.obs;
  var loggedInFullName = ''.obs;
  var loggedInRoles = <String>[].obs;
  var loggedInGroups = <String>[].obs;
  var isSafetyOfficer = false.obs;

  // Templates for Raise Safe Permit dropdown
  var templatesList = <SafetyTemplateModel>[].obs;
  var selectedTemplate = Rxn<SafetyTemplateModel>();
  var isTemplatesLoading = false.obs;
  var templateErrorMessage = ''.obs;

  // Contractors from API for Create Permit
  var apiContractorsList = <ContractorModel>[].obs;
  var isContractorsLoading = false.obs;

  // Template Detail for Form
  var selectedTemplateDetail = Rxn<SafetyQuestionModel>();
  var isTemplateDetailLoading = false.obs;
  var templateDetailError = ''.obs;

  // Form Profile & Location Fields
  var applicantName = ''.obs;
  var contractorName = ''.obs;
  var projectName = ''.obs;
  var reservedPtwNo = ''.obs;
  var isReserveNumberLoading = false.obs;

  final typeAndScopeCtrl = TextEditingController();
  final floorCtrl = TextEditingController();
  final areaFlatCtrl = TextEditingController();
  final workmenCountCtrl = TextEditingController();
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
        'contractor': contractorName.value,
        'designation': 'Workman',
        'has_signature': false,
        'signature_data': null,
      });
    }
  }

  var searchQuery = ''.obs;
  var selectedStatusFilter = 'Pending for Approval'.obs;
  var selectedTypeFilter = 'All Types'.obs;
  var selectedProjectId = 0.obs;

  // ─── Primary Tabs State ──────────────────────────────────────
  // Tab 0: "My Permits" (created_by_me=true)
  // Tab 1: "Action Required" (assigned_to_me=true)
  // Tab 2: "All / Closed" (status=closed)
  var selectedTabIndex = 0.obs;

  // Additional Filter Variables
  var fromDate = ''.obs;
  var toDate = ''.obs;
  var selectedContractor = 'All Contractors'.obs;
  var contractorsList = <String>['All Contractors'].obs;

  // Work types for filter dropdown (populated from /checklists/templates/)
  var workTypes = <String>['All Types'].obs;

  // Pagination State
  var currentPage = 1.obs;
  var pageSize = 10.obs;
  var hasMore = true.obs;
  var isLoadingMore = false.obs;

  // KPI Metrics counts
  var totalCount = 0.obs;
  var pendingApprovalCount = 0.obs;
  var pendingCloserCount = 0.obs;
  var issuedCount = 0.obs;
  var closedCount = 0.obs;
  var rejectedCount = 0.obs;
  var cancelledCount = 0.obs;

  var userGroupsData = Rxn<dynamic>();
  var isUserGroupsLoading = false.obs;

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
        if (loggedInUserId.value == 0 && decoded['user_id'] != null) {
          final uid = decoded['user_id'];
          loggedInUserId.value =
              uid is int ? uid : (int.tryParse(uid.toString()) ?? 0);
        }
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
      debugPrint("Error checking maker profile in SafePermitController: $e");
    }
    return false;
  }

  /// Load user role, username, contractor, and project info
  Future<void> loadUserRoleAndProfile() async {
    try {
      isMaker.value = await checkIsMakerProfile();
      loggedInUserId.value = await LocalPreference.getUserID();
      final uName = await LocalPreference.getUserName();
      loggedInUserName.value = uName;
      if (uName.isNotEmpty) {
        applicantName.value = uName;
      }

      final Set<String> roleSet = {};
      final Set<String> groupSet = {};

      final activeRole = (await LocalPreference.getRole()).trim();
      if (activeRole.isNotEmpty) roleSet.add(activeRole);
      final roleList = await LocalPreference.getRoleList();
      if (roleList != null) {
        for (final r in roleList) {
          if (r.trim().isNotEmpty) roleSet.add(r.trim());
        }
      }

      final token = await ApiServices.accessToken();
      if (token.isNotEmpty) {
        final decoded = JwtDecoder.decode(token);
        if (loggedInUserId.value == 0 && decoded['user_id'] != null) {
          final uid = decoded['user_id'];
          loggedInUserId.value =
              uid is int ? uid : (int.tryParse(uid.toString()) ?? 0);
        }
        final fName =
            (decoded['full_name'] ?? decoded['name'] ?? '').toString().trim();
        if (fName.isNotEmpty) {
          loggedInFullName.value = fName;
        }
        isSafetyOfficer.value = decoded['is_safety_officer'] == true ||
            decoded['is_safetyOfficer'] == true;
        final roles = decoded['roles'];
        if (roles is List) {
          for (final r in roles) {
            final s = r.toString().trim();
            if (s.isNotEmpty) roleSet.add(s);
          }
        }
        final groups = decoded['groups'];
        if (groups is List) {
          for (final g in groups) {
            if (g is Map) {
              for (final key in ['name', 'code', 'group_name', 'title']) {
                final s = (g[key] ?? '').toString().trim();
                if (s.isNotEmpty) groupSet.add(s);
              }
            } else if (g != null) {
              final s = g.toString().trim();
              if (s.isNotEmpty) groupSet.add(s);
            }
          }
        }
      }

      loggedInRoles.assignAll(roleSet);
      loggedInGroups.assignAll(groupSet);

      final cName = await LocalPreference.getContractorName();
      if (cName.isNotEmpty) {
        contractorName.value = cName;
      }
      final proj = await LocalPreference.getSelectedProject();
      if (proj?.projectName != null && proj!.projectName!.isNotEmpty) {
        projectName.value = proj.projectName!;
      }
      debugPrint(
          "SafePermit User Profile Loaded: User=$uName, Role=${userRole.value}, Groups=$loggedInGroups, isMaker=${isMaker.value}");
    } catch (e) {
      debugPrint("Error loading user role and profile: $e");
    }
  }

  /// Determines whether the currently logged-in user can take action on [item].
  bool canUserTakeAction(Map<String, dynamic> item) {
    final int userId = loggedInUserId.value;
    final String fullName = loggedInFullName.value.trim();
    final String userName = loggedInUserName.value.trim();
    final bool safetyOfficer = isSafetyOfficer.value;
    final List<String> rolesSnapshot = loggedInRoles.toList();
    final List<String> groupsSnapshot = loggedInGroups.toList();

    final raw = item['raw'] is Map ? item['raw'] as Map : null;
    final statusLower =
        (raw?['current_status'] ?? item['status'] ?? '').toString().toLowerCase().trim();
    if (statusLower == 'closed' || statusLower == 'cancelled') {
      return false;
    }

    final wp = raw?['workflow_permissions'];
    if (wp is Map) {
      final bool hasExplicitAction = wp['can_approve'] == true ||
          wp['can_reject'] == true ||
          wp['can_request_closure'] == true ||
          wp['can_submit'] == true ||
          wp['can_edit'] == true ||
          wp['can_forward'] == true;
      if (hasExplicitAction) return true;

      if (wp.containsKey('can_approve') ||
          wp.containsKey('can_reject') ||
          wp.containsKey('can_request_closure') ||
          wp.containsKey('can_submit')) {
        return false;
      }
    }

    // Fallback when workflow_permissions is not returned in list response
    final assignedUserId = raw?['current_assigned_user_id'] ??
        raw?['current_assigned_to_id'] ??
        raw?['assigned_to_id'] ??
        raw?['currently_with_id'];
    if (assignedUserId != null && userId > 0) {
      if (assignedUserId.toString() == userId.toString()) {
        return true;
      }
    }

    if (statusLower == 'issued' || statusLower == 'rejected') {
      final createdById = raw?['created_by_id'];
      if (createdById != null &&
          userId > 0 &&
          createdById.toString() == userId.toString()) {
        return true;
      }
    }

    final target = (item['waiting_on'] ?? item['currently_with'] ?? '')
        .toString()
        .trim();
    if (target.isEmpty) return false;

    String normalize(String s) {
      return s
          .toLowerCase()
          .replaceAll('.', ' ')
          .replaceAll('_', ' ')
          .replaceAll('-', ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    final normTarget = normalize(target);
    if (normTarget.isEmpty ||
        normTarget == 'none' ||
        normTarget == 'null' ||
        normTarget == 'closed' ||
        normTarget == 'cancelled' ||
        normTarget == 'rejected') {
      return false;
    }

    final Set<String> candidates = {};
    if (fullName.isNotEmpty) {
      candidates.add(fullName);
    }
    if (userName.isNotEmpty) {
      candidates.add(userName);
    }
    for (final r in rolesSnapshot) {
      if (r.trim().isNotEmpty) candidates.add(r.trim());
    }
    for (final g in groupsSnapshot) {
      if (g.trim().isNotEmpty) candidates.add(g.trim());
    }
    if (safetyOfficer) {
      candidates.addAll(['Safety Officer', 'Safety', 'EHS', 'EHS Officer']);
    }

    for (final cand in candidates) {
      final normCand = normalize(cand);
      if (normCand.isEmpty) continue;
      if (normTarget == normCand) return true;
      if (normCand.length >= 3 && normTarget.length >= 3) {
        if (normTarget.contains(normCand) || normCand.contains(normTarget)) {
          return true;
        }
      }
    }

    return false;
  }

  @override
  @override
  void onInit() {
    super.onInit();
    loadUserRoleAndProfile();
    fetchUserGroups();
    fetchPermits(refreshWorkflow: false);
    Future.microtask(() {
      fetchTemplates();
      fetchProjectBuildings();
      fetchContractors();
    });
  }

  /// Fetch Contractors from API (e.g. https://konstruct.world/users/contractors/?org_id=201&project_id=174)
  Future<void> fetchContractors() async {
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
      debugPrint("Fetching Contractors for SafePermit from URL: $url");

      final response = await getHttp(url);
      debugPrint("Contractors API Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is List) {
          final list = parsed
              .map(
                  (v) => ContractorModel.fromJson(Map<String, dynamic>.from(v)))
              .toList();
          apiContractorsList.assignAll(list);
          final Set<String> apiNames = {'All Contractors'};
          for (final c in list) {
            final name = (c.name ?? '').trim();
            if (name.isNotEmpty) {
              apiNames.add(name);
            }
          }
          contractorsList.assignAll(apiNames.toList());
          if (!contractorsList.contains(selectedContractor.value)) {
            selectedContractor.value = 'All Contractors';
          }
          debugPrint("Loaded ${list.length} contractors for SafePermit");
        }
      }
    } catch (e) {
      debugPrint("Error fetching contractors in SafePermitController: $e");
    } finally {
      isContractorsLoading.value = false;
    }
  }

  /// Fetch User Groups from https://konstruct.world/users/user-groups/
  Future<void> fetchUserGroups() async {
    if (isUserGroupsLoading.value) return;
    try {
      isUserGroupsLoading.value = true;
      final url = ApplicationUrl.userGroups;
      debugPrint("Fetching User Groups from URL: $url");

      final response = await getHttp(url);
      debugPrint("User Groups API Status: ${response.statusCode}");
      debugPrint("User Groups API Body: ${response.body}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        userGroupsData.value = parsed;
      }
    } catch (e) {
      debugPrint("Error fetching user groups: $e");
    } finally {
      isUserGroupsLoading.value = false;
    }
  }

  /// Fetch Project Buildings by Project ID for Work Location dropdown
  Future<void> fetchProjectBuildings({int? projectId}) async {
    try {
      isProjectBuildingLoading.value = true;

      // Determine Project ID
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

  /// Fetch Reserved PTW Number via POST API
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
        final Set<String> apiTypes = {'All Types'};
        for (final t in list) {
          final name = (t.name ??
                  t.rawJson?['name']?.toString() ??
                  t.title ??
                  t.categoryName ??
                  '')
              .trim();
          if (name.isNotEmpty) {
            apiTypes.add(name);
          }
        }
        workTypes.assignAll(apiTypes.toList());
        if (!workTypes.contains(selectedTypeFilter.value)) {
          selectedTypeFilter.value = 'All Types';
        }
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
  /// Fetch Template Details and Questions by Template ID
  Future<void> fetchTemplateDetail(int templateId) async {
    try {
      isTemplateDetailLoading.value = true;
      templateDetailError.value = '';
      selectedTemplateDetail.value = null;

      // Load User info for form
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

      // Initialize PPEs map
      for (final ppe in defaultPpeList) {
        selectedPpes[ppe] = false;
      }

      SafetyQuestionModel? detail;
      List<Questions> loadedQuestions = [];

      // Fetch template detail: /checklists/templates/{id}/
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

      // Ensure detail model exists even if no questions returned
      detail ??= SafetyQuestionModel(
        id: templateId,
        title: selectedTemplate.value?.name ?? selectedTemplate.value?.title,
        description: selectedTemplate.value?.description,
        questions: loadedQuestions,
      );

      // Fallback description from selected template if missing
      if ((detail.description == null || detail.description!.trim().isEmpty) &&
          selectedTemplate.value?.description != null &&
          selectedTemplate.value!.description!.trim().isNotEmpty) {
        detail.description = selectedTemplate.value!.description;
      }

      selectedTemplateDetail.value = detail;

      // Initialize question answers & controllers
      questionAnswers.clear();
      questionComments.clear();
      questionPhotos.clear();
      specialSectionValues.clear();
      specialSectionToggles.clear();
      specialSectionRows.clear();

      debugPrint(
          "Successfully initialized ${loadedQuestions.length} checklist questions.");

      for (int i = 0; i < loadedQuestions.length; i++) {
        final q = loadedQuestions[i];
        final qId = q.id ?? (i + 1);
        questionComments[qId] = TextEditingController();
        questionPhotos[qId] = [];
      }
    } catch (e, stackTrace) {
      debugPrint("Error in fetchTemplateDetail: $e");
      debugPrint("StackTrace: $stackTrace");
      templateDetailError.value = 'Error loading template: $e';
    } finally {
      isTemplateDetailLoading.value = false;
    }
  }

  String? _resolveApiStatusParam() {
    final statusFilter = selectedStatusFilter.value;
    if (statusFilter != 'All') {
      if (statusFilter == 'Pending for Approval' ||
          statusFilter.contains('Approval')) {
        return 'issue_in_progress';
      } else if (statusFilter == 'Pending for Closer' ||
          statusFilter.contains('Closer') ||
          statusFilter.contains('Closure')) {
        return 'closure_in_progress';
      } else if (statusFilter == 'Issued Permits' ||
          statusFilter == 'Issued' ||
          statusFilter.contains('Issued')) {
        return 'issued';
      } else if (statusFilter == 'Closed Permits' ||
          statusFilter == 'Closed' ||
          statusFilter.contains('Closed')) {
        return 'closed';
      } else if (statusFilter == 'Rejected Permits' ||
          statusFilter == 'Rejected' ||
          statusFilter.contains('Rejected')) {
        return 'rejected';
      } else if (statusFilter == 'Cancelled Permits' ||
          statusFilter == 'Cancelled' ||
          statusFilter.contains('Cancelled')) {
        return 'cancelled';
      }
    } else if (selectedTabIndex.value == 3) {
      return 'closed';
    }
    return null;
  }

  /// Fetch Permits from real API
  Future<void> fetchPermits({
    int? projectId,
    bool refreshWorkflow = false,
    bool isSilent = false,
    int page = 1,
  }) async {
    final bool isLoadMore = page > 1;
    if (isLoadMore &&
        (isLoading.value || isLoadingMore.value || !hasMore.value)) {
      return;
    }
    if (!isLoadMore && isLoading.value) {
      return;
    }

    try {
      if (isLoadMore) {
        isLoadingMore.value = true;
      } else {
        currentPage.value = 1;
        hasMore.value = true;
        if (!isSilent) {
          isLoading.value = true;
        }
      }
      errorMessage.value = '';

      if (loggedInUserId.value == 0 || userRole.value.isEmpty) {
        await loadUserRoleAndProfile();
      }

      // Determine Project ID
      int targetProjectId = projectId ?? 0;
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

      // Default fallback project if none found
      if (targetProjectId == 0) {
        targetProjectId = 174;
      }
      selectedProjectId.value = targetProjectId;

      final String? statusParam = _resolveApiStatusParam();
      final queryParams = <String>[
        'project_id=$targetProjectId',
        if (statusParam != null && statusParam.isNotEmpty)
          'status=$statusParam',
        'page=$page',
        'page_size=${pageSize.value}',
      ];
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/?${queryParams.join('&')}";
      debugPrint("Permits API URL: $url");
      final response = await getHttp(url);
      debugPrint("Permits API Status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        List<dynamic> rawList = [];
        bool nextAvailable = false;
        int? apiTotalCount;

        if (parsed is List) {
          rawList = parsed;
          nextAvailable = rawList.length >= pageSize.value;
        } else if (parsed is Map) {
          if (parsed['results'] is List) {
            rawList = parsed['results'];
          } else if (parsed['data'] is List) {
            rawList = parsed['data'];
          }

          if (parsed['count'] is int) {
            apiTotalCount = parsed['count'] as int;
          } else if (parsed['total'] is int) {
            apiTotalCount = parsed['total'] as int;
          } else if (parsed['total_count'] is int) {
            apiTotalCount = parsed['total_count'] as int;
          }

          if (parsed.containsKey('next')) {
            nextAvailable =
                parsed['next'] != null && parsed['next'].toString().isNotEmpty;
          } else if (parsed.containsKey('has_next')) {
            nextAvailable = parsed['has_next'] == true;
          } else if (parsed['total_pages'] is int) {
            nextAvailable = page < (parsed['total_pages'] as int);
          } else {
            nextAvailable = rawList.length >= pageSize.value;
          }
        }

        final List<Map<String, dynamic>> mappedList = [];
        final List<PtwModel> modelList = [];
        final Set<String> distinctWorkTypes =
            isLoadMore ? workTypes.toSet() : {'All Types'};
        final Set<String> distinctContractors =
            isLoadMore ? contractorsList.toSet() : {'All Contractors'};

        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            final model = PtwModel.fromJson(item);
            if (isMaker.value &&
                loggedInUserId.value > 0 &&
                !_isCreatedByLoggedInUser(item, model)) {
              continue;
            }
            modelList.add(model);

            final currentStatus =
                (item['current_status'] ?? '').toString().toLowerCase().trim();

            String displayStatus = 'Pending for Approval';
            String displaySubStatus = 'Issue In Progress';

            if (currentStatus == 'issued') {
              displayStatus = 'Issued';
              displaySubStatus = 'Issued';
            } else if (currentStatus == 'issue_in_progress' ||
                currentStatus.contains('approval')) {
              displayStatus = 'Pending for Approval';
              displaySubStatus = 'Issue In Progress';
            } else if (currentStatus == 'closure_in_progress' ||
                currentStatus.contains('closure') ||
                currentStatus.contains('closer')) {
              displayStatus = 'Pending for Closer';
              displaySubStatus = 'Closure In Progress';
            } else if (currentStatus == 'closed') {
              displayStatus = 'Closed';
              displaySubStatus = 'Closed';
            } else if (currentStatus == 'rejected' ||
                currentStatus.contains('reject')) {
              displayStatus = 'Rejected';
              displaySubStatus = 'Rejected';
            } else if (currentStatus == 'cancelled' ||
                currentStatus.contains('cancel')) {
              displayStatus = 'Cancelled';
              displaySubStatus = 'Cancelled';
            }

            final templateName = (item['template_name'] ?? 'GENERAL WORK')
                .toString()
                .toUpperCase();
            distinctWorkTypes.add(templateName);

            final closureRej = item['closure_rejection_count'] is int
                ? item['closure_rejection_count'] as int
                : int.tryParse(
                        item['closure_rejection_count']?.toString() ?? '0') ??
                    0;
            final issueRej = item['issue_rejection_count'] is int
                ? item['issue_rejection_count'] as int
                : int.tryParse(
                        item['issue_rejection_count']?.toString() ?? '0') ??
                    0;

            final rejectionCount = closureRej > 0 ? closureRej : issueRej;
            final rejectionType =
                closureRej > 0 ? 'Closure Rejection' : 'Approval Rejection';

            final actionTimestamps = item['action_timestamps'] is Map
                ? item['action_timestamps'] as Map<String, dynamic>
                : null;

            final raisedAt =
                actionTimestamps?['raised_at_display']?.toString() ??
                    item['workflow_moved_at_display']?.toString() ??
                    item['created_at']?.toString() ??
                    '';

            final issuedAt =
                actionTimestamps?['issued_at_display']?.toString() ??
                    item['issued_at_display']?.toString() ??
                    '';

            final closedAt =
                actionTimestamps?['closed_at_display']?.toString() ??
                    item['closed_at_display']?.toString() ??
                    '';

            final rejectedAt =
                actionTimestamps?['rejected_at_display']?.toString() ??
                    item['rejected_at_display']?.toString() ??
                    '';

            final rawFormData = item['form_data'];
            Map<String, dynamic>? formData;
            if (rawFormData is Map<String, dynamic>) {
              formData = rawFormData;
            } else if (rawFormData is Map) {
              formData = Map<String, dynamic>.from(rawFormData);
            } else if (rawFormData is String && rawFormData.trim().isNotEmpty) {
              try {
                final decodedFd = jsonDecode(rawFormData);
                if (decodedFd is Map) {
                  formData = Map<String, dynamic>.from(decodedFd);
                }
              } catch (_) {}
            }

            final locMap = formData?['location'] is Map
                ? Map<String, dynamic>.from(formData!['location'] as Map)
                : null;
            final String wingDisplay = (item['wing'] ??
                    item['tower_name'] ??
                    item['building_name'] ??
                    locMap?['wing'] ??
                    formData?['wing'] ??
                    '')
                .toString()
                .trim();

            final String rawContractor = (item['contractor_name'] ??
                    formData?['contractor_name'] ??
                    formData?['_contractor_selection'] ??
                    '')
                .toString()
                .trim();
            final String contractorDisplay =
                rawContractor.isNotEmpty ? rawContractor : 'Internal';

            final String rawStartTime = (item['start_time_display'] ??
                    item['start_time'] ??
                    formData?['start_time'] ??
                    '')
                .toString()
                .trim();
            final String rawEndTime = (item['end_time_display'] ??
                    item['end_time'] ??
                    formData?['end_time'] ??
                    '')
                .toString()
                .trim();
            final String startTime12 = _formatPermitTime12h(rawStartTime);
            final String endTime12 = _formatPermitTime12h(rawEndTime);
            String timeWindow = (item['time_display'] ??
                    item['time_window_display'] ??
                    '')
                .toString()
                .trim();
            if (timeWindow.isEmpty) {
              if (startTime12.isNotEmpty && endTime12.isNotEmpty) {
                timeWindow = '$startTime12 - $endTime12';
              } else if (startTime12.isNotEmpty) {
                timeWindow = startTime12;
              } else if (endTime12.isNotEmpty) {
                timeWindow = endTime12;
              }
            }

            final String effectiveRawEndTime =
                (item['end_time'] ?? formData?['end_time'] ?? '')
                    .toString()
                    .trim();

            final bool isOverdue = _computeIsOverdue(
              item: item,
              currentStatus: currentStatus,
              rawEndTime: effectiveRawEndTime,
            );

            final String remainingTime = _computeRemainingTimeDisplay(
              item: item,
              currentStatus: currentStatus,
              rawEndTime: effectiveRawEndTime,
              isOverdue: isOverdue,
            );

            final String startTimeDisplay = (item['start_date_display'] ??
                    actionTimestamps?['raised_at_display'] ??
                    item['workflow_moved_at_display'] ??
                    item['created_at_display'] ??
                    raisedAt)
                .toString()
                .trim();

            final waitingOnRaw = (item['currently_with'] ??
                    item['currently_with_display'] ??
                    item['current_assigned_group_name'] ??
                    item['workflow_summary']?['current_group_name'] ??
                    (currentStatus == 'rejected'
                        ? 'Rejected by ${item['last_action_by_name'] ?? 'Checker'}'
                        : ''))
                .toString()
                .trim();

            String currentlyWithDisplay = waitingOnRaw;
            if (currentlyWithDisplay.isEmpty && currentStatus == 'issued') {
              final holder = (item['created_by_name'] ??
                      formData?['permit_applicant'] ??
                      '')
                  .toString()
                  .trim();
              currentlyWithDisplay =
                  holder.isNotEmpty ? 'Permit Holder ($holder)' : 'Permit Holder';
            }

            final waitingOn = waitingOnRaw;

            final workflowPerms = item['workflow_permissions'] is Map
                ? item['workflow_permissions'] as Map<String, dynamic>
                : null;
            final bool canRequestClosure =
                workflowPerms?['can_request_closure'] == true ||
                    currentStatus == 'issued';
            final bool canResubmit = workflowPerms?['can_submit'] == true ||
                workflowPerms?['can_edit'] == true ||
                currentStatus == 'rejected';

            final bool hasReport = currentStatus == 'closed';
            final bool hasTbt = currentStatus == 'closed';

            if (rawContractor.isNotEmpty) {
              distinctContractors.add(rawContractor);
            }

            mappedList.add({
              'id': item['id'],
              'ptw_no': item['ptw_display_no'] ??
                  item['ptw_no'] ??
                  'PTW-${item['id']}',
              'work_type': templateName,
              'status': displayStatus,
              'sub_status': displaySubStatus,
              'contractor': contractorDisplay,
              'wing': wingDisplay,
              'time_window': timeWindow,
              'is_overdue': isOverdue,
              'remaining_time': remainingTime,
              'start_time_display': startTimeDisplay,
              'created_at': raisedAt,
              'waiting_on': waitingOn,
              'currently_with': currentlyWithDisplay,
              'rejection_count': rejectionCount,
              'rejection_type': rejectionType,
              'rejection_max': 3,
              'issued_date': issuedAt,
              'closed_date': closedAt,
              'rejected_date': rejectedAt,
              'can_request_closure': canRequestClosure,
              'can_resubmit': canResubmit,
              'can_approve': workflowPerms?['can_approve'] == true,
              'can_reject': workflowPerms?['can_reject'] == true,
              'has_report': hasReport,
              'has_tbt': hasTbt,
              'raw': item,
              'model': model,
            });
          }
        }

        if (isLoadMore) {
          final existingIds = permitList.map((e) => e['id']).toSet();
          final newItems =
              mappedList.where((e) => !existingIds.contains(e['id'])).toList();
          final newModels =
              modelList.where((m) => !existingIds.contains(m.id)).toList();
          permitList.addAll(newItems);
          ptwModelList.addAll(newModels);
        } else {
          permitList.value = mappedList;
          ptwModelList.value = modelList;
        }

        currentPage.value = page;
        hasMore.value = nextAvailable;

        if (templatesList.isEmpty && distinctWorkTypes.length > 1) {
          workTypes.assignAll(distinctWorkTypes.toList());
        }
        if (apiContractorsList.isEmpty && distinctContractors.length > 1) {
          contractorsList.assignAll(distinctContractors.toList());
        }

        // Update KPIs
        final currentItems = permitList;
        final bool useLocalMakerCount =
            isMaker.value && loggedInUserId.value > 0;
        if (statusParam == null) {
          totalCount.value = useLocalMakerCount
              ? currentItems.length
              : (apiTotalCount ?? currentItems.length);
          pendingApprovalCount.value = currentItems
              .where((e) =>
                  e['sub_status'] == 'Issue In Progress' ||
                  e['status'] == 'Pending for Approval')
              .length;
          pendingCloserCount.value = currentItems
              .where((e) =>
                  e['sub_status'] == 'Closure In Progress' ||
                  e['status'] == 'Pending for Closer')
              .length;
          issuedCount.value = currentItems
              .where(
                  (e) => e['status'] == 'Issued' || e['sub_status'] == 'Issued')
              .length;
          closedCount.value = currentItems
              .where(
                  (e) => e['status'] == 'Closed' || e['sub_status'] == 'Closed')
              .length;
          rejectedCount.value = currentItems
              .where((e) =>
                  e['status'] == 'Rejected' || e['sub_status'] == 'Rejected')
              .length;
          cancelledCount.value = currentItems
              .where((e) =>
                  e['status'] == 'Cancelled' || e['sub_status'] == 'Cancelled')
              .length;
        } else {
          final filteredTotal = useLocalMakerCount
              ? currentItems.length
              : (apiTotalCount ?? currentItems.length);
          if (statusParam == 'issue_in_progress') {
            pendingApprovalCount.value = filteredTotal;
          } else if (statusParam == 'closure_in_progress') {
            pendingCloserCount.value = filteredTotal;
          } else if (statusParam == 'issued') {
            issuedCount.value = filteredTotal;
          } else if (statusParam == 'closed') {
            closedCount.value = filteredTotal;
          } else if (statusParam == 'rejected') {
            rejectedCount.value = filteredTotal;
          } else if (statusParam == 'cancelled') {
            cancelledCount.value = filteredTotal;
          }
        }
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        errorMessage.value = 'Session expired. Please log in again.';
      } else if (response.statusCode >= 500) {
        errorMessage.value =
            'Server is currently unreachable. Please try again later.';
      } else {
        errorMessage.value =
            'Unable to load permits right now. Please try again.';
      }
    } catch (e) {
      debugPrint("Error fetching permits: $e");
      final str = e.toString().toLowerCase();
      if (str.contains('socketexception') ||
          str.contains('failed host lookup') ||
          str.contains('network is unreachable') ||
          str.contains('clientexception') ||
          str.contains('connection refused') ||
          str.contains('connection closed') ||
          str.contains('connection reset') ||
          str.contains('handshakeexception')) {
        errorMessage.value =
            'No Internet Connection. Please check your network.';
      } else if (str.contains('timeoutexception') ||
          str.contains('timed out')) {
        errorMessage.value = 'Request timed out. Please try again.';
      } else {
        errorMessage.value = 'Failed to load permits: $e';
      }
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadMorePermits() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
    await fetchPermits(
      projectId: selectedProjectId.value,
      page: currentPage.value + 1,
    );
  }

  bool _isCreatedByLoggedInUser(Map raw, [PtwModel? model]) {
    if (loggedInUserId.value <= 0) return false;
    final ws = raw['workflow_summary'] is Map
        ? raw['workflow_summary'] as Map
        : null;
    final createdById =
        raw['created_by_id'] ?? ws?['created_by_id'] ?? model?.createdById;
    if (createdById == null) return false;
    return createdById.toString().trim() == loggedInUserId.value.toString();
  }

  // Filtered list getter
  List<Map<String, dynamic>> get filteredPermitList {
    final query = searchQuery.value.trim().toLowerCase();
    final statusFilter = selectedStatusFilter.value;
    final typeFilter = selectedTypeFilter.value;
    final tabIndex = selectedTabIndex.value;
    final contractorFilter = selectedContractor.value.trim().toLowerCase();
    final bool makerOnly = isMaker.value;
    final int currentUserId = loggedInUserId.value;

    return permitList.where((item) {
      if (makerOnly && currentUserId > 0) {
        final raw = item['raw'] is Map ? item['raw'] as Map : null;
        final model = item['model'] is PtwModel ? item['model'] as PtwModel : null;
        if (raw == null || !_isCreatedByLoggedInUser(raw, model)) {
          return false;
        }
      }
      final status = (item['status'] ?? '').toString();
      final subStatus = (item['sub_status'] ?? '').toString();
      final workType = (item['work_type'] ?? '').toString();
      final contractor = (item['contractor'] ?? '').toString().toLowerCase();

      // Tab matching:
      // Tab 0: All Permits
      // Tab 1: Action Required
      // Tab 2: My Permits
      // Tab 3: Closed
      if (tabIndex == 1) {
        final isActionRequired = subStatus == 'Issue In Progress' ||
            subStatus == 'Closure In Progress' ||
            status == 'Pending for Approval' ||
            status == 'Pending for Closer' ||
            item['can_approve'] == true ||
            item['can_reject'] == true;
        if (!isActionRequired) return false;
      } else if (tabIndex == 2) {
        final raw = item['raw'] is Map ? item['raw'] as Map : {};
        final applicant =
            (raw['permit_applicant'] ?? raw['applicant_name'] ?? '')
                .toString()
                .toLowerCase();
        final createdByName =
            (raw['created_by_name'] ?? raw['created_by'] ?? '')
                .toString()
                .toLowerCase();
        final currentUserName = applicantName.value.toLowerCase().trim();
        final isMyPermit = raw['created_by_me'] == true ||
            (currentUserName.isNotEmpty &&
                (applicant.contains(currentUserName) ||
                    createdByName.contains(currentUserName)));
        if (!isMyPermit) return false;
      } else if (tabIndex == 3) {
        if (status != 'Closed' && subStatus != 'Closed') {
          return false;
        }
      }

      // Contractor dropdown matching
      if (contractorFilter.isNotEmpty &&
          contractorFilter != 'all contractors') {
        if (contractor != contractorFilter) return false;
      }

      // Date range matching
      if (fromDate.value.isNotEmpty && toDate.value.isNotEmpty) {
        final raw = item['raw'] is Map ? item['raw'] as Map : {};
        final rawCreated =
            (raw['created_at'] ?? item['created_at'] ?? '').toString();
        if (rawCreated.isNotEmpty) {
          try {
            final dt = DateTime.parse(rawCreated);
            final from = DateTime.parse(fromDate.value);
            final to =
                DateTime.parse(toDate.value).add(const Duration(days: 1));
            if (dt.isBefore(from) || dt.isAfter(to)) return false;
          } catch (_) {}
        }
      }

      // Status matching
      if (statusFilter != 'All') {
        if ((statusFilter == 'Pending for Approval' ||
                statusFilter.contains('Approval')) &&
            status != 'Pending for Approval' &&
            subStatus != 'Issue In Progress') {
          return false;
        } else if ((statusFilter == 'Pending for Closer' ||
                statusFilter.contains('Closer') ||
                statusFilter.contains('Closure')) &&
            status != 'Pending for Closer' &&
            subStatus != 'Closure In Progress') {
          return false;
        } else if ((statusFilter == 'Issued Permits' ||
                statusFilter == 'Issued' ||
                statusFilter.contains('Issued')) &&
            status != 'Issued' &&
            subStatus != 'Issued') {
          return false;
        } else if ((statusFilter == 'Closed Permits' ||
                statusFilter == 'Closed' ||
                statusFilter.contains('Closed')) &&
            status != 'Closed' &&
            subStatus != 'Closed') {
          return false;
        } else if ((statusFilter == 'Rejected Permits' ||
                statusFilter == 'Rejected' ||
                statusFilter.contains('Rejected')) &&
            status != 'Rejected' &&
            subStatus != 'Rejected') {
          return false;
        } else if ((statusFilter == 'Cancelled Permits' ||
                statusFilter == 'Cancelled' ||
                statusFilter.contains('Cancelled')) &&
            status != 'Cancelled' &&
            subStatus != 'Cancelled') {
          return false;
        }
      }

      // Work type matching
      if (typeFilter != 'All Types') {
        final rawType = typeFilter.trim().toLowerCase();
        final cleanType = rawType.replaceAll(' work', '').trim();
        final itemType = workType.trim().toLowerCase();
        if (itemType != rawType &&
            (cleanType.isEmpty || !itemType.contains(cleanType))) {
          return false;
        }
      }

      // Search query matching
      if (query.isNotEmpty) {
        final ptwNo = (item['ptw_no'] ?? '').toString().toLowerCase();
        final wt = workType.toLowerCase();
        final c = contractor;
        final waitingOn = (item['waiting_on'] ?? '').toString().toLowerCase();

        final matches = ptwNo.contains(query) ||
            wt.contains(query) ||
            c.contains(query) ||
            waitingOn.contains(query);

        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  void refreshPermits({bool refreshWorkflow = false, bool isSilent = false}) {
    if (userRole.value.isEmpty || loggedInUserName.value.isEmpty) {
      loadUserRoleAndProfile();
    }
    fetchPermits(
      projectId: selectedProjectId.value,
      refreshWorkflow: refreshWorkflow,
      isSilent: isSilent,
      page: 1,
    );
  }

  void setStatusFilter(String status) {
    if (selectedStatusFilter.value == status) return;
    selectedStatusFilter.value = status;
    fetchPermits(
      projectId: selectedProjectId.value,
      page: 1,
    );
  }

  void switchTab(int index) {
    if (selectedTabIndex.value == index) return;
    final prevIndex = selectedTabIndex.value;
    selectedTabIndex.value = index;
    if (selectedStatusFilter.value == 'All' && (prevIndex == 3 || index == 3)) {
      fetchPermits(
        projectId: selectedProjectId.value,
        page: 1,
      );
    }
  }

  void setDateRange(String from, String to) {
    fromDate.value = from;
    toDate.value = to;
  }

  void clearDateRange() {
    fromDate.value = '';
    toDate.value = '';
  }

  void setContractorFilter(String contractor) {
    selectedContractor.value = contractor;
  }

  // ─── Download Register Excel ─────────────────────────────────
  var isDownloadingRegister = false.obs;
  var registerDownloadDone = false.obs;

  Future<void> downloadRegisterExcel() async {
    if (isDownloadingRegister.value) return;

    try {
      isDownloadingRegister.value = true;
      registerDownloadDone.value = false;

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
      if (targetProjectId == 0) {
        targetProjectId = 174;
      }

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/download-register-excel/?project_id=$targetProjectId";
      debugPrint("Downloading PTW Register Excel from URL: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': '*/*',
        },
      );

      if (response.statusCode == 200) {
        Uint8List fileBytes = response.bodyBytes;
        final contentType =
            (response.headers['content-type'] ?? '').toLowerCase();

        // Fallback if API wraps the file URL inside JSON
        if (contentType.contains('application/json') ||
            (fileBytes.isNotEmpty && fileBytes[0] == 123)) {
          try {
            final decoded = jsonDecode(utf8.decode(fileBytes));
            if (decoded is Map) {
              final nestedUrl = (decoded['url'] ??
                      decoded['file_url'] ??
                      decoded['excel_url'] ??
                      decoded['download_url'] ??
                      decoded['report_url'])
                  ?.toString()
                  .trim();
              if (nestedUrl != null && nestedUrl.isNotEmpty) {
                final fileResp = await http.get(
                  Uri.parse(nestedUrl),
                  headers: {'Authorization': 'Bearer $token'},
                );
                if (fileResp.statusCode == 200) {
                  fileBytes = fileResp.bodyBytes;
                }
              }
            }
          } catch (_) {}
        }

        String fileName = 'PTW_Register_Project_$targetProjectId.xlsx';
        final disposition = response.headers['content-disposition'] ?? '';
        final match = RegExp(
          r'''filename[^;=\n]*=((['"]).*?\2|[^;\n]*)''',
          caseSensitive: false,
        ).firstMatch(disposition);
        if (match != null && match.group(1) != null) {
          final extracted =
              match.group(1)!.replaceAll('"', '').replaceAll("'", '').trim();
          if (extracted.isNotEmpty) {
            fileName = extracted.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
          }
        }
        if (!fileName.toLowerCase().endsWith('.xlsx') &&
            !fileName.toLowerCase().endsWith('.xls')) {
          fileName = '$fileName.xlsx';
        }

        final dir = await getApplicationDocumentsDirectory();
        final file = File("${dir.path}/$fileName");
        await file.writeAsBytes(fileBytes, flush: true);

        debugPrint("PTW Register Excel saved to: ${file.path}");
        isDownloadingRegister.value = false;
        registerDownloadDone.value = true;

        final openResult = await OpenFilex.open(file.path);
        Get.snackbar(
          'PTW Register Downloaded',
          openResult.type == ResultType.done
              ? 'Opened $fileName'
              : 'Saved to ${file.path}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF047857),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
          duration: const Duration(seconds: 3),
          icon: const Icon(Icons.check_circle_outline_rounded,
              color: Colors.white),
        );

        Future.delayed(const Duration(seconds: 2), () {
          registerDownloadDone.value = false;
        });
      } else {
        String errMsg =
            'Could not download PTW Register (${response.statusCode})';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            errMsg = decoded['detail']?.toString() ??
                decoded['message']?.toString() ??
                decoded['error']?.toString() ??
                errMsg;
          }
        } catch (_) {}
        Get.snackbar(
          'Download Error',
          errMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEF2F2),
          colorText: const Color(0xFFDC2626),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
      }
    } catch (e) {
      debugPrint("Error downloading PTW Register: $e");
      Get.snackbar(
        'Download Error',
        'Failed to download PTW Register: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF2F2),
        colorText: const Color(0xFFDC2626),
        margin: const EdgeInsets.all(16),
        borderRadius: 10,
      );
    } finally {
      isDownloadingRegister.value = false;
    }
  }

  // ─── Download Permit Report / TBT Attendance PDF ─────────────
  var downloadingPermitKey = ''.obs;

  Future<void> _downloadPermitPdf({
    required dynamic permitId,
    required String ptwNo,
    required String endpointSuffix,
    required String fileSuffix,
    required String label,
    required Color toastColor,
    required IconData toastIcon,
  }) async {
    if (permitId == null) return;
    final key = '${permitId}_$endpointSuffix';
    if (downloadingPermitKey.value == key) return;

    try {
      downloadingPermitKey.value = key;
      Get.snackbar(
        'Downloading $label',
        'Downloading $label ($ptwNo)...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: toastColor,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        duration: const Duration(seconds: 2),
        icon: Icon(toastIcon, color: Colors.white),
      );

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$permitId/$endpointSuffix/";
      debugPrint("Downloading $label from URL: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/pdf, application/json, text/plain, */*',
        },
      );

      if (response.statusCode == 200) {
        Uint8List pdfBytes = response.bodyBytes;
        final contentType =
            (response.headers['content-type'] ?? '').toLowerCase();

        // Fallback if API wraps the PDF URL inside JSON
        if (contentType.contains('application/json') ||
            (pdfBytes.isNotEmpty && pdfBytes[0] == 123)) {
          try {
            final decoded = jsonDecode(utf8.decode(pdfBytes));
            if (decoded is Map) {
              final nestedUrl = (decoded['url'] ??
                      decoded['pdf_url'] ??
                      decoded['report_url'] ??
                      decoded['file_url'])
                  ?.toString()
                  .trim();
              if (nestedUrl != null && nestedUrl.isNotEmpty) {
                final fileResp = await http.get(
                  Uri.parse(nestedUrl),
                  headers: {'Authorization': 'Bearer $token'},
                );
                if (fileResp.statusCode == 200) {
                  pdfBytes = fileResp.bodyBytes;
                }
              }
            }
          } catch (_) {}
        }

        final dir = await getApplicationDocumentsDirectory();
        final safeNo = ptwNo.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final file = File("${dir.path}/PTW_${safeNo}_$fileSuffix.pdf");
        await file.writeAsBytes(pdfBytes, flush: true);

        debugPrint("$label saved to: ${file.path}");
        final openResult = await OpenFilex.open(file.path);
        if (openResult.type != ResultType.done) {
          Get.snackbar(
            '$label Downloaded',
            'Saved to ${file.path}',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: toastColor,
            colorText: Colors.white,
            margin: const EdgeInsets.all(16),
            borderRadius: 8,
          );
        }
      } else {
        String errMsg = 'Could not download $label (${response.statusCode})';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            errMsg = decoded['detail']?.toString() ??
                decoded['message']?.toString() ??
                decoded['error']?.toString() ??
                errMsg;
          }
        } catch (_) {}
        Get.snackbar(
          'Download Error',
          errMsg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEF2F2),
          colorText: const Color(0xFFDC2626),
          margin: const EdgeInsets.all(16),
          borderRadius: 8,
        );
      }
    } catch (e) {
      debugPrint("Error downloading $label: $e");
      Get.snackbar(
        'Download Error',
        'Failed to download $label: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF2F2),
        colorText: const Color(0xFFDC2626),
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
      );
    } finally {
      if (downloadingPermitKey.value == key) {
        downloadingPermitKey.value = '';
      }
    }
  }

  Future<void> downloadPermitReport({
    required dynamic permitId,
    required String ptwNo,
  }) {
    return _downloadPermitPdf(
      permitId: permitId,
      ptwNo: ptwNo,
      endpointSuffix: 'report',
      fileSuffix: 'Certificate',
      label: 'PTW Report',
      toastColor: const Color(0xFF047857),
      toastIcon: Icons.file_download_outlined,
    );
  }

  Future<void> downloadTbtAttendanceReport({
    required dynamic permitId,
    required String ptwNo,
  }) {
    return _downloadPermitPdf(
      permitId: permitId,
      ptwNo: ptwNo,
      endpointSuffix: 'tbt-attendance-report',
      fileSuffix: 'TBT_Report',
      label: 'TBT Attendance',
      toastColor: const Color(0xFF6D28D9),
      toastIcon: Icons.people_outline_rounded,
    );
  }

  // ─── Request Permit Closure ─────────────────────────────────
  var isSubmittingClosure = false.obs;
  var lastClosureError = ''.obs;

  Future<bool> requestPermitClosure({
    required dynamic permitId,
    Uint8List? signatureBytes,
    String? remarks,
    bool consentAccepted = true,
  }) async {
    if (permitId == null) return false;
    try {
      isSubmittingClosure.value = true;
      lastClosureError.value = '';
      final token = await ApiServices.accessToken();
      final url = "${ApplicationUrl.baseUrlCheckList}permits/$permitId/action/";
      debugPrint("Requesting Permit Closure at URL: $url");

      String? signatureDataUrl;
      if (signatureBytes != null && signatureBytes.isNotEmpty) {
        try {
          final compressed = await FlutterImageCompress.compressWithList(
            signatureBytes,
            minWidth: 600,
            minHeight: 400,
            quality: 80,
            format: CompressFormat.png,
          );
          final bytesToEncode =
              compressed.isNotEmpty ? compressed : signatureBytes;
          final sigBase64 = base64Encode(bytesToEncode);
          signatureDataUrl = 'data:image/png;base64,$sigBase64';
        } catch (_) {
          final sigBase64 = base64Encode(signatureBytes);
          signatureDataUrl = 'data:image/png;base64,$sigBase64';
        }
      }

      final Map<String, dynamic> payload = {
        "action": "request_closure",
        "remarks": (remarks != null && remarks.trim().isNotEmpty)
            ? remarks.trim()
            : '',
        if (signatureDataUrl != null) "signature": signatureDataUrl,
        "consent_accepted": consentAccepted,
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json, text/plain, */*',
        },
        body: jsonEncode(payload),
      );

      debugPrint("Request Closure Status: ${response.statusCode}");
      debugPrint("Request Closure Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        refreshPermits(refreshWorkflow: true, isSilent: true);
        return true;
      } else {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            lastClosureError.value = decoded['message']?.toString() ??
                decoded['error']?.toString() ??
                decoded['detail']?.toString() ??
                'Failed to request closure (${response.statusCode})';
          }
        } catch (_) {
          lastClosureError.value =
              'Failed to request closure (${response.statusCode})';
        }
        return false;
      }
    } catch (e) {
      debugPrint("Error requesting permit closure: $e");
      lastClosureError.value = e.toString();
      return false;
    } finally {
      isSubmittingClosure.value = false;
    }
  }

  String _formatPermitTime12h(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return '';
    if (RegExp(r'(AM|PM)$', caseSensitive: false).hasMatch(s)) {
      return s;
    }

    int? hour;
    int? minute;

    final parsedDt = DateTime.tryParse(s);
    if (parsedDt != null) {
      final local = parsedDt.toLocal();
      hour = local.hour;
      minute = local.minute;
    } else {
      final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(s);
      if (match != null) {
        hour = int.tryParse(match.group(1) ?? '');
        minute = int.tryParse(match.group(2) ?? '');
      }
    }

    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return s;
    }
    final period = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final mStr = minute.toString().padLeft(2, '0');
    return '$h12:$mStr $period';
  }

  DateTime? _resolveEndDateTime({
    required Map<String, dynamic> item,
    required String rawEndTime,
  }) {
    final directValidTo = (item['valid_to'] ??
            item['end_datetime'] ??
            item['expires_at'] ??
            '')
        .toString()
        .trim();
    if (directValidTo.isNotEmpty) {
      final parsedValidTo = DateTime.tryParse(directValidTo);
      if (parsedValidTo != null &&
          (directValidTo.contains('T') || directValidTo.contains(':'))) {
        return parsedValidTo.toLocal();
      }
    }

    if (rawEndTime.isEmpty) return null;

    final parsedEnd = DateTime.tryParse(rawEndTime);
    if (parsedEnd != null) {
      return parsedEnd.toLocal();
    }

    final timeMatch = RegExp(
      r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?',
      caseSensitive: false,
    ).firstMatch(rawEndTime);
    if (timeMatch == null) return null;
    int? hour = int.tryParse(timeMatch.group(1) ?? '');
    final int? minute = int.tryParse(timeMatch.group(2) ?? '');
    final String? amPm = timeMatch.group(3)?.toUpperCase();
    if (hour == null || minute == null) return null;

    if (amPm == 'PM' && hour < 12) hour += 12;
    if (amPm == 'AM' && hour == 12) hour = 0;

    final baseStr = (item['valid_to'] ??
            item['issued_at'] ??
            item['created_at'] ??
            '')
        .toString()
        .trim();
    final baseDt = DateTime.tryParse(baseStr)?.toLocal();
    if (baseDt == null) return null;

    return DateTime(baseDt.year, baseDt.month, baseDt.day, hour, minute);
  }

  bool _computeIsOverdue({
    required Map<String, dynamic> item,
    required String currentStatus,
    required String rawEndTime,
  }) {
    if (item['is_overdue'] is bool) return item['is_overdue'] as bool;
    if (item['overdue'] is bool) return item['overdue'] as bool;
    if (currentStatus == 'closed' ||
        currentStatus == 'rejected' ||
        currentStatus == 'cancelled') {
      return false;
    }
    final endDt = _resolveEndDateTime(item: item, rawEndTime: rawEndTime);
    if (endDt == null) return false;
    return DateTime.now().isAfter(endDt);
  }

  String _computeRemainingTimeDisplay({
    required Map<String, dynamic> item,
    required String currentStatus,
    required String rawEndTime,
    required bool isOverdue,
  }) {
    if (isOverdue) return '';
    if (currentStatus == 'closed' ||
        currentStatus == 'rejected' ||
        currentStatus == 'cancelled' ||
        currentStatus == 'draft') {
      return '';
    }

    final apiRemaining = (item['remaining_time_display'] ??
            item['time_remaining_display'] ??
            item['remaining_time'] ??
            item['time_remaining'] ??
            '')
        .toString()
        .trim();
    if (apiRemaining.isNotEmpty && apiRemaining.toLowerCase() != 'null') {
      if (apiRemaining.toLowerCase().contains('remaining') ||
          apiRemaining.toLowerCase().contains('overdue')) {
        return apiRemaining;
      }
      return '$apiRemaining remaining';
    }

    final endDt = _resolveEndDateTime(item: item, rawEndTime: rawEndTime);
    if (endDt == null) return '';

    final diff = endDt.difference(DateTime.now());
    if (diff.isNegative || diff.inSeconds <= 0) return '';

    final totalMinutes = diff.inMinutes;
    if (totalMinutes < 1) {
      return '< 1m remaining';
    }

    final days = totalMinutes ~/ (24 * 60);
    final hours = (totalMinutes % (24 * 60)) ~/ 60;
    final minutes = totalMinutes % 60;

    if (days > 0) {
      return hours > 0
          ? '${days}d ${hours}h remaining'
          : '${days}d remaining';
    }
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}m remaining';
    }
    if (hours > 0) {
      return '${hours}h remaining';
    }
    return '${minutes}m remaining';
  }
}
