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
import '../safePermitController.dart';

class RaiseSafePermitDetailsController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  var permitDetail = Rxn<Map<String, dynamic>>();
  var tbtAttendanceData = Rxn<Map<String, dynamic>>();

  dynamic currentPermitId;

  // Resubmission responses state for rejected questions
  final resubmissionComments = <dynamic, String>{}.obs;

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
  }

  // ─── Reaction / Review State ─────────────────────────────────
  final questionRemarks = <dynamic, String>{}.obs;
  final questionPhotos = <dynamic, List<File>>{}.obs;
  var isSubmittingAction = false.obs;
  var lastActionError = ''.obs;

  Future<void> fetchPermitDetails(dynamic permitId) async {
    if (permitId == null) return;
    currentPermitId = permitId;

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
    } catch (e, stackTrace) {
      debugPrint("Error fetching permit details: $e");
      debugPrint("StackTrace: $stackTrace");
      errorMessage.value = "Failed to load permit details: $e";
    } finally {
      isLoading.value = false;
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

  String get templateName =>
      (permitDetail.value?['template_name'] ?? 'General Safe Permit')
          .toString();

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
          (currentStatus.toLowerCase() == 'rejected' ||
              currentStatus.toLowerCase() == 'cancelled'));
  @override
  bool get isClosed => currentStatus.toLowerCase() == 'closed';
  bool get isPermitClosed => isClosed;
  bool get isIssued => currentStatus.toLowerCase() == 'issued';
  bool get isRejected => currentStatus.toLowerCase() == 'rejected';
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

  /// Map of question comments from Checker's rejection
  Map<dynamic, String> get rejectedQuestionComments {
    final Map<dynamic, String> result = {};

    // 1. Top-level question_comments
    final qc = permitDetail.value?['question_comments'];
    if (qc is List) {
      for (final item in qc) {
        if (item is Map) {
          final qId = item['question_id'] ?? item['question'];
          final comment = (item['comment'] ?? item['remarks'] ?? '').toString();
          if (qId != null && comment.trim().isNotEmpty) {
            result[qId] = comment.trim();
          }
        }
      }
    }

    // 2. From workflow_logs (check logs where action was reject)
    final logs = permitDetail.value?['workflow_logs'];
    if (logs is List) {
      for (final log in logs.reversed) {
        if (log is Map) {
          final action = (log['action'] ?? '').toString().toLowerCase();
          if (action.contains('reject')) {
            final logQc = log['question_comments'];
            if (logQc is List) {
              for (final item in logQc) {
                if (item is Map) {
                  final qId = item['question_id'] ?? item['question'];
                  final comment =
                      (item['comment'] ?? item['remarks'] ?? '').toString();
                  if (qId != null && comment.trim().isNotEmpty) {
                    result.putIfAbsent(qId, () => comment.trim());
                  }
                }
              }
            }
          }
        }
      }
    }

    // 3. From checklist_responses
    for (final item in checklistResponses) {
      if (item is Map) {
        final qId = item['question_id'] ?? item['id'];
        final rejComment = (item['rejection_comment'] ??
                item['checker_comment'] ??
                item['rejected_remark'])
            ?.toString();
        if (qId != null && rejComment != null && rejComment.trim().isNotEmpty) {
          result.putIfAbsent(qId, () => rejComment.trim());
        }
      }
    }

    return result;
  }

  void setResubmissionComment(dynamic qId, String comment) {
    if (qId == null) return;
    resubmissionComments[qId] = comment;
    resubmissionComments.refresh();
  }

  String getResubmissionComment(dynamic qId) {
    return resubmissionComments[qId] ?? '';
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

  String get contractorName => (formData['contractor_name'] ??
          permitDetail.value?['contractor_name'] ??
          'Internal')
      .toString();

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

  Map<String, dynamic> get tbtSheet {
    final raw = tbtAttendanceData.value?['sheet'] ??
        permitDetail.value?['tbt_attendance']?['sheet'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }

  List<dynamic> get tbtRows {
    final raw = tbtAttendanceData.value?['rows'] ??
        permitDetail.value?['tbt_attendance']?['rows'];
    if (raw is List) return raw;
    return [];
  }

  // ─── Reaction Handlers ───────────────────────────────────────
  void setQuestionRemark(dynamic qId, String remark) {
    if (qId == null) return;
    questionRemarks[qId] = remark;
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
      request.fields['action'] = action.toLowerCase().trim();
      request.fields['remarks'] = overallRemarks?.trim() ?? '';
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

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      debugPrint("Permit Action API Status: ${response.statusCode}");
      debugPrint("Permit Action API Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        questionRemarks.clear();
        questionPhotos.clear();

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

      // Maker Signature
      final compressedSig = await compressImageBytes(signatureBytes);
      final sigBase64 = base64Encode(compressedSig);
      request.fields['signature'] = 'data:image/png;base64,$sigBase64';
      request.fields['consent_accepted'] = 'true';

      if (remarks != null && remarks.trim().isNotEmpty) {
        request.fields['remarks'] = remarks.trim();
      }

      if (formData.isNotEmpty) {
        request.fields['form_data'] = jsonEncode(formData);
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
