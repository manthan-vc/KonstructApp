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
import 'package:image_picker/image_picker.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/apiServices/api_services.dart';
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../safePermitController.dart';

class RaiseSafePermitDetailsController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  var permitDetail = Rxn<Map<String, dynamic>>();
  var tbtAttendanceData = Rxn<Map<String, dynamic>>();
  final templateQuestionsMap = <String, String>{}.obs;
  final templateQuestionsOrdered = <String>[].obs;
  final templateQuestionMetaMap = <String, Map<String, dynamic>>{}.obs;
  final templateQuestionMetaOrdered = <Map<String, dynamic>>[].obs;

  dynamic currentPermitId;

  // Resubmission responses state for rejected questions (keyed by String qId)
  final resubmissionComments = <String, String>{}.obs;
  final resubmissionAnswers = <String, String>{}.obs;

  // ─── Current Logged-in User Profile State ────────────────────
  var loggedInFullName = ''.obs;
  var loggedInUserName = ''.obs;
  var loggedInFirstName = ''.obs;
  var loggedInLastName = ''.obs;
  var loggedInUserId = Rxn<int>();
  var loggedInRoles = <String>[].obs;
  var loggedInGroups = <String>[].obs;
  var isSafetyOfficer = false.obs;
  var authToken = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadCurrentUserInfo();
  }

  Future<void> loadCurrentUserInfo() async {
    try {
      final token = await ApiServices.accessToken();
      authToken.value = token;
      if (token.isNotEmpty) {
        final decoded = JwtDecoder.decode(token);
        final fn = (decoded['first_name'] ?? '').toString().trim();
        final ln = (decoded['last_name'] ?? '').toString().trim();
        loggedInFirstName.value = fn;
        loggedInLastName.value = ln;

        final fullName = (decoded['full_name'] ?? decoded['name'] ?? '$fn $ln')
            .toString()
            .trim();
        loggedInFullName.value = fullName;

        final un = (decoded['username'] ?? '').toString().trim();
        loggedInUserName.value = un;

        loggedInUserId.value =
            int.tryParse(decoded['user_id']?.toString() ?? '');

        final r = decoded['roles'];
        if (r is List) {
          loggedInRoles.value = r.map((e) => e.toString().trim()).toList();
        }

        final List<String> grps = [];
        final g = decoded['groups'];
        if (g is List) {
          for (final item in g) {
            if (item is Map) {
              if (item['name'] != null)
                grps.add(item['name'].toString().trim());
              if (item['code'] != null)
                grps.add(item['code'].toString().trim());
            } else if (item != null) {
              grps.add(item.toString().trim());
            }
          }
        }
        final pg = decoded['primary_group'];
        if (pg is Map) {
          if (pg['name'] != null) grps.add(pg['name'].toString().trim());
          if (pg['code'] != null) grps.add(pg['code'].toString().trim());
        }
        loggedInGroups.value = grps;

        isSafetyOfficer.value = decoded['is_safetyOfficer'] == true ||
            decoded['is_safety_officer'] == true;
      }
    } catch (e) {
      debugPrint("Error loading user info in controller: $e");
    }

    if (loggedInUserName.value.isEmpty) {
      loggedInUserName.value = await LocalPreference.getUserName();
    }
    if (loggedInRoles.isEmpty) {
      final r = await LocalPreference.getRole();
      if (r.isNotEmpty) loggedInRoles.add(r);
      final rList = await LocalPreference.getRoleList();
      if (rList != null) loggedInRoles.addAll(rList);
    }
    if (loggedInUserId.value == null) {
      final uid = await LocalPreference.getUserID();
      if (uid > 0) loggedInUserId.value = uid;
    }

    try {
      final proj = await LocalPreference.getSelectedProject();
      if (proj?.projectName != null && proj!.projectName!.trim().isNotEmpty) {
        loadedProjectName.value = proj.projectName!.trim();
      }
    } catch (_) {}
  }

  var loadedProjectName = ''.obs;
  var isSavingTbt = false.obs;
  var lastTbtError = ''.obs;

  // ─── Reaction / Review State ─────────────────────────────────
  final questionRemarks = <dynamic, String>{}.obs;
  final questionPhotos = <dynamic, List<File>>{}.obs;
  var isSubmittingAction = false.obs;
  var lastActionError = ''.obs;
  var showRejectRemarkHighlight = false.obs;
  var closureOverallRemarks = ''.obs;
  final closureReviewPhotos = <File>[].obs;
  var showClosureRejectHighlight = false.obs;

  Future<void> fetchPermitDetails(dynamic permitId) async {
    if (permitId == null) return;
    final bool isDifferentPermit =
        currentPermitId?.toString() != permitId.toString();
    currentPermitId = permitId;

    if (isDifferentPermit) {
      questionRemarks.clear();
      questionPhotos.clear();
      resubmissionComments.clear();
      resubmissionAnswers.clear();
      showRejectRemarkHighlight.value = false;
      closureOverallRemarks.value = '';
      closureReviewPhotos.clear();
      showClosureRejectHighlight.value = false;
      permitDetail.value = null;
    }

    try {
      if (permitDetail.value == null) {
        isLoading.value = true;
      }
      errorMessage.value = "";

      if (authToken.value.isEmpty) {
        await loadCurrentUserInfo();
      }

      final detailUrl = "${ApplicationUrl.baseUrlCheckList}permits/$permitId/";
      final tbtUrl =
          "${ApplicationUrl.baseUrlCheckList}permits/$permitId/tbt-attendance/";
      debugPrint("Fetching Permit Details & TBT in parallel from: $detailUrl");

      final responses = await Future.wait([
        getHttp(detailUrl),
        getHttp(tbtUrl),
      ]);

      final response = responses[0];
      final tbtResponse = responses[1];

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if (parsed is Map<String, dynamic>) {
          permitDetail.value = parsed;
        } else if (parsed is Map) {
          permitDetail.value = Map<String, dynamic>.from(parsed);
        }
      } else {
        errorMessage.value =
            "Failed to load permit details (${response.statusCode})";
      }

      if (tbtResponse.statusCode == 200) {
        final parsed = jsonDecode(tbtResponse.body);
        if (parsed is Map<String, dynamic>) {
          tbtAttendanceData.value = parsed;
        } else if (parsed is Map) {
          tbtAttendanceData.value = Map<String, dynamic>.from(parsed);
        }
      }

      templateQuestionsMap.clear();
      templateQuestionsOrdered.clear();
      templateQuestionMetaMap.clear();
      templateQuestionMetaOrdered.clear();
      if (permitDetail.value != null) {
        _indexTemplateQuestionsFromMap(permitDetail.value!);
        final bool needsTemplateLookup = checklistResponses.any((item) {
          if (item is! Map) return false;
          final map = Map<String, dynamic>.from(item);
          return _extractInlineQuestionText(map).isEmpty &&
              _lookupTemplateQuestionText(map).isEmpty;
        });
        if (needsTemplateLookup) {
          await _fetchAndIndexTemplateQuestions();
        }
      }
    } catch (e, stackTrace) {
      debugPrint("Error fetching permit details: $e");
      debugPrint("StackTrace: $stackTrace");
      errorMessage.value = "Failed to load permit details: $e";
    } finally {
      isLoading.value = false;
    }
  }

  String _extractInlineQuestionText(Map<String, dynamic> itemMap) {
    for (final key in [
      'question_text',
      'question_title',
      'question',
      'title',
      'text',
      'label',
      'name',
    ]) {
      final raw = itemMap[key];
      if (raw is String) {
        final trimmed = raw.trim();
        if (trimmed.isNotEmpty && trimmed.toLowerCase() != 'null') {
          return trimmed;
        }
      }
    }
    final detail = itemMap['question_detail'];
    if (detail is Map) {
      for (final key in ['question', 'text', 'title', 'name', 'question_text']) {
        final raw = detail[key]?.toString().trim() ?? '';
        if (raw.isNotEmpty && raw.toLowerCase() != 'null') {
          return raw;
        }
      }
    }
    return '';
  }

  String _lookupTemplateQuestionText(Map<String, dynamic> itemMap) {
    for (final key in ['question_id', 'template_question_id', 'q_id', 'id', 'key']) {
      final rawId = itemMap[key]?.toString().trim() ?? '';
      if (rawId.isNotEmpty &&
          rawId.toLowerCase() != 'null' &&
          templateQuestionsMap.containsKey(rawId)) {
        return templateQuestionsMap[rawId]!;
      }
    }
    return '';
  }

  String getQuestionText(Map<String, dynamic> itemMap, int index) {
    final inlineText = _extractInlineQuestionText(itemMap);
    if (inlineText.isNotEmpty) return inlineText;

    final mappedText = _lookupTemplateQuestionText(itemMap);
    if (mappedText.isNotEmpty) return mappedText;

    if (templateQuestionsOrdered.length == checklistResponses.length &&
        index >= 0 &&
        index < templateQuestionsOrdered.length) {
      final orderedText = templateQuestionsOrdered[index].trim();
      if (orderedText.isNotEmpty) return orderedText;
    }

    return 'Question #${index + 1}';
  }

  List<String> _parseOptionsList(dynamic rawOptions) {
    if (rawOptions is! List) return [];
    return rawOptions
        .map<String>((e) {
          if (e is Map) {
            return (e['value'] ??
                    e['name'] ??
                    e['label'] ??
                    e['title'] ??
                    e['text'] ??
                    '')
                .toString()
                .trim();
          }
          return e.toString().trim();
        })
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Map<String, dynamic>? _lookupTemplateQuestionMeta(
      Map<String, dynamic> itemMap, int index) {
    for (final key
        in ['question_id', 'template_question_id', 'q_id', 'id', 'key']) {
      final rawId = itemMap[key]?.toString().trim() ?? '';
      if (rawId.isNotEmpty &&
          rawId.toLowerCase() != 'null' &&
          templateQuestionMetaMap.containsKey(rawId)) {
        return templateQuestionMetaMap[rawId];
      }
    }
    if (templateQuestionMetaOrdered.length == checklistResponses.length &&
        index >= 0 &&
        index < templateQuestionMetaOrdered.length) {
      return templateQuestionMetaOrdered[index];
    }
    return null;
  }

  String getQuestionInputType(Map<String, dynamic> itemMap, int index) {
    final detail = itemMap['question_detail'];
    final direct = (itemMap['input_type'] ??
            itemMap['type'] ??
            (detail is Map
                ? (detail['input_type'] ?? detail['type'])
                : null) ??
            '')
        .toString()
        .trim()
        .toLowerCase();
    if (direct.isNotEmpty && direct != 'null') return direct;

    final meta = _lookupTemplateQuestionMeta(itemMap, index);
    final metaType =
        (meta?['input_type'] ?? '').toString().trim().toLowerCase();
    if (metaType.isNotEmpty && metaType != 'null') return metaType;
    return 'single_choice';
  }

  List<String> getQuestionOptions(Map<String, dynamic> itemMap, int index) {
    final detail = itemMap['question_detail'];
    final direct = _parseOptionsList(
        itemMap['options'] ?? (detail is Map ? detail['options'] : null));
    if (direct.isNotEmpty) return direct;

    final meta = _lookupTemplateQuestionMeta(itemMap, index);
    final metaOpts = meta?['options'];
    if (metaOpts is List<String> && metaOpts.isNotEmpty) {
      return metaOpts;
    }
    return const ['YES', 'NO', 'N/A'];
  }

  void _indexTemplateQuestionsFromMap(Map<String, dynamic> src) {
    void addEntry(
      dynamic idVal,
      dynamic keyVal,
      String text, {
      String? inputType,
      List<String>? options,
    }) {
      final cleanText = text.trim();
      if (cleanText.isEmpty || cleanText.toLowerCase() == 'null') return;
      final cleanType = (inputType ?? '').trim().toLowerCase();
      final cleanOptions = (options ?? const <String>[])
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final meta = <String, dynamic>{
        if (cleanType.isNotEmpty && cleanType != 'null')
          'input_type': cleanType,
        if (cleanOptions.isNotEmpty) 'options': cleanOptions,
      };
      final idStr = idVal?.toString().trim() ?? '';
      if (idStr.isNotEmpty && idStr.toLowerCase() != 'null') {
        templateQuestionsMap.putIfAbsent(idStr, () => cleanText);
        if (meta.isNotEmpty) {
          templateQuestionMetaMap.putIfAbsent(idStr, () => meta);
        }
      }
      final keyStr = keyVal?.toString().trim() ?? '';
      if (keyStr.isNotEmpty && keyStr.toLowerCase() != 'null') {
        templateQuestionsMap.putIfAbsent(keyStr, () => cleanText);
        if (meta.isNotEmpty) {
          templateQuestionMetaMap.putIfAbsent(keyStr, () => meta);
        }
      }
      if (!templateQuestionsOrdered.contains(cleanText)) {
        templateQuestionsOrdered.add(cleanText);
        templateQuestionMetaOrdered.add(meta);
      }
    }

    try {
      final model = SafetyQuestionModel.fromJson(src);
      for (final q in model.questions ?? <Questions>[]) {
        addEntry(
          q.id,
          q.key,
          q.text ?? q.question ?? '',
          inputType: (q.rawJson?['input_type'] ?? q.inputType ?? q.type)
              ?.toString(),
          options: q.options,
        );
      }
    } catch (_) {}

    void scanList(dynamic list) {
      if (list is! List) return;
      for (final item in list) {
        if (item is Map) {
          final m = Map<String, dynamic>.from(item);
          final bool hasChildQuestions =
              m['questions'] is List || m['checklist_questions'] is List;
          if (!hasChildQuestions) {
            final text = _extractInlineQuestionText(m);
            if (text.isNotEmpty) {
              addEntry(
                m['question_id'] ?? m['template_question_id'] ?? m['id'],
                m['key'],
                text,
                inputType: (m['input_type'] ?? m['type'])?.toString(),
                options: _parseOptionsList(m['options']),
              );
            }
          }
          if (m['questions'] is List) {
            scanList(m['questions']);
          }
          if (m['checklist_questions'] is List) {
            scanList(m['checklist_questions']);
          }
        }
      }
    }

    for (final listKey in [
      'checklist_questions',
      'questions',
      'template_questions',
      'checklist_sections',
      'sections',
    ]) {
      scanList(src[listKey]);
    }
    for (final nestedKey in [
      'template_snapshot',
      'template_detail',
      'template',
      'checklist_template',
      'data',
      'result',
    ]) {
      final nested = src[nestedKey];
      if (nested is Map) {
        _indexTemplateQuestionsFromMap(Map<String, dynamic>.from(nested));
      }
    }
  }

  Future<void> _fetchAndIndexTemplateQuestions() async {
    try {
      final rawTemplate = permitDetail.value?['template_id'] ??
          (permitDetail.value?['template'] is Map
              ? (permitDetail.value?['template'] as Map)['id']
              : permitDetail.value?['template']) ??
          formData['template_id'] ??
          formData['template'];
      final int? templateId = int.tryParse(rawTemplate?.toString() ?? '');
      if (templateId == null || templateId <= 0) return;

      final url = "${ApplicationUrl.baseUrlCheckList}templates/$templateId/";
      final resp = await getHttp(url);
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map) {
          _indexTemplateQuestionsFromMap(Map<String, dynamic>.from(decoded));
        }
      }
    } catch (e) {
      debugPrint("Error loading template questions for details: $e");
    }
  }


  // ─── Convenience Getters ──────────────────────────────────────
  Map<String, dynamic> get formData {
    final raw = permitDetail.value?['form_data'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Map<String, dynamic> get location {
    final raw = formData['location'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  List<String> get providedPpes {
    final raw = formData['provided_ppes'] ?? formData['ppes'];
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    return [];
  }

  Map<String, dynamic> get gasTest {
    final raw = formData['gas_test'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Map<String, dynamic> get gasTestRows {
    final raw = gasTest['rows'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Map<String, dynamic> get isolationList {
    final raw = formData['isolation_list'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  List<dynamic> get checklistResponses {
    final raw = permitDetail.value?['checklist_response'] ??
        permitDetail.value?['checklist_responses'] ??
        permitDetail.value?['checklist'] ??
        permitDetail.value?['questions'] ??
        formData['checklist_response'] ??
        formData['checklist_responses'] ??
        formData['checklist'] ??
        formData['questions'];
    if (raw is List) return raw;
    return [];
  }

  String get ptwNo => (permitDetail.value?['ptw_display_no'] ??
          permitDetail.value?['ptw_no'] ??
          'PTW-$currentPermitId')
      .toString();

  String get templateName {
    final candidates = [
      permitDetail.value?['template_name'],
      templateMap['name'],
      templateMap['title'],
      templateMap['template_name'],
      templateSnapshotMap['name'],
      templateSnapshotMap['title'],
      templateSnapshotMap['template_name'],
      headerConfig['title'],
      headerConfig['name'],
      headerConfig['permit_type'],
      formData['template_name'],
      formData['permit_type'],
      formData['work_type'],
    ];

    for (final raw in candidates) {
      final val = raw?.toString().trim() ?? '';
      if (val.isNotEmpty && val.toLowerCase() != 'null') {
        return val;
      }
    }
    return '';
  }

  String get currentStatus =>
      (permitDetail.value?['current_status'] ?? 'Pending').toString();

  String get currentStage =>
      (permitDetail.value?['current_stage'] ?? '').toString();

  String get assignedGroup =>
      (permitDetail.value?['current_assigned_group_name'] ?? '').toString();

  String get currentlyWith {
    final raw = permitDetail.value?['currently_with'] ??
        permitDetail.value?['current_assigned_user_name'] ??
        permitDetail.value?['current_assigned_to_name'] ??
        permitDetail.value?['current_assigned_group_name'] ??
        permitDetail.value?['workflow_summary']?['current_group_name'];
    if (raw != null) {
      if (raw is Map) {
        final s = (raw['name'] ??
                raw['full_name'] ??
                raw['username'] ??
                raw['group_name'] ??
                raw['title'])
            ?.toString()
            .trim();
        if (s != null &&
            s.isNotEmpty &&
            s.toLowerCase() != 'null' &&
            s.toLowerCase() != 'none') {
          return s;
        }
      } else {
        final s = raw.toString().trim();
        if (s.isNotEmpty &&
            s.toLowerCase() != 'null' &&
            s.toLowerCase() != 'none') {
          return s;
        }
      }
    }
    return '';
  }

  bool get isCurrentlyWithLoggedInUser {
    final target = currentlyWith.trim();
    if (target.isEmpty) return false;

    final targetLower = target.toLowerCase();
    if (targetLower == 'none' ||
        targetLower == 'null' ||
        targetLower == 'closed' ||
        targetLower == 'cancelled' ||
        targetLower == 'rejected') {
      return false;
    }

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
    if (normTarget.isEmpty) return false;

    final Set<String> candidates = {};

    if (loggedInFullName.value.trim().isNotEmpty) {
      candidates.add(loggedInFullName.value.trim());
    }
    if (loggedInUserName.value.trim().isNotEmpty) {
      candidates.add(loggedInUserName.value.trim());
    }
    if (loggedInFirstName.value.trim().isNotEmpty &&
        loggedInLastName.value.trim().isNotEmpty) {
      candidates.add('${loggedInFirstName.value} ${loggedInLastName.value}');
    }
    if (loggedInFirstName.value.trim().isNotEmpty) {
      candidates.add(loggedInFirstName.value.trim());
    }
    for (final r in loggedInRoles) {
      if (r.trim().isNotEmpty) candidates.add(r.trim());
    }
    for (final g in loggedInGroups) {
      if (g.trim().isNotEmpty) candidates.add(g.trim());
    }
    if (isSafetyOfficer.value) {
      candidates.add('Safety Officer');
      candidates.add('Safety');
      candidates.add('EHS');
      candidates.add('EHS Officer');
    }

    // Check if permit has user ID matching loggedInUserId
    final assignedUserId = permitDetail.value?['current_assigned_user_id'] ??
        permitDetail.value?['current_assigned_to_id'] ??
        permitDetail.value?['assigned_to_id'] ??
        permitDetail.value?['currently_with_id'];
    if (assignedUserId != null && loggedInUserId.value != null) {
      if (assignedUserId.toString() == loggedInUserId.value.toString()) {
        return true;
      }
    }

    // Check if target matches any candidate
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

  // ─── Dynamic Workflow Permissions & Actions State ────────────
  Map<String, dynamic> get workflowPermissions {
    final wp = permitDetail.value?['workflow_permissions'];
    if (wp is Map<String, dynamic>) return wp;
    if (wp is Map) return Map<String, dynamic>.from(wp);
    return {};
  }

  bool get canApprove => workflowPermissions['can_approve'] == true;
  bool get canReject => workflowPermissions['can_reject'] == true;
  bool get canCancel => workflowPermissions['can_cancel'] == true;
  bool get canRequestClosure =>
      workflowPermissions['can_request_closure'] == true;
  bool get canEdit => workflowPermissions['can_edit'] == true;
  bool get canSubmit => workflowPermissions['can_submit'] == true;
  bool get canResubmit =>
      canSubmit ||
      (canEdit &&
          (isRejected ||
              currentStatus.toLowerCase().trim() == 'cancelled'));
  @override
  bool get isClosed => currentStatus.toLowerCase() == 'closed';
  bool get isPermitClosed => isClosed;
  bool get isIssued => currentStatus.toLowerCase() == 'issued';
  bool get isClosureInProgress {
    final s = currentStatus.toLowerCase().trim();
    return s == 'closure_in_progress' ||
        s.replaceAll('_', ' ') == 'closure in progress' ||
        s.contains('closure') ||
        s.contains('closer');
  }

  bool get isRejected =>
      currentStatus.toLowerCase().trim().contains('reject');
  bool get isCancelled => currentStatus.toLowerCase() == 'cancelled';

  bool get canReact {
    // If backend returns can_approve or can_reject flags, strictly bind to them
    if (workflowPermissions.containsKey('can_approve') ||
        workflowPermissions.containsKey('can_reject')) {
      return canApprove || canReject;
    }

    final status = currentStatus.toLowerCase().trim();
    if (status == 'closed' || status == 'cancelled' || status == 'rejected') {
      return false;
    }

    if (!isCurrentlyWithLoggedInUser) {
      return false;
    }

    return true;
  }

  bool _isCheckerCommentEntry(Map entry) {
    final roleHint = (entry['role'] ??
            entry['user_role'] ??
            entry['actor_role'] ??
            entry['actor_group_code'] ??
            entry['actor_group_name'] ??
            entry['source'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();
    if (roleHint == 'maker' ||
        roleHint == 'resubmit' ||
        roleHint == 'applicant') {
      return false;
    }
    return true;
  }

  String _extractCommentText(Map entry) {
    return (entry['comment'] ??
            entry['comment_text'] ??
            entry['checker_comment'] ??
            entry['rejection_comment'] ??
            entry['remarks'] ??
            entry['remark'] ??
            entry['text'] ??
            entry['message'] ??
            '')
        .toString()
        .trim();
  }

  void _collectCommentsFromSource(
    dynamic rawComments,
    Map<String, String> target, {
    bool requireCheckerHint = true,
  }) {
    if (rawComments is List) {
      for (final item in rawComments) {
        if (item is Map) {
          if (requireCheckerHint && !_isCheckerCommentEntry(item)) continue;
          final qId = item['question_id'] ??
              item['question'] ??
              item['checklist_question_id'] ??
              item['q_id'];
          final comment = _extractCommentText(item);
          if (qId != null && comment.isNotEmpty) {
            final key = qId.toString().trim();
            if (key.isNotEmpty) {
              target.putIfAbsent(key, () => comment);
            }
          }
        }
      }
    } else if (rawComments is Map) {
      rawComments.forEach((rawKey, rawVal) {
        final key = rawKey.toString().trim();
        if (key.isEmpty || rawVal == null) return;
        if (rawVal is String) {
          if (rawVal.trim().isNotEmpty) {
            target.putIfAbsent(key, () => rawVal.trim());
          }
        } else if (rawVal is Map) {
          if (!requireCheckerHint || _isCheckerCommentEntry(rawVal)) {
            final comment = _extractCommentText(rawVal);
            if (comment.isNotEmpty) {
              target.putIfAbsent(key, () => comment);
            }
          }
        } else if (rawVal is List) {
          for (final entry in rawVal.reversed) {
            if (entry is Map) {
              if (requireCheckerHint && !_isCheckerCommentEntry(entry)) {
                continue;
              }
              final comment = _extractCommentText(entry);
              if (comment.isNotEmpty) {
                target.putIfAbsent(key, () => comment);
                break;
              }
            } else if (entry is String && entry.trim().isNotEmpty) {
              target.putIfAbsent(key, () => entry.trim());
              break;
            }
          }
        }
      });
    }
  }

  /// Map of Checker comments per question ID (normalized String keys)
  Map<String, String> get checkerQuestionComments {
    final Map<String, String> result = {};

    // 1. Workflow logs from latest rejection action first
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs.reversed) {
        if (log is Map) {
          final action = (log['action'] ??
                  log['action_type'] ??
                  log['action_display'] ??
                  log['status_to'] ??
                  '')
              .toString()
              .toLowerCase();
          if (action.contains('reject')) {
            _collectCommentsFromSource(
              log['question_comments'] ??
                  log['comments'] ??
                  log['question_remarks'] ??
                  (log['meta'] is Map
                      ? (log['meta'] as Map)['question_comments']
                      : null),
              result,
              requireCheckerHint: true,
            );
            break;
          }
        }
      }
    }

    // 2. Top-level question_comments / checker_question_comments / form_data
    for (final rawSource in [
      permitDetail.value?['checker_question_comments'],
      permitDetail.value?['rejection_question_comments'],
      permitDetail.value?['question_comments'],
      formData['question_comments'],
    ]) {
      _collectCommentsFromSource(
        rawSource,
        result,
        requireCheckerHint: true,
      );
    }

    // 3. Per-item checker comment fields in checklistResponses
    for (final item in checklistResponses) {
      if (item is Map) {
        final qId = item['question_id'] ??
            item['id'] ??
            item['template_question_id'] ??
            item['q_id'];
        if (qId == null) continue;
        final key = qId.toString().trim();
        if (key.isEmpty) continue;

        final directComment = (item['rejection_comment'] ??
                item['rejection_remarks'] ??
                item['checker_comment'] ??
                item['checker_remarks'] ??
                item['checker_remark'] ??
                item['rejected_remark'] ??
                item['review_comment'])
            ?.toString()
            .trim();
        if (directComment != null && directComment.isNotEmpty) {
          result.putIfAbsent(key, () => directComment);
        }

        // Check nested comments/question_comments array inside checklist item
        final nested = item['question_comments'] ??
            item['comments'] ??
            item['discussion'];
        if (nested is List) {
          for (final entry in nested.reversed) {
            if (entry is Map && _isCheckerCommentEntry(entry)) {
              final text = _extractCommentText(entry);
              if (text.isNotEmpty) {
                result.putIfAbsent(key, () => text);
                break;
              }
            }
          }
        }
      }
    }

    return result;
  }

  /// Resolve the Checker Comment for a specific question item (irrespective of status)
  String getQuestionCheckerComment(
      dynamic qId, Map<String, dynamic> itemMap) {
    final direct = (itemMap['rejection_comment'] ??
            itemMap['rejection_remarks'] ??
            itemMap['checker_comment'] ??
            itemMap['checker_remarks'] ??
            itemMap['checker_remark'] ??
            itemMap['rejected_remark'] ??
            itemMap['review_comment'] ??
            '')
        .toString()
        .trim();
    if (direct.isNotEmpty) return direct;

    final map = checkerQuestionComments;
    for (final candidate in [
      qId,
      itemMap['question_id'],
      itemMap['id'],
      itemMap['template_question_id'],
      itemMap['q_id'],
    ]) {
      if (candidate == null) continue;
      final key = candidate.toString().trim();
      if (key.isNotEmpty && map.containsKey(key)) {
        final found = map[key] ?? '';
        if (found.trim().isNotEmpty) return found.trim();
      }
    }
    return '';
  }

  bool _isMakerCommentEntry(Map entry) {
    final roleHint = (entry['role'] ??
            entry['user_role'] ??
            entry['actor_role'] ??
            entry['actor_group_code'] ??
            entry['actor_group_name'] ??
            entry['source'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();
    return roleHint == 'maker' ||
        roleHint == 'resubmit' ||
        roleHint == 'applicant' ||
        roleHint.contains('maker') ||
        roleHint.contains('resubmit');
  }

  void _collectMakerCommentsFromSource(
    dynamic rawComments,
    Map<String, String> target, {
    bool requireMakerHint = true,
  }) {
    if (rawComments is List) {
      for (final item in rawComments) {
        if (item is Map) {
          if (requireMakerHint && !_isMakerCommentEntry(item)) continue;
          final qId = item['question_id'] ??
              item['question'] ??
              item['checklist_question_id'] ??
              item['q_id'];
          final comment = _extractCommentText(item);
          if (qId != null && comment.isNotEmpty) {
            final key = qId.toString().trim();
            if (key.isNotEmpty) {
              target.putIfAbsent(key, () => comment);
            }
          }
        }
      }
    } else if (rawComments is Map) {
      rawComments.forEach((rawKey, rawVal) {
        final key = rawKey.toString().trim();
        if (key.isEmpty || rawVal == null) return;
        if (rawVal is String) {
          if (!requireMakerHint && rawVal.trim().isNotEmpty) {
            target.putIfAbsent(key, () => rawVal.trim());
          }
        } else if (rawVal is Map) {
          if (!requireMakerHint || _isMakerCommentEntry(rawVal)) {
            final comment = _extractCommentText(rawVal);
            if (comment.isNotEmpty) {
              target.putIfAbsent(key, () => comment);
            }
          }
        } else if (rawVal is List) {
          for (final entry in rawVal.reversed) {
            if (entry is Map) {
              if (requireMakerHint && !_isMakerCommentEntry(entry)) continue;
              final comment = _extractCommentText(entry);
              if (comment.isNotEmpty) {
                target.putIfAbsent(key, () => comment);
                break;
              }
            }
          }
        }
      });
    }
  }

  /// Latest-cycle Maker resubmission comments per question ID
  Map<String, String> get makerResubmittedQuestionComments {
    final Map<String, String> result = {};

    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List && logs.isNotEmpty) {
      int lastRejectIdx = -1;
      for (int i = 0; i < logs.length; i++) {
        final log = logs[i];
        if (log is Map) {
          final action = (log['action'] ??
                  log['action_type'] ??
                  log['action_display'] ??
                  log['status_to'] ??
                  '')
              .toString()
              .toLowerCase();
          if (action.contains('reject')) {
            lastRejectIdx = i;
          }
        }
      }

      if (lastRejectIdx != -1) {
        for (int i = logs.length - 1; i > lastRejectIdx; i--) {
          final log = logs[i];
          if (log is Map) {
            final action = (log['action'] ??
                    log['action_type'] ??
                    log['action_display'] ??
                    log['status_to'] ??
                    '')
                .toString()
                .toLowerCase();
            if (action.contains('submit') || action.contains('resubmit')) {
              _collectMakerCommentsFromSource(
                log['question_comments'] ??
                    log['comments'] ??
                    log['question_remarks'] ??
                    (log['meta'] is Map
                        ? (log['meta'] as Map)['question_comments']
                        : null),
                result,
                requireMakerHint: false,
              );
            }
          }
        }
      }
    }

    for (final rawSource in [
      permitDetail.value?['maker_question_comments'],
      permitDetail.value?['resubmission_question_comments'],
      permitDetail.value?['question_comments'],
      formData['question_comments'],
    ]) {
      _collectMakerCommentsFromSource(
        rawSource,
        result,
        requireMakerHint: true,
      );
    }

    for (final item in checklistResponses) {
      if (item is Map) {
        final qId = item['question_id'] ??
            item['id'] ??
            item['template_question_id'] ??
            item['q_id'];
        if (qId == null) continue;
        final key = qId.toString().trim();
        if (key.isEmpty) continue;

        final directMaker = (item['resubmission_comment'] ??
                item['resubmit_comment'] ??
                item['maker_comment'] ??
                item['maker_remarks'] ??
                item['maker_response'])
            ?.toString()
            .trim();
        if (directMaker != null && directMaker.isNotEmpty) {
          result.putIfAbsent(key, () => directMaker);
        }

        final nested = item['question_comments'] ??
            item['comments'] ??
            item['discussion'];
        if (nested is List) {
          for (final entry in nested.reversed) {
            if (entry is Map && _isMakerCommentEntry(entry)) {
              final text = _extractCommentText(entry);
              if (text.isNotEmpty) {
                result.putIfAbsent(key, () => text);
                break;
              }
            }
          }
        }
      }
    }

    return result;
  }

  String getQuestionMakerComment(
      dynamic qId, Map<String, dynamic> itemMap) {
    final direct = (itemMap['resubmission_comment'] ??
            itemMap['resubmit_comment'] ??
            itemMap['maker_comment'] ??
            itemMap['maker_remarks'] ??
            itemMap['maker_response'] ??
            '')
        .toString()
        .trim();
    if (direct.isNotEmpty) return direct;

    final map = makerResubmittedQuestionComments;
    for (final candidate in [
      qId,
      itemMap['question_id'],
      itemMap['id'],
      itemMap['template_question_id'],
      itemMap['q_id'],
    ]) {
      if (candidate == null) continue;
      final key = candidate.toString().trim();
      if (key.isNotEmpty && map.containsKey(key)) {
        final found = map[key] ?? '';
        if (found.trim().isNotEmpty) return found.trim();
      }
    }
    return '';
  }

  /// True if the permit had a prior rejection and was resubmitted by Maker
  bool get hasBeenResubmittedAfterRejection {
    if (isRejected || isClosed || isCancelled || isIssued) return false;

    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List && logs.isNotEmpty) {
      int lastRejectIdx = -1;
      for (int i = 0; i < logs.length; i++) {
        final log = logs[i];
        if (log is Map) {
          final action = (log['action'] ??
                  log['action_type'] ??
                  log['action_display'] ??
                  log['status_to'] ??
                  '')
              .toString()
              .toLowerCase();
          if (action.contains('reject')) {
            lastRejectIdx = i;
          }
        }
      }
      if (lastRejectIdx != -1) {
        for (int i = lastRejectIdx + 1; i < logs.length; i++) {
          final log = logs[i];
          if (log is Map) {
            final action = (log['action'] ??
                    log['action_type'] ??
                    log['action_display'] ??
                    log['status_to'] ??
                    '')
                .toString()
                .toLowerCase();
            if (action.contains('submit') || action.contains('resubmit')) {
              return true;
            }
          }
        }
      }
    }

    if (makerResubmittedQuestionComments.isNotEmpty) return true;

    final appRej =
        int.tryParse(permitDetail.value?['approval_rejection_count']?.toString() ?? '0') ?? 0;
    final rejCount =
        int.tryParse(permitDetail.value?['rejection_count']?.toString() ?? '0') ?? 0;
    if ((appRej > 0 || rejCount > 0) && checkerQuestionComments.isNotEmpty) {
      return true;
    }

    return false;
  }

  /// Map of question IDs rejected in the latest rejection cycle
  Map<String, String> get latestCycleRejectedComments {
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List && logs.isNotEmpty) {
      for (final log in logs.reversed) {
        if (log is Map) {
          final action = (log['action'] ??
                  log['action_type'] ??
                  log['action_display'] ??
                  log['status_to'] ??
                  '')
              .toString()
              .toLowerCase();
          if (action.contains('reject')) {
            final Map<String, String> cycleMap = {};
            _collectCommentsFromSource(
              log['question_comments'] ??
                  log['comments'] ??
                  log['question_remarks'] ??
                  (log['meta'] is Map
                      ? (log['meta'] as Map)['question_comments']
                      : null),
              cycleMap,
              requireCheckerHint: true,
            );
            if (cycleMap.isNotEmpty) return cycleMap;
            break;
          }
        }
      }
    }
    return checkerQuestionComments;
  }

  /// True ONLY on Checker/reviewer side when a previously rejected question was resubmitted/resolved by Maker
  bool isQuestionResolvedForChecker(
      dynamic qId, Map<String, dynamic> itemMap) {
    if (!canReact || !hasBeenResubmittedAfterRejection) return false;

    final makerResp = getQuestionMakerComment(qId, itemMap);
    if (makerResp.isNotEmpty) return true;

    final cycleMap = latestCycleRejectedComments;
    for (final candidate in [
      qId,
      itemMap['question_id'],
      itemMap['id'],
      itemMap['template_question_id'],
      itemMap['q_id'],
    ]) {
      if (candidate == null) continue;
      final key = candidate.toString().trim();
      if (key.isNotEmpty && (cycleMap[key]?.isNotEmpty ?? false)) {
        return true;
      }
    }
    return false;
  }

  /// Rejected question comments ONLY when the permit status itself is Rejected
  Map<String, String> get rejectedQuestionComments {
    if (!isRejected) return {};
    return checkerQuestionComments;
  }

  void setResubmissionComment(dynamic qId, String comment) {
    if (qId == null) return;
    final key = qId.toString().trim();
    if (key.isEmpty) return;
    resubmissionComments[key] = comment;
    resubmissionComments.refresh();
  }

  String getResubmissionComment(dynamic qId) {
    if (qId == null) return '';
    return resubmissionComments[qId.toString().trim()] ?? '';
  }

  void setResubmissionAnswer(dynamic qId, String answer) {
    if (qId == null) return;
    final key = qId.toString().trim();
    if (key.isEmpty) return;
    resubmissionAnswers[key] = answer;
    resubmissionAnswers.refresh();
  }

  String getResubmissionAnswer(dynamic qId, String currentAnswer) {
    if (qId != null) {
      final key = qId.toString().trim();
      if (key.isNotEmpty && resubmissionAnswers.containsKey(key)) {
        return resubmissionAnswers[key]!;
      }
    }
    return currentAnswer;
  }

  String get makerSignedDate {
    // 1. Check workflow logs
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs) {
        if (log is Map) {
          final action = (log['action'] ?? '').toString().toLowerCase();
          final groupCode =
              (log['actor_group_code'] ?? '').toString().toLowerCase();
          if (action == 'submit' ||
              action == 'create' ||
              action == 'raise' ||
              groupCode.contains('maker')) {
            final sigs = log['signatures'];
            if (sigs is List && sigs.isNotEmpty && sigs[0] is Map) {
              final s = sigs[0]['signed_at_display'] ?? sigs[0]['signed_at'];
              if (s != null && s.toString().trim().isNotEmpty) {
                return s.toString().trim();
              }
            }
            final pAt = log['performed_at_display'] ?? log['performed_at'];
            if (pAt != null && pAt.toString().trim().isNotEmpty) {
              return pAt.toString().trim();
            }
          }
        }
      }
    }

    // 2. Check allWorkflowSignatures for Maker date
    for (final s in allWorkflowSignatures) {
      final role = (s['role_tag'] ?? '').toString().toLowerCase();
      if (role.contains('maker') &&
          s['date'] != null &&
          s['date'].toString().trim().isNotEmpty) {
        return s['date'].toString().trim();
      }
    }

    // 3. Fallback to action timestamps or created_at
    final at = permitDetail.value?['action_timestamps'];
    if (at is Map && at['raised_at_display'] != null) {
      return at['raised_at_display'].toString();
    }

    return permitDetail.value?['workflow_moved_at_display']?.toString() ??
        permitDetail.value?['created_at']?.toString() ??
        '';
  }

  String get applicantName => (formData['permit_applicant'] ??
          permitDetail.value?['created_by_name'] ??
          'Safety Maker')
      .toString();

  String get contractorName {
    final raw = (formData['contractor_name'] ??
            permitDetail.value?['contractor_name'] ??
            '')
        .toString()
        .trim();
    if (raw.isEmpty || raw == '-' || raw.toLowerCase() == 'null') {
      return 'Internal';
    }
    return raw;
  }

  String get scopeOfWork => (formData['scope_of_work'] ?? '').toString();

  int get workmenCount =>
      int.tryParse(formData['workmen_count']?.toString() ?? '1') ?? 1;

  List<Map<String, dynamic>> get allWorkflowSignatures {
    final List<Map<String, dynamic>> signatures = [];
    final Set<String> seenUrls = {};

    void addSig({
      required String url,
      required String title,
      required String subtitle,
      required String roleTag,
      String? date,
    }) {
      final cleanUrl = url.trim();
      if (cleanUrl.isEmpty || seenUrls.contains(cleanUrl)) return;
      seenUrls.add(cleanUrl);

      signatures.add({
        'title': title,
        'subtitle': subtitle,
        'sig_url': cleanUrl,
        'role_tag': roleTag,
        'date': date ?? '',
      });
    }

    // 1. Extract from workflow_logs (the primary real source from the API)
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs) {
        if (log is! Map) continue;
        final performedByName = (log['performed_by_name'] ?? '').toString();
        final performedAt = (log['performed_at'] ?? '').toString();
        final action = (log['action'] ?? '').toString().toLowerCase();
        final actorGroupName = (log['actor_group_name'] ?? '').toString();
        final statusTo = (log['status_to'] ?? '').toString().toLowerCase();

        final sigsList = log['signatures'];
        if (sigsList is List) {
          for (final s in sigsList) {
            if (s is! Map) continue;
            final sigUrl = (s['signature_url'] ?? s['signature'])?.toString();
            if (sigUrl == null || sigUrl.trim().isEmpty) continue;

            final actorName = (s['actor_name'] ?? performedByName).toString();
            final boxKey =
                (s['signature_box_key'] ?? '').toString().toLowerCase();
            final groupCode =
                (s['actor_group_code'] ?? actorGroupName).toString();
            final signedAt = (s['signed_at_display'] ?? performedAt).toString();

            String title = 'Authorized Signature';
            String roleTag = 'Authorized';
            String subtitle = 'Signed by $actorName';

            if (boxKey.contains('closure_maker') ||
                action == 'request_closure') {
              title = 'Closure Request Signature';
              roleTag = 'Closure Maker';
              subtitle = 'Requested by $actorName';
            } else if (boxKey.contains('closure_checker') ||
                (action == 'approve' && statusTo == 'closed')) {
              title = 'Closure Approval Signature';
              roleTag = groupCode.isNotEmpty
                  ? groupCode.replaceAll('_', ' ')
                  : 'Closure Approver';
              subtitle = 'Approved by $actorName';
            } else if (boxKey.contains('maker') || action == 'submit') {
              title = 'Maker / Applicant Signature';
              roleTag = 'Maker';
              subtitle = 'Signed by $actorName';
            } else if (boxKey.contains('checker') || action == 'approve') {
              title = groupCode.isNotEmpty
                  ? '${groupCode.replaceAll('_', ' ')} Signature'
                  : 'Checker Verification Signature';
              roleTag = groupCode.isNotEmpty
                  ? groupCode.replaceAll('_', ' ')
                  : 'Checker';
              subtitle = 'Verified by $actorName';
            } else if (action == 'reject') {
              title = 'Rejection Signature';
              roleTag = 'Rejected';
              subtitle = 'Rejected by $actorName';
            }

            if (signedAt.isNotEmpty) {
              subtitle += '  •  $signedAt';
            }

            addSig(
              url: sigUrl,
              title: title,
              subtitle: subtitle,
              roleTag: roleTag,
              date: signedAt,
            );
          }
        }
      }
    }

    // 2. Extract from top-level or form_data fallbacks if not found
    final makerSig = permitDetail.value?['maker_signature']?.toString() ??
        permitDetail.value?['maker_signature_url']?.toString() ??
        permitDetail.value?['maker_signature_path']?.toString() ??
        formData['maker_signature']?.toString();
    if (makerSig != null && makerSig.isNotEmpty) {
      addSig(
        url: makerSig,
        title: 'Maker / Applicant Signature',
        subtitle: 'Signed by $applicantName',
        roleTag: 'Maker',
      );
    }

    final checkerSig = permitDetail.value?['checker_signature']?.toString() ??
        permitDetail.value?['checker_signature_url']?.toString();
    if (checkerSig != null && checkerSig.isNotEmpty) {
      addSig(
        url: checkerSig,
        title: 'Checker Verification Signature',
        subtitle: 'Verified by Checker',
        roleTag: 'Checker',
      );
    }

    final approverSig = permitDetail.value?['approver_signature']?.toString() ??
        permitDetail.value?['approver_signature_url']?.toString();
    if (approverSig != null && approverSig.isNotEmpty) {
      addSig(
        url: approverSig,
        title: 'Approver / EHS Signature',
        subtitle: 'Approved by Safety Officer',
        roleTag: 'Approver',
      );
    }

    // 3. Top-level signatures list/map if present
    final topSigs = permitDetail.value?['signatures'];
    if (topSigs is List) {
      for (final s in topSigs) {
        if (s is Map) {
          final u =
              (s['signature_url'] ?? s['signature'] ?? s['url'])?.toString();
          if (u != null && u.isNotEmpty) {
            addSig(
              url: u,
              title: (s['title'] ?? s['name'] ?? 'Signature').toString(),
              subtitle:
                  (s['subtitle'] ?? s['signer_name'] ?? 'Signed').toString(),
              roleTag: (s['role'] ?? 'Signer').toString(),
            );
          }
        }
      }
    } else if (topSigs is Map) {
      topSigs.forEach((k, v) {
        if (v != null && v.toString().trim().isNotEmpty) {
          addSig(
            url: v.toString(),
            title: '${k.toString().toUpperCase()} Signature',
            subtitle: 'Signed',
            roleTag: k.toString().toUpperCase(),
          );
        }
      });
    }

    return signatures;
  }

  String? get makerSignatureUrl {
    final list = allWorkflowSignatures;
    for (final s in list) {
      final role = (s['role_tag'] ?? '').toString().toLowerCase();
      final title = (s['title'] ?? '').toString().toLowerCase();
      if (role == 'maker' || title.contains('maker')) {
        final u = s['sig_url']?.toString();
        if (u != null && u.trim().isNotEmpty) return u.trim();
      }
    }
    final candidates = [
      permitDetail.value?['maker_signature'],
      permitDetail.value?['maker_signature_url'],
      permitDetail.value?['maker_signature_path'],
      permitDetail.value?['applicant_signature'],
      permitDetail.value?['applicant_signature_url'],
      permitDetail.value?['signature_url'],
      permitDetail.value?['signature'],
      formData['maker_signature'],
      formData['maker_signature_url'],
      formData['applicant_signature'],
      formData['signature'],
    ];
    for (final c in candidates) {
      if (c != null && c.toString().trim().isNotEmpty) {
        return c.toString().trim();
      }
    }
    return null;
  }

  String? get checkerSignatureUrl {
    final list = allWorkflowSignatures;
    for (final s in list) {
      final role = (s['role_tag'] ?? '').toString().toLowerCase();
      final title = (s['title'] ?? '').toString().toLowerCase();
      if (role.contains('checker') ||
          role.contains('engineer') ||
          title.contains('checker')) {
        return s['sig_url']?.toString();
      }
    }
    return permitDetail.value?['checker_signature']?.toString();
  }

  String? get approverSignatureUrl {
    final list = allWorkflowSignatures;
    for (final s in list) {
      final role = (s['role_tag'] ?? '').toString().toLowerCase();
      final title = (s['title'] ?? '').toString().toLowerCase();
      if (role.contains('approver') ||
          role.contains('ehs') ||
          title.contains('approver')) {
        return s['sig_url']?.toString();
      }
    }
    return permitDetail.value?['approver_signature']?.toString();
  }

  /// Get rich photo items for a question (url, role_tag, uploader_name, date)
  List<Map<String, dynamic>> getQuestionPhotoItems(
      dynamic qId, Map<String, dynamic> itemMap) {
    final List<Map<String, dynamic>> result = [];
    final Set<String> seen = {};

    final Set<String> targetIds = {};
    if (qId != null) targetIds.add(qId.toString().trim());
    if (itemMap['id'] != null) targetIds.add(itemMap['id'].toString().trim());
    if (itemMap['question_id'] != null) {
      targetIds.add(itemMap['question_id'].toString().trim());
    }
    if (itemMap['question'] != null) {
      targetIds.add(itemMap['question'].toString().trim());
    }
    if (itemMap['checklist_question_id'] != null) {
      targetIds.add(itemMap['checklist_question_id'].toString().trim());
    }
    if (itemMap['q_id'] != null) {
      targetIds.add(itemMap['q_id'].toString().trim());
    }

    final defaultUploader =
        applicantName.isNotEmpty ? applicantName : 'Safety Maker';
    final defaultDate = makerSignedDate.isNotEmpty ? makerSignedDate : '';

    void addPhoto({
      required dynamic urlSource,
      String? roleTag,
      String? uploaderName,
      String? date,
    }) {
      if (urlSource == null) return;
      String? url;
      String? rTag = roleTag;
      String? uName = uploaderName;
      String? dt = date;

      if (urlSource is String && urlSource.trim().isNotEmpty) {
        final raw = urlSource.trim();
        if (raw.startsWith('[') && raw.endsWith(']')) {
          try {
            final parsed = jsonDecode(raw);
            if (parsed is List) {
              for (final p in parsed) {
                addPhoto(
                  urlSource: p,
                  roleTag: roleTag,
                  uploaderName: uploaderName,
                  date: date,
                );
              }
              return;
            }
          } catch (_) {}
        }
        url = raw;
      } else if (urlSource is Map) {
        final u = urlSource['image_url'] ??
            urlSource['image'] ??
            urlSource['url'] ??
            urlSource['file'] ??
            urlSource['path'] ??
            urlSource['photo'] ??
            urlSource['photo_url'] ??
            urlSource['attachment'] ??
            urlSource['attachment_url'] ??
            urlSource['media_url'] ??
            urlSource['document'];
        if (u != null && u.toString().trim().isNotEmpty) {
          url = u.toString().trim();
        }
        rTag ??= (urlSource['role'] ??
                urlSource['role_tag'] ??
                urlSource['user_role'] ??
                urlSource['actor_group_code'] ??
                urlSource['actor_group_name'])
            ?.toString();
        uName ??= (urlSource['uploaded_by_name'] ??
                urlSource['created_by_name'] ??
                urlSource['actor_name'] ??
                urlSource['user_name'] ??
                urlSource['full_name'] ??
                urlSource['name'] ??
                urlSource['uploaded_by']?['name'] ??
                urlSource['uploaded_by']?['full_name'])
            ?.toString();
        dt ??= (urlSource['created_at_display'] ??
                urlSource['signed_at_display'] ??
                urlSource['uploaded_at_display'] ??
                urlSource['uploaded_at'] ??
                urlSource['created_at'] ??
                urlSource['date'] ??
                urlSource['timestamp'])
            ?.toString();
      }

      if (url != null && url.isNotEmpty && !seen.contains(url)) {
        seen.add(url);
        result.add({
          'url': url,
          'role_tag': (rTag != null && rTag.trim().isNotEmpty)
              ? rTag.trim().toUpperCase()
              : 'MAKER',
          'uploader_name': (uName != null && uName.trim().isNotEmpty)
              ? uName.trim()
              : defaultUploader,
          'date':
              (dt != null && dt.trim().isNotEmpty) ? dt.trim() : defaultDate,
        });
      }
    }

    bool matchesQuestion(dynamic img) {
      if (img is! Map) return false;
      final candidates = [
        img['question_id'],
        img['question'],
        img['checklist_question_id'],
        img['checklist_question'],
        img['q_id'],
        img['id'],
        img['question_number'],
      ];
      for (final c in candidates) {
        if (c != null && targetIds.contains(c.toString().trim())) return true;
      }
      return false;
    }

    // 1. Check itemMap itself
    for (final key in [
      'photos',
      'photo',
      'files',
      'file',
      'images',
      'image',
      'uploaded_images',
      'review_photos',
      'attachments',
      'attachment',
      'media',
      'image_url',
      'photo_url',
      'checker_photos',
      'maker_photos',
    ]) {
      final v = itemMap[key];
      if (v is List) {
        for (final item in v) {
          addPhoto(urlSource: item);
        }
      } else if (v != null) {
        addPhoto(urlSource: v);
      }
    }

    // 2. Check top-level checklist_images or attachments matching question IDs
    for (final key in [
      'checklist_images',
      'checklist_photos',
      'photos',
      'attachments',
      'images',
    ]) {
      final list = permitDetail.value?[key];
      if (list is List) {
        for (final img in list) {
          if (matchesQuestion(img)) {
            addPhoto(urlSource: img);
          } else if (targetIds.isEmpty && img is! Map) {
            addPhoto(urlSource: img);
          }
        }
      }
    }

    // 3. Check form_data checklist_images
    for (final key in [
      'checklist_images',
      'checklist_photos',
      'photos',
      'attachments',
      'images',
    ]) {
      final fdImages = formData[key];
      if (fdImages is List) {
        for (final img in fdImages) {
          if (matchesQuestion(img)) {
            addPhoto(urlSource: img);
          }
        }
      }
    }

    // 4. Check workflow_logs
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs) {
        if (log is Map) {
          final actorName = (log['performed_by_name'] ?? '').toString();
          final actorRole =
              (log['actor_group_code'] ?? log['actor_group_name'] ?? 'MAKER')
                  .toString();
          final logDate = (log['performed_at'] ?? '').toString();

          for (final imgKey in [
            'checklist_images',
            'images',
            'photos',
            'attachments',
            'uploaded_images',
          ]) {
            final logImgs = log[imgKey];
            if (logImgs is List) {
              for (final img in logImgs) {
                if (matchesQuestion(img)) {
                  addPhoto(
                    urlSource: img,
                    roleTag: actorRole,
                    uploaderName: actorName,
                    date: logDate,
                  );
                }
              }
            }
          }
        }
      }
    }

    return result;
  }

  List<String> getPhotosForQuestion(dynamic qId, Map<String, dynamic> itemMap) {
    return getQuestionPhotoItems(qId, itemMap)
        .map((e) => e['url'] as String)
        .toList();
  }

  List<String> get generalAttachments {
    final List<String> result = [];
    final Set<String> seen = {};

    void addUrl(dynamic val) {
      if (val == null) return;
      if (val is String && val.trim().isNotEmpty) {
        final s = val.trim();
        if (!seen.contains(s)) {
          seen.add(s);
          result.add(s);
        }
      } else if (val is Map) {
        final u = val['image_url'] ??
            val['image'] ??
            val['url'] ??
            val['file'] ??
            val['path'];
        if (u != null && u.toString().trim().isNotEmpty) {
          final s = u.toString().trim();
          if (!seen.contains(s)) {
            seen.add(s);
            result.add(s);
          }
        }
      }
    }

    final att = permitDetail.value?['attachments'];
    if (att is List) {
      for (final a in att) {
        addUrl(a);
      }
    }

    final chkImgs = permitDetail.value?['checklist_images'];
    if (chkImgs is List) {
      for (final ci in chkImgs) {
        addUrl(ci);
      }
    }

    return result;
  }

  Map<String, dynamic> get templateSnapshotMap {
    final raw = permitDetail.value?['template_snapshot'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Map<String, dynamic> get templateMap {
    final raw = permitDetail.value?['template'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  Map<String, dynamic> get headerConfig {
    final raw = templateSnapshotMap['header_config'] ?? templateMap['header_config'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  String _pickPermitMeta(List<String> keys) {
    for (final map in [templateSnapshotMap, templateMap, formData]) {
      for (final k in keys) {
        final val = map[k]?.toString().trim() ?? '';
        if (val.isNotEmpty && val.toLowerCase() != 'null') {
          return val;
        }
      }
    }
    return '-';
  }

  String get permitFormatNo => _pickPermitMeta(['format_no']);

  String get permitRevisionNo => _pickPermitMeta(['revision_no']);

  String get permitIssuedDateText =>
      _pickPermitMeta(['issued_date_text', 'issued_date']);

  String get permitRefNo => _pickPermitMeta(['ref_no']);

  String get projectName {
    final p = permitDetail.value?['project'];
    final raw = (tbtSheet['project_name'] ??
            permitDetail.value?['project_name'] ??
            (p is Map ? p['name'] : null) ??
            formData['project_name'] ??
            formData['project'] ??
            loadedProjectName.value)
        .toString()
        .trim();
    return raw;
  }

  bool get isFirstQuestionRejected {
    if (!isRejected || checklistResponses.isEmpty) return false;
    final first = checklistResponses.first;
    if (first is! Map) return false;
    final firstMap = Map<String, dynamic>.from(first);
    final firstQId = firstMap['question_id'] ?? firstMap['id'];
    return getQuestionCheckerComment(firstQId, firstMap).isNotEmpty;
  }

  Map<String, dynamic> get tbtSheet {
    final tbtMap = tbtAttendanceData.value;
    final tbtDataMap = tbtMap?['data'] is Map ? tbtMap!['data'] as Map : null;
    final detailTbt = permitDetail.value?['tbt_attendance'] is Map
        ? permitDetail.value!['tbt_attendance'] as Map
        : null;
    final formTbt =
        formData['tbt_attendance'] is Map ? formData['tbt_attendance'] as Map : null;

    final raw = tbtMap?['sheet'] ??
        tbtDataMap?['sheet'] ??
        detailTbt?['sheet'] ??
        permitDetail.value?['tbt_sheet'] ??
        formTbt?['sheet'] ??
        ((tbtMap != null &&
                (tbtMap.containsKey('format_no') ||
                    tbtMap.containsKey('date_of_training') ||
                    tbtMap.containsKey('topic')))
            ? tbtMap
            : null);
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  List<dynamic> get tbtRows {
    final tbtMap = tbtAttendanceData.value;
    final tbtDataMap = tbtMap?['data'] is Map ? tbtMap!['data'] as Map : null;
    final detailTbt = permitDetail.value?['tbt_attendance'] is Map
        ? permitDetail.value!['tbt_attendance'] as Map
        : null;
    final formTbt =
        formData['tbt_attendance'] is Map ? formData['tbt_attendance'] as Map : null;

    final raw = tbtMap?['rows'] ??
        tbtDataMap?['rows'] ??
        tbtMap?['attendees'] ??
        detailTbt?['rows'] ??
        permitDetail.value?['tbt_rows'] ??
        formTbt?['rows'];
    if (raw is List) return raw;
    return [];
  }

  // ─── Reaction Handlers ───────────────────────────────────────
  void setQuestionRemark(dynamic qId, String remark) {
    if (qId == null) return;
    questionRemarks[qId] = remark;
    if (remark.trim().isNotEmpty && showRejectRemarkHighlight.value) {
      showRejectRemarkHighlight.value = false;
    }
    questionRemarks.refresh();
  }

  String getQuestionRemark(dynamic qId) {
    return questionRemarks[qId] ?? '';
  }

  Future<void> pickReviewPhoto(dynamic qId, ImageSource source) async {
    if (qId == null) return;
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image != null) {
        final currentList = List<File>.from(questionPhotos[qId] ?? []);
        currentList.add(File(image.path));
        questionPhotos[qId] = currentList;
        questionPhotos.refresh();
      }
    } catch (e) {
      debugPrint("Error picking review photo: $e");
    }
  }

  String _formatClosureLogTimestamp(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return '';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return trimmed;
    final local = parsed.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final yyyy = local.year.toString();
    final hour24 = local.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final min = local.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    return '$dd/$mm/$yyyy • ${hour12.toString().padLeft(2, '0')}:$min $period';
  }

  /// Extracts Maker Closure Request & prior closure-stage remarks from workflow_logs
  List<Map<String, String>> get closurePriorRemarks {
    final List<Map<String, String>> items = [];
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs) {
        if (log is! Map) continue;
        final action = (log['action'] ?? '').toString().toLowerCase().trim();
        final statusTo =
            (log['status_to'] ?? '').toString().toLowerCase().trim();
        final statusFrom =
            (log['status_from'] ?? '').toString().toLowerCase().trim();
        final stageType = (log['stage_type'] ?? log['phase'] ?? '')
            .toString()
            .toLowerCase()
            .trim();
        final bool isClosureLog = action == 'request_closure' ||
            action.contains('closure') ||
            statusTo.contains('closure') ||
            statusFrom.contains('closure') ||
            stageType.contains('closure');
        if (!isClosureLog) continue;

        final remark = (log['remarks'] ??
                log['remark'] ??
                log['comment'] ??
                log['comments'] ??
                '')
            .toString()
            .trim();
        if (remark.isEmpty && action != 'request_closure') continue;

        final actor = (log['performed_by_name'] ??
                log['actor_name'] ??
                log['user_name'] ??
                applicantName)
            .toString()
            .trim();
        final groupName =
            (log['actor_group_name'] ?? log['actor_group_code'] ?? '')
                .toString()
                .trim();
        final String badge = action == 'request_closure'
            ? 'Closure Requested By / Maker'
            : (groupName.isNotEmpty
                ? groupName.replaceAll('_', ' ')
                : (action == 'reject'
                    ? 'Closure Rejected'
                    : (action == 'approve'
                        ? 'Closure Approved'
                        : 'Closure Update')));
        final rawTime = (log['performed_at_display'] ??
                log['signed_at_display'] ??
                log['performed_at'] ??
                log['created_at'] ??
                '')
            .toString();

        items.add({
          'actor': actor.isNotEmpty ? actor : 'Maker',
          'badge': badge,
          'time': _formatClosureLogTimestamp(rawTime),
          'remark': remark.isNotEmpty ? remark : 'Closure requested by Maker.',
          'action': action,
        });
      }
    }

    if (items.isEmpty) {
      final fallbackRemark = (permitDetail.value?['closure_remarks'] ??
              permitDetail.value?['closure_request_remarks'] ??
              permitDetail.value?['remarks'] ??
              '')
          .toString()
          .trim();
      final fallbackActor =
          (permitDetail.value?['closure_requested_by_name'] ?? applicantName)
              .toString()
              .trim();
      final fallbackTime = (permitDetail.value?['closure_requested_at_display'] ??
              permitDetail.value?['closure_requested_at'] ??
              '')
          .toString();
      if (fallbackRemark.isNotEmpty || isClosureInProgress) {
        items.add({
          'actor': fallbackActor.isNotEmpty ? fallbackActor : 'Maker',
          'badge': 'Closure Requested By / Maker',
          'time': _formatClosureLogTimestamp(fallbackTime),
          'remark': fallbackRemark.isNotEmpty
              ? fallbackRemark
              : 'Closure requested by Maker.',
          'action': 'request_closure',
        });
      }
    }

    return items;
  }

  void setClosureOverallRemarks(String value) {
    closureOverallRemarks.value = value;
    if (value.trim().isNotEmpty && showClosureRejectHighlight.value) {
      showClosureRejectHighlight.value = false;
    }
  }

  Future<void> pickClosurePhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (image != null) {
        closureReviewPhotos.add(File(image.path));
        closureReviewPhotos.refresh();
      }
    } catch (e) {
      debugPrint("Error picking closure photo: $e");
    }
  }

  void removeClosurePhoto(int index) {
    if (index >= 0 && index < closureReviewPhotos.length) {
      closureReviewPhotos.removeAt(index);
      closureReviewPhotos.refresh();
    }
  }

  void removeReviewPhoto(dynamic qId, int index) {
    if (qId == null || !questionPhotos.containsKey(qId)) return;
    final currentList = List<File>.from(questionPhotos[qId] ?? []);
    if (index >= 0 && index < currentList.length) {
      currentList.removeAt(index);
      questionPhotos[qId] = currentList;
      questionPhotos.refresh();
    }
  }

  Future<Uint8List> compressImageBytes(Uint8List bytes) async {
    try {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 600,
        minHeight: 400,
        quality: 80,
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

  Future<bool> submitPermitAction({
    required String action,
    required Uint8List signatureBytes,
    String? overallRemarks,
  }) async {
    if (currentPermitId == null) return false;

    try {
      isSubmittingAction.value = true;
      lastActionError.value = '';

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/action/";
      debugPrint("Submitting Permit Action to URL: $url ($action)");

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json, text/plain, */*',
      });

      // 1. Resolve user / actor full name from state or preferences
      String cleanActorName = loggedInFullName.value.trim();
      if (cleanActorName.isEmpty) {
        cleanActorName = loggedInUserName.value.trim();
      }
      if (cleanActorName.isEmpty) {
        cleanActorName = await LocalPreference.getUserName();
      }
      if (cleanActorName.isEmpty) {
        cleanActorName = 'Safety Checker';
      }

      // 2. Action, remarks and consent
      final resolvedRemarks = overallRemarks?.trim() ??
          (isClosureInProgress ? closureOverallRemarks.value.trim() : '');
      request.fields['action'] = action.toLowerCase().trim();
      request.fields['remarks'] = resolvedRemarks;
      request.fields['consent_accepted'] = 'true';

      // 3. Signature: base64 Data URL (matches web app canvas.toDataURL())
      final compressedSig = await compressImageBytes(signatureBytes);
      final sigBase64 = base64Encode(compressedSig);
      request.fields['signature'] = 'data:image/png;base64,$sigBase64';

      // 4. form_data: JSON string of permit form_data
      if (formData.isNotEmpty) {
        request.fields['form_data'] = jsonEncode(formData);
      }

      // 5. actor_name & user_name
      request.fields['actor_name'] = cleanActorName;
      request.fields['user_name'] = cleanActorName;

      // 6. question_comments
      final List<Map<String, dynamic>> commentsList = [];
      questionRemarks.forEach((rawQId, comment) {
        if (comment.trim().isNotEmpty) {
          final int? qIdInt = int.tryParse(rawQId.toString());
          final qId = qIdInt ?? rawQId;
          commentsList.add({
            "question_id": qId,
            "comment": comment.trim(),
            "source": "issue_review",
            "comment_type": "PUBLIC",
            "user_name": cleanActorName,
          });
        }
      });
      if (commentsList.isNotEmpty) {
        request.fields['question_comments'] = jsonEncode(commentsList);
      }

      // 7. checklist_response
      final List<Map<String, dynamic>> chkList = [];
      for (final item in checklistResponses) {
        if (item is Map) {
          final rawId = item['question_id'] ?? item['id'];
          final int? qIdInt = int.tryParse(rawId?.toString() ?? '');
          final qId = qIdInt ?? rawId;
          final ans = (item['answer'] ?? item['response'] ?? 'N/A').toString();
          final rem = (item['remarks'] ?? item['remark'] ?? '').toString();
          if (qId != null) {
            chkList.add({
              "question_id": qId,
              "answer": ans,
              "remarks": rem,
            });
          }
        }
      }
      if (chkList.isNotEmpty) {
        request.fields['checklist_response'] = jsonEncode(chkList);
      }

      // 8. Question review photos attached as checklist_images_<qId>
      for (final entry in questionPhotos.entries) {
        final qId = entry.key;
        final files = entry.value;
        for (int i = 0; i < files.length; i++) {
          final f = files[i];
          if (await f.exists()) {
            final bytes = await f.readAsBytes();
            final compBytes = await compressImageBytes(bytes);
            request.files.add(http.MultipartFile.fromBytes(
              'checklist_images_$qId',
              compBytes,
              filename: 'review_${qId}_$i.png',
              contentType: MediaType('image', 'png'),
            ));
          }
        }
      }

      // 9. Optional closure review attachments
      for (int i = 0; i < closureReviewPhotos.length; i++) {
        final f = closureReviewPhotos[i];
        if (await f.exists()) {
          final bytes = await f.readAsBytes();
          final compBytes = await compressImageBytes(bytes);
          request.files.add(http.MultipartFile.fromBytes(
            'attachments',
            compBytes,
            filename: 'closure_${i}_${DateTime.now().millisecondsSinceEpoch}.png',
            contentType: MediaType('image', 'png'),
          ));
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      debugPrint("Permit Action API Status: ${response.statusCode}");
      debugPrint("Permit Action API Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        questionRemarks.clear();
        questionPhotos.clear();
        closureOverallRemarks.value = '';
        closureReviewPhotos.clear();
        showClosureRejectHighlight.value = false;

        fetchPermitDetails(currentPermitId);

        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }

        return true;
      } else {
        _extractActionError(response);
        return false;
      }
    } catch (e, stack) {
      debugPrint("Error submitting permit action: $e");
      debugPrint("StackTrace: $stack");
      lastActionError.value = e.toString();
      return false;
    } finally {
      isSubmittingAction.value = false;
    }
  }

  void _extractActionError(http.Response response) {
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is Map) {
        lastActionError.value = (parsed['message'] ??
                parsed['detail'] ??
                parsed['error'] ??
                response.body)
            .toString();
      } else {
        lastActionError.value = response.body;
      }
    } catch (_) {
      lastActionError.value =
          'Action failed with status ${response.statusCode}';
    }
  }

  /// Request Closure (Maker action when permit is ISSUED)
  Future<bool> requestClosure({
    Uint8List? signatureBytes,
    String? remarks,
    bool consentAccepted = true,
  }) async {
    if (currentPermitId == null) return false;
    try {
      isSubmittingAction.value = true;
      lastActionError.value = '';

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/action/";
      debugPrint("Requesting Permit Closure at URL: $url");

      String? signatureDataUrl;
      if (signatureBytes != null && signatureBytes.isNotEmpty) {
        final compressedSig = await compressImageBytes(signatureBytes);
        final sigBase64 = base64Encode(compressedSig);
        signatureDataUrl = 'data:image/png;base64,$sigBase64';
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
        fetchPermitDetails(currentPermitId);
        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }
        return true;
      } else {
        _extractActionError(response);
        return false;
      }
    } catch (e, stack) {
      debugPrint("Error requesting permit closure: $e");
      debugPrint("StackTrace: $stack");
      lastActionError.value = e.toString();
      return false;
    } finally {
      isSubmittingAction.value = false;
    }
  }

  /// Cancel Active Permit (Safety Officer action when permit is ISSUED)
  Future<bool> cancelPermit({required String remarks}) async {
    if (currentPermitId == null) return false;
    try {
      isSubmittingAction.value = true;
      lastActionError.value = '';

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/action/";
      debugPrint("Cancelling Permit at URL: $url with reason: $remarks");

      final Map<String, dynamic> payload = {
        "action": "cancel",
        "remarks": remarks.trim(),
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      debugPrint("Cancel Permit Status: ${response.statusCode}");
      debugPrint("Cancel Permit Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        fetchPermitDetails(currentPermitId);
        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }
        return true;
      } else {
        _extractActionError(response);
        return false;
      }
    } catch (e, stack) {
      debugPrint("Error cancelling permit: $e");
      debugPrint("StackTrace: $stack");
      lastActionError.value = e.toString();
      return false;
    } finally {
      isSubmittingAction.value = false;
    }
  }

  /// Format a date string into DD/MM/YYYY for the TBT Attendance API
  String formatTbtDateDdMmYyyy(String raw) {
    final now = DateTime.now();
    final todayStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final s = raw.trim();
    if (s.isEmpty) return todayStr;

    // Already DD/MM/YYYY (optionally with trailing time)
    final dmyMatch =
        RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})').firstMatch(s);
    if (dmyMatch != null) {
      final first = int.tryParse(dmyMatch.group(1) ?? '') ?? now.day;
      final second = int.tryParse(dmyMatch.group(2) ?? '') ?? now.month;
      final year = dmyMatch.group(3)!;
      // If first <= 12 and second > 12, assume MM/DD/YYYY and swap to DD/MM/YYYY
      if (first <= 12 && second > 12) {
        return '${second.toString().padLeft(2, '0')}/${first.toString().padLeft(2, '0')}/$year';
      }
      return '${first.toString().padLeft(2, '0')}/${second.toString().padLeft(2, '0')}/$year';
    }

    // YYYY-MM-DD (optionally with ISO timestamp)
    final ymdMatch =
        RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(s);
    if (ymdMatch != null) {
      final year = ymdMatch.group(1)!;
      final month = ymdMatch.group(2)!.padLeft(2, '0');
      final day = ymdMatch.group(3)!.padLeft(2, '0');
      return '$day/$month/$year';
    }

    final parsed = DateTime.tryParse(s);
    if (parsed != null) {
      final local = parsed.toLocal();
      return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
    }
    return todayStr;
  }

  /// Save / Update TBT Attendance when Question #1 is rejected
  Future<bool> saveTbtAttendance({
    required String dateOfTraining,
    required String topic,
    required List<Map<String, dynamic>> rows,
    String? formatNo,
    String? revisionNo,
    String? issuedDateText,
  }) async {
    if (currentPermitId == null) return false;
    try {
      isSavingTbt.value = true;
      lastTbtError.value = '';

      final token = await ApiServices.accessToken();
      final tbtUrl =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/tbt-attendance/";
      debugPrint("Updating TBT Attendance at URL: $tbtUrl");

      final tbtReq = http.MultipartRequest('POST', Uri.parse(tbtUrl));
      tbtReq.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json, text/plain, */*',
      });

      int? resolvedQuestionId =
          int.tryParse(tbtSheet['question_id']?.toString() ?? '');
      if (resolvedQuestionId == null && tbtRows.isNotEmpty && tbtRows.first is Map) {
        resolvedQuestionId = int.tryParse(
            (tbtRows.first as Map)['question_id']?.toString() ?? '');
      }
      if (resolvedQuestionId == null &&
          checklistResponses.isNotEmpty &&
          checklistResponses.first is Map) {
        final firstMap = checklistResponses.first as Map;
        final rawId = firstMap['question_id'] ??
            firstMap['template_question_id'] ??
            firstMap['id'];
        resolvedQuestionId = int.tryParse(rawId?.toString() ?? '');
      }

      final normalizedDate = formatTbtDateDdMmYyyy(dateOfTraining);
      final sheetMap = <String, dynamic>{
        "topic": topic.trim().isNotEmpty
            ? topic.trim()
            : (templateName.isNotEmpty ? templateName : 'Safety Training'),
        "format_no": (formatNo != null && formatNo.trim().isNotEmpty)
            ? formatNo.trim()
            : "ADL-OH&S-F003",
        "revision_no": (revisionNo != null && revisionNo.trim().isNotEmpty)
            ? revisionNo.trim()
            : "R0",
        "issued_date_text":
            (issuedDateText != null && issuedDateText.trim().isNotEmpty)
                ? issuedDateText.trim()
                : "1st September 25",
        "date_of_training": normalizedDate,
        "project_name": projectName.isNotEmpty ? projectName : "Project",
        if (resolvedQuestionId != null) "question_id": resolvedQuestionId,
      };

      final List<Map<String, dynamic>> tbtRowsList = [];
      for (int i = 0; i < rows.length; i++) {
        final row = rows[i];
        final personName = (row['person_name'] ?? '').toString().trim();
        final contractor = (row['contractor_name'] ?? '').toString().trim();
        final designation = (row['designation'] ?? '').toString().trim();
        final existingSigUrl = (row['signature_url'] ?? '').toString().trim();
        Uint8List? sigBytes = row['signature_bytes'] as Uint8List?;

        tbtRowsList.add({
          if (resolvedQuestionId != null) "question_id": resolvedQuestionId,
          "person_name":
              personName.isNotEmpty ? personName : 'Workman ${i + 1}',
          "contractor_name":
              contractor.isNotEmpty ? contractor : contractorName,
          "designation":
              designation.isNotEmpty ? designation : 'Workman',
        });

        // If user kept an existing signature without redrawing, fetch its bytes to preserve it
        if ((sigBytes == null || sigBytes.isEmpty) && existingSigUrl.isNotEmpty) {
          try {
            final fullSigUrl = existingSigUrl.startsWith('http')
                ? existingSigUrl
                : Uri.parse(ApplicationUrl.baseUrlCheckList)
                    .resolve(existingSigUrl)
                    .toString();
            final sigResp = await http.get(
              Uri.parse(fullSigUrl),
              headers: {'Authorization': 'Bearer $token'},
            );
            if (sigResp.statusCode == 200 && sigResp.bodyBytes.isNotEmpty) {
              sigBytes = sigResp.bodyBytes;
            }
          } catch (e) {
            debugPrint("Could not fetch existing TBT signature for row $i: $e");
          }
        }

        if (sigBytes != null && sigBytes.isNotEmpty) {
          final compSig = await compressImageBytes(sigBytes);
          tbtReq.files.add(http.MultipartFile.fromBytes(
            'signature_$i',
            compSig,
            filename:
                'tbt_signature_${i + 1}_${DateTime.now().millisecondsSinceEpoch}.png',
            contentType: MediaType('image', 'png'),
          ));
        }
      }

      tbtReq.fields['sheet'] = jsonEncode(sheetMap);
      tbtReq.fields['rows'] = jsonEncode(tbtRowsList);

      debugPrint("TBT Sheet Payload: ${tbtReq.fields['sheet']}");
      debugPrint("TBT Rows Payload: ${tbtReq.fields['rows']}");

      final streamedResp = await tbtReq.send();
      final resp = await http.Response.fromStream(streamedResp);
      debugPrint("Update TBT Attendance Status: ${resp.statusCode}");
      debugPrint("Update TBT Attendance Body: ${resp.body}");

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        await fetchPermitDetails(currentPermitId);
        return true;
      } else {
        try {
          final decoded = jsonDecode(resp.body);
          if (decoded is Map) {
            lastTbtError.value = (decoded['message'] ??
                    decoded['detail'] ??
                    decoded['error'] ??
                    resp.body)
                .toString();
          } else {
            lastTbtError.value = resp.body;
          }
        } catch (_) {
          lastTbtError.value =
              'Failed to update TBT attendance (${resp.statusCode})';
        }
        return false;
      }
    } catch (e) {
      debugPrint("Error saving TBT attendance: $e");
      lastTbtError.value = e.toString();
      return false;
    } finally {
      isSavingTbt.value = false;
    }
  }

  /// Resubmit Rejected or Cancelled Permit
  Future<bool> resubmitPermit({
    required Uint8List signatureBytes,
    String? remarks,
    List<Map<String, dynamic>>? customQuestionComments,
  }) async {
    if (currentPermitId == null) return false;
    try {
      isSubmittingAction.value = true;
      lastActionError.value = '';

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/submit/";
      debugPrint("Resubmitting Permit to URL: $url");

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Fetch and attach geo-fencing location coordinates
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }
          if (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) {
            Position pos = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
                timeLimit: Duration(seconds: 4),
              ),
            );
            request.headers['x-latitude'] = pos.latitude.toString();
            request.headers['x-longitude'] = pos.longitude.toString();
            request.headers['x-accuracy'] = pos.accuracy.toString();
            request.fields['x-latitude'] = pos.latitude.toString();
            request.fields['x-longitude'] = pos.longitude.toString();
            request.fields['x-accuracy'] = pos.accuracy.toString();
          }
        }
      } catch (e) {
        debugPrint("Location fetch for resubmit: $e");
      }

      // Maker Signature & actor info
      String cleanActorName = loggedInFullName.value.trim();
      if (cleanActorName.isEmpty) {
        cleanActorName = loggedInUserName.value.trim();
      }
      if (cleanActorName.isEmpty) {
        cleanActorName = await LocalPreference.getUserName();
      }
      if (cleanActorName.isEmpty) {
        cleanActorName = 'Safety Maker';
      }

      final compressedSig = await compressImageBytes(signatureBytes);
      final sigBase64 = base64Encode(compressedSig);
      request.fields['signature'] = 'data:image/png;base64,$sigBase64';
      request.fields['consent_accepted'] = 'true';
      request.fields['actor_name'] = cleanActorName;
      request.fields['user_name'] = cleanActorName;

      if (remarks != null && remarks.trim().isNotEmpty) {
        request.fields['remarks'] = remarks.trim();
      }

      if (formData.isNotEmpty) {
        request.fields['form_data'] = jsonEncode(formData);
      }

      // Include checklist_response to preserve answered checklist items
      final List<Map<String, dynamic>> chkList = [];
      for (final item in checklistResponses) {
        if (item is Map) {
          final rawId = item['question_id'] ?? item['id'];
          final int? qIdInt = int.tryParse(rawId?.toString() ?? '');
          final qId = qIdInt ?? rawId;
          final originalAns =
              (item['answer'] ?? item['response'] ?? 'N/A').toString();
          final ans = getResubmissionAnswer(qId, originalAns);
          final rem = (item['remarks'] ?? item['remark'] ?? '').toString();
          if (qId != null) {
            chkList.add({
              "question_id": qId,
              "answer": ans,
              "remarks": rem,
            });
          }
        }
      }
      if (chkList.isNotEmpty) {
        request.fields['checklist_response'] = jsonEncode(chkList);
      }

      // Build question comments for resubmission
      final List<Map<String, dynamic>> qComments = customQuestionComments ?? [];
      if (qComments.isEmpty) {
        resubmissionComments.forEach((rawQId, comment) {
          if (comment.trim().isNotEmpty) {
            final int? qIdInt = int.tryParse(rawQId.toString());
            final qId = qIdInt ?? rawQId;
            qComments.add({
              "question_id": qId,
              "comment": comment.trim(),
              "source": "resubmit",
              "comment_type": "PUBLIC",
              "user_name": cleanActorName,
            });
          }
        });
      }

      if (qComments.isNotEmpty) {
        request.fields['question_comments'] = jsonEncode(qComments);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      debugPrint("Resubmit Permit Status: ${response.statusCode}");
      debugPrint("Resubmit Permit Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        resubmissionComments.clear();
        resubmissionAnswers.clear();
        await fetchPermitDetails(currentPermitId);

        if (Get.isRegistered<SafePermitController>()) {
          Get.find<SafePermitController>()
              .refreshPermits(refreshWorkflow: true, isSilent: true);
        }
        return true;
      } else {
        _extractActionError(response);
        return false;
      }
    } catch (e, stack) {
      debugPrint("Error resubmitting permit: $e");
      debugPrint("StackTrace: $stack");
      lastActionError.value = e.toString();
      return false;
    } finally {
      isSubmittingAction.value = false;
    }
  }

  /// Download Official Permit Certificate Report (Available when Closed)
  Future<void> downloadPermitReport(BuildContext context) async {
    if (currentPermitId == null) return;
    try {
      Get.snackbar(
        'Downloading Certificate',
        'Downloading official PTW certificate PDF...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.file_download_rounded, color: Color(0xFF10B981)),
      );

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/report/";
      debugPrint("Downloading Permit Report from URL: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/pdf, application/json',
        },
      );

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final dir = await getApplicationDocumentsDirectory();
        final safeNo = ptwNo.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final file = File("${dir.path}/PTW_${safeNo}_Certificate.pdf");
        await file.writeAsBytes(bytes);

        debugPrint("PTW Certificate saved to: ${file.path}");
        await OpenFilex.open(file.path);
      } else {
        Get.snackbar(
          'Download Error',
          'Could not download permit certificate (${response.statusCode})',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEF2F2),
          colorText: const Color(0xFFDC2626),
        );
      }
    } catch (e) {
      debugPrint("Error downloading permit report: $e");
      Get.snackbar(
        'Download Error',
        'Failed to download permit certificate: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF2F2),
        colorText: const Color(0xFFDC2626),
      );
    }
  }

  /// Download Official TBT Attendance Report
  Future<void> downloadTbtReport(BuildContext context) async {
    if (currentPermitId == null) return;
    try {
      Get.snackbar(
        'Downloading TBT Report',
        'Downloading TBT attendance sheet PDF...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF0F172A),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.file_download_rounded, color: Color(0xFF10B981)),
      );

      final token = await ApiServices.accessToken();
      final url =
          "${ApplicationUrl.baseUrlCheckList}permits/$currentPermitId/tbt-attendance-report/";
      debugPrint("Downloading TBT Attendance Report from URL: $url");

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/pdf, application/json',
        },
      );

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final dir = await getApplicationDocumentsDirectory();
        final safeNo = ptwNo.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final file = File("${dir.path}/PTW_${safeNo}_TBT_Report.pdf");
        await file.writeAsBytes(bytes);

        debugPrint("TBT Report saved to: ${file.path}");
        await OpenFilex.open(file.path);
      } else {
        Get.snackbar(
          'Download Error',
          'Could not download TBT attendance report (${response.statusCode})',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFFEF2F2),
          colorText: const Color(0xFFDC2626),
        );
      }
    } catch (e) {
      debugPrint("Error downloading TBT report: $e");
      Get.snackbar(
        'Download Error',
        'Failed to download TBT attendance report: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEF2F2),
        colorText: const Color(0xFFDC2626),
      );
    }
  }
}
