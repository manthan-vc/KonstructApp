// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/model/safety_question_history_model.dart';
import 'package:konstruct/src/explore/screen/safety/safety_model.dart';
import 'package:konstruct/src/explore/screen/safety/safety_question_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../widget/pdfView/pdf_viewer_screen.dart';

class SafetyController extends GetxController {
  var safetyList = <SafetyModel>[].obs;
  RxBool isSafetyLoading = false.obs;

  var checkerImages = <String, File>{}.obs;

  void setCheckerImage(String submissionId, File file) {
    checkerImages[submissionId] = file;
  }

  File? getCheckerImage(String submissionId) {
    return checkerImages[submissionId];
  }

  void removeCheckerImage(String submissionId) {
    checkerImages.remove(submissionId);
  }

  final RxString checkerAction = "".obs;

  void setCheckerAction(String value) {
    checkerAction.value = value;
  }

  var role = "".obs;
  var isMakerInternal = "".obs;

  Future<void> fetchSafetyList() async {
    try {
      isSafetyLoading(true);
      final orgID = await LocalPreference.getOrg();
      final userID = await LocalPreference.getUserID();
      final isSafetyOfficer = await LocalPreference.checkSafetyOfficer();
      role.value = await LocalPreference.getRole();
      isMakerInternal.value = await LocalPreference.getIsMakerInternal();

      String url =
          "${ApplicationUrl.baseUrlCheckList}safety/checklists/?org_id=$orgID&assigned_to_me=true";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        if ((parsed as List).isNotEmpty) {
          print("LIST API FIRST ITEM KEYS: ${parsed[0].keys.toList()}");
          print("LIST API FIRST ITEM: ${parsed[0]}");
        }
        List<SafetyModel> safety =
            (parsed as List).map((v) => SafetyModel.fromJson(v)).toList();
        // where((item) {
        //   // If checker/safety officer -> show all
        //   if (isSafetyOfficer) {
        //     return true;
        //   }
        //
        //   // Maker logic -> keep same
        //   // final status = (item.status ?? "").toLowerCase();
        //   // return item.currentAssigneeId == userID || status == "completed" || status == "closed_rejected";
        // }).toList();
        safetyList.value = safety;
      } else {
        showToastDialog(msg: "${response.statusCode} Failed to load Checklist");
      }
    } catch (e) {
      showToastDialog(msg: "Something went wrong");
    } finally {
      isSafetyLoading(false);
    }
  }

  String normalizeStatus(String? status) {
    return (status ?? "").trim().toLowerCase().replaceAll(" ", "_");
  }

  var questionList = Rxn<SafetyQuestionModel>();
  RxBool isQuestionLoading = false.obs;
  RxBool isMakerSubmitting = false.obs;

  Future<void> fetchQuestionList(String checkListID) async {
    try {
      isQuestionLoading(true);

      role.value = await LocalPreference.getRole();
      final orgID = await LocalPreference.getOrg();

      String url =
          "${ApplicationUrl.baseUrlCheckList}safety/checklists/$checkListID/?org_id=$orgID";
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final data = SafetyQuestionModel.fromJson(parsed);
        // final String normalizedRole = role.value.toLowerCase();
        // if (normalizedRole == "maker") {
        //   // Maker: show only rejected or pending_for_maker items
        //   data.items = (data.items ?? []).where((item) {
        //     final submissions = item.submissions ?? [];
        //     return submissions.any((sub) {
        //       final status = normalizeStatus(sub.status);
        //       return status == "rejected_by_checker" ||
        //           status == "pending_for_maker";
        //     });
        //   }).toList();
        //
        // } else if (normalizedRole == "checker") {
        //   // Checker: if it's second time (checker_id is not null), filter those items only
        //   final allItems = data.items ?? [];
        //
        //   // Check if this is a second-time submission:
        //   // At least one item's submission has a non-null checker_id
        //   final bool isSecondTime = allItems.any((item) {
        //     return (item.submissions ?? []).any((sub) => sub.checkerId != null);
        //   });
        //
        //   if (isSecondTime) {
        //     data.items = allItems.where((item) {
        //       return (item.submissions ?? []).any((sub) => sub.checkerId != null);
        //     }).toList();
        //   }
        //
        //   // Limit to only 5 questions for checker role
        //   if ((data.items ?? []).length > 5) {
        //     data.items = data.items!.take(5).toList();
        //   }
        // }
        questionList.value = data;
      } else {
        showToastDialog(msg: "${response.statusCode} Failed to load questions");
      }
    } catch (e) {
      showToastDialog(msg: "Something went wrong");
    } finally {
      isQuestionLoading(false);
    }
  }

  Future<void> submitInitializerChecklist(String checkListID) async {
    try {
      isQuestionLoading(true);
      final body = jsonEncode({});
      String url =
          "${ApplicationUrl.baseUrlCheckList}safety/checklists/$checkListID/initialize/";
      final response = await postHttpToken(url, body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Successfully Submit");
        Get.back();
        await fetchSafetyList();
      } else {
        showToastDialog(msg: "${response.statusCode} Failed to Submit");
      }
    } catch (e) {
      showToastDialog(msg: "Something went wrong");
    } finally {
      isQuestionLoading(false);
    }
  }

  /// key = submission_id, value = remark
  var makerRemarks = <String, String>{}.obs;

  void updateMakerRemark(String submissionId, String remark) {
    makerRemarks[submissionId] = remark;
  }

  String getMakerRemark(String submissionId) {
    return makerRemarks[submissionId] ?? "";
  }

  final RxMap<String, String> checkerRemarks = <String, String>{}.obs;

  void updateCheckerRemark(
    String submissionId,
    String value,
  ) {
    checkerRemarks[submissionId] = value;
  }

  String getCheckerRemark(String submissionId) {
    return checkerRemarks[submissionId] ?? "";
  }

  /// Safe helper to extract submission id from question item.
  /// This supports a few likely shapes.
  String? extractSubmissionId(dynamic item) {
    try {
      final direct = item.submissionId;
      if (direct != null) return direct.toString();
    } catch (_) {}

    try {
      final direct = item.submissionID;
      if (direct != null) return direct.toString();
    } catch (_) {}

    try {
      final submission = item.submission;
      if (submission != null) {
        final id = submission.id ?? submission.submissionId;
        if (id != null) return id.toString();
      }
    } catch (_) {}

    try {
      final submissions = item.submissions;
      if (submissions != null && submissions.isNotEmpty) {
        final first = submissions.first;
        final id = first.id ?? first.submissionId;
        if (id != null) return id.toString();
      }
    } catch (_) {}

    return null;
  }

  /// Submit single maker question
  Future<void> submitMakerQuestion({
    required String checkListID,
    required String submissionID,
  }) async {
    try {
      isMakerSubmitting(true);

      final orgID = await LocalPreference.getOrg();

      final url =
          "${ApplicationUrl.baseUrlCheckList}safety/checklists/$checkListID/submit/?org_id=$orgID";

      /// ✅ JSON STRING (IMPORTANT)
      final fields = {
        "submissions": jsonEncode([
          {
            "submission_id": int.parse(submissionID),
            "maker_remarks": getMakerRemark(submissionID).trim(),
          }
        ])
      };

      /// ✅ attach file if exists
      final files = <File>[];
      final fileFieldNames = <String>[];

      final file = getCheckerImage(submissionID);
      if (file != null) {
        files.add(file);
        fileFieldNames.add("maker_media"); // API key
      }

      final response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(msg: "Question submitted successfully");

        checkerImages.remove(submissionID);

        await fetchQuestionList(checkListID);
      } else {
        showToastDialog(
          msg: "${response.statusCode} Failed\n${response.body}",
        );
      }
    } catch (e) {
      showToastDialog(msg: "Something went wrong");
    } finally {
      isMakerSubmitting(false);
    }
  }

  /// Submit all maker questions at once
  /// Submit all maker questions at once
  Future<void> submitAllMakerQuestions(String checkListID) async {
    try {
      final data = questionList.value;

      if (data == null || data.items == null || data.items!.isEmpty) {
        showToastDialog(msg: "No questions found");
        return;
      }

      final submissions = <Map<String, dynamic>>[];

      /// PREPARE SUBMISSIONS
      for (final item in data.items!) {
        final subs = item.submissions ?? [];
        if (subs.isEmpty) {
          final submissionId = extractSubmissionId(item);

          if (submissionId == null || submissionId.isEmpty) {
            continue;
          }

          final localAnswer = getMakerSelection(submissionId);
          final selectedAnswer = localAnswer.isNotEmpty ? localAnswer : "";

          final matchedOption = item.options?.firstWhere(
                (e) =>
                    e.toLowerCase().trim() ==
                    selectedAnswer.toLowerCase().trim(),
                orElse: () => selectedAnswer,
              ) ??
              selectedAnswer;

          submissions.add({
            "submission_id": int.parse(submissionId),
            "answer": matchedOption,
            "maker_remarks": getMakerRemark(submissionId).trim(),
          });
        } else {
          for (final sub in subs) {
            final submissionId = sub.id?.toString();

            if (submissionId == null || submissionId.isEmpty) {
              continue;
            }

            final localAnswer = getMakerSelection(submissionId);
            final apiAnswer = (sub.latestMakerAnswer ?? "");

            final selectedAnswer =
                localAnswer.isNotEmpty ? localAnswer : apiAnswer;

            final matchedOption = item.options?.firstWhere(
                  (e) =>
                      e.toLowerCase().trim() ==
                      selectedAnswer.toLowerCase().trim(),
                  orElse: () => selectedAnswer,
                ) ??
                selectedAnswer;

            submissions.add({
              "submission_id": int.parse(submissionId),
              "answer": matchedOption,
              "maker_remarks": getMakerRemark(submissionId).trim(),
            });
          }
        }
      }

      if (submissions.isEmpty) {
        showToastDialog(msg: "No submission id found");
        return;
      }

      /// CHECK SIGNATURE
      if (makerSignatureFile == null) {
        showToastDialog(msg: "Please add signature");
        return;
      }

      isMakerSubmitting(true);

      final orgID = await LocalPreference.getOrg();

      final url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/checklists/$checkListID/submit/?org_id=$orgID";

      /// NORMAL FORM FIELDS
      final fields = <String, String>{
        "submissions": jsonEncode(submissions),
      };

      /// FILES + FIELD NAMES
      final files = <File>[];
      final fileFieldNames = <String>[];

      /// ADD QUESTION IMAGES
      ///
      /// checkerImages should be:
      /// Map<String, File>
      /// key = submissionId
      for (final entry in checkerImages.entries) {
        final submissionId = entry.key;
        final file = entry.value;

        files.add(file);

        /// IMPORTANT:
        /// Backend expects:
        /// maker_media_<submission_id>
        ///
        /// Example:
        /// maker_media_42818
        fileFieldNames.add("maker_media_$submissionId");
      }

      /// ADD SIGNATURE
      files.add(makerSignatureFile!);
      fileFieldNames.add("maker_signature");

      /// DEBUG LOGS
      print("URL => $url");
      print("FIELDS => $fields");
      print("FILE FIELD NAMES => $fileFieldNames");

      /// API CALL
      final response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      print("STATUS CODE => ${response.statusCode}");
      print("BODY => ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(
          msg: "All questions submitted successfully",
        );

        /// CLEAR LOCAL DATA
        checkerImages.clear();

        makerSignatureFile = null;

        clearSignature();

        /// REFRESH DATA
        await fetchQuestionList(checkListID);

        await fetchSafetyList();
      } else {
        showToastDialog(
          msg: "${response.statusCode}\n${response.body}",
        );
      }
    } catch (e, stackTrace) {
      print("ERROR => $e");
      print("STACKTRACE => $stackTrace");

      showToastDialog(
        msg: "Something went wrong",
      );
    } finally {
      isMakerSubmitting(false);
    }
  }

  RxBool isCheckerSubmitting = false.obs;

  /// key = submission_id, value = yes / no / na
  final RxMap<String, String> makerSelections = <String, String>{}.obs;
  final RxMap<String, String> checkerSelections = <String, String>{}.obs;

  void updateMakerSelection(String submissionId, String value) {
    makerSelections[submissionId] = value;
  }

  String getMakerSelection(String submissionId) {
    return makerSelections[submissionId] ?? "";
  }

  void updateCheckerSelection(String submissionId, String value) {
    checkerSelections[submissionId] = value;
  }

  String getCheckerSelection(String submissionId) {
    return checkerSelections[submissionId] ?? "";
  }

  Future<void> submitCheckerSelections(
    String checkListID, {
    required bool isRejected,
  }) async {
    try {
      final data = questionList.value;

      if (data == null || data.items == null || data.items!.isEmpty) {
        showToastDialog(
          msg: "No questions found",
        );

        return;
      }

      final rejectedSubmissionIds = <int>[];

      final rejectionList = <Map<String, dynamic>>[];

      final approvedList = <Map<String, dynamic>>[];

      /// =========================
      /// PREPARE PAYLOAD
      /// =========================
      for (final item in data.items!) {
        final subs = item.submissions ?? [];
        if (subs.isEmpty) {
          final submissionId = extractSubmissionId(item);

          if (submissionId == null || submissionId.isEmpty) {
            continue;
          }

          final id = int.parse(submissionId);

          if (isRejected) {
            final remark = getCheckerRemark(submissionId).trim();
            final hasImage = checkerImages.containsKey(submissionId);
            if (remark.isNotEmpty || hasImage) {
              rejectedSubmissionIds.add(id);
              rejectionList.add({
                "submission_id": id,
                "checker_remarks": remark,
              });
            }
          } else {
            approvedList.add({
              "submission_id": id,
            });
          }
        } else {
          for (final sub in subs) {
            final submissionId = sub.id?.toString();

            if (submissionId == null || submissionId.isEmpty) {
              continue;
            }

            final id = int.parse(submissionId);

            if (isRejected) {
              final remark = getCheckerRemark(submissionId).trim();
              final hasImage = checkerImages.containsKey(submissionId);
              if (remark.isNotEmpty || hasImage) {
                rejectedSubmissionIds.add(id);
                rejectionList.add({
                  "submission_id": id,
                  "checker_remarks": remark,
                });
              }
            } else {
              approvedList.add({
                "submission_id": id,
              });
            }
          }
        }
      }

      if (isRejected && rejectedSubmissionIds.isEmpty) {
        showToastDialog(
          msg: "Please add comment or photo to reject question",
        );

        return;
      }

      /// =========================
      /// SIGNATURE REQUIRED
      /// =========================
      await saveCheckerSignature();

      // if (checkerSignatureFile == null) {
      //
      //   showToastDialog(
      //     msg: "Please add signature",
      //   );
      //
      //   return;
      // }

      isCheckerSubmitting(true);

      final orgID = await LocalPreference.getOrg();

      late String url;

      late Map<String, String> fields;

      final files = <File>[];

      final fileFieldNames = <String>[];

      /// =========================
      /// APPROVE API
      /// =========================
      if (!isRejected) {
        url = "${ApplicationUrl.baseUrlCheckList}"
            "safety/checklists/"
            "$checkListID/approve/"
            "?org_id=$orgID";

        fields = {
          "submissions": jsonEncode(
            approvedList,
          ),
        };

        /// CHECKER SIGNATURE
        files.add(
          checkerSignatureFile!,
        );

        fileFieldNames.add(
          "checker_signature",
        );
      }

      /// =========================
      /// REJECT API
      /// =========================
      else {
        url = "${ApplicationUrl.baseUrlCheckList}"
            "safety/checklists/"
            "$checkListID/reject/"
            "?org_id=$orgID";

        fields = {
          /// EXACT CURL FORMAT
          "submission_ids": jsonEncode(
            rejectedSubmissionIds,
          ),

          "rejections": jsonEncode(
            rejectionList,
          ),
        };

        /// ======================
        /// REVIEWER MEDIA
        /// reviewer_media_<id>
        /// ======================
        for (final entry in checkerImages.entries) {
          final submissionId = entry.key;
          final file = entry.value;
          files.add(file);
          fileFieldNames.add(
            "reviewer_media_$submissionId",
          );
        }

        /// ======================
        /// CHECKER SIGNATURE
        /// ======================
        files.add(
          checkerSignatureFile!,
        );

        fileFieldNames.add(
          "checker_signature",
        );
      }

      /// =========================
      /// DEBUG LOGS
      /// =========================
      print("================================");

      print("IS REJECTED => $isRejected");

      print("URL => $url");

      print("FIELDS => $fields");

      print(
        "FILE FIELD NAMES => "
        "$fileFieldNames",
      );

      print("================================");

      /// =========================
      /// API CALL
      /// =========================
      final response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      print(
        "STATUS => ${response.statusCode}",
      );

      print(
        "BODY => ${response.body}",
      );

      /// =========================
      /// SUCCESS
      /// =========================
      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(
          msg: isRejected
              ? "Rejections submitted successfully"
              : "Checklist Approved Successfully",
        );

        /// RESET STATE
        checkerRemarks.clear();

        checkerImages.clear();

        checkerSignatureFile = null;

        clearSignature();

        Get.back();

        /// REFRESH
        await fetchQuestionList(
          checkListID,
        );

        await fetchSafetyList();
      }

      /// =========================
      /// FAILURE
      /// =========================
      else {
        showToastDialog(
          msg: "${response.statusCode}"
              "\n"
              "${response.body}",
        );
      }
    } catch (e, stackTrace) {
      print(
        "CHECKER SUBMIT ERROR => $e",
      );

      print(
        "STACKTRACE => $stackTrace",
      );

      showToastDialog(
        msg: "Something went wrong",
      );
    } finally {
      isCheckerSubmitting(false);
    }
  }

  final SignatureController signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  File? makerSignatureFile;

  Future<void> saveSignature() async {
    if (signatureController.isEmpty) {
      showToastDialog(msg: "Please provide signature");
      return;
    }

    final bytes = await signatureController.toPngBytes();

    if (bytes == null) return;

    final tempDir = Directory.systemTemp;
    final file = File("${tempDir.path}/signature.png");

    await file.writeAsBytes(bytes);

    makerSignatureFile = file;
  }

  void clearSignature() {
    signatureController.clear();
    makerSignatureFile = null;
  }

  File? checkerSignatureFile;

  Future<void> saveCheckerSignature() async {
    if (signatureController.isEmpty) {
      // showToastDialog(msg: "Please draw signature");
      return;
    }

    final bytes = await signatureController.toPngBytes();

    if (bytes == null) return;

    final file = await convertUint8ListToFile(bytes, "checker_signature.png");

    checkerSignatureFile = file;

    clearSignature();
  }

  bool hasAnyRejection() {
    final data = questionList.value;

    if (data?.items == null) return false;

    for (final item in data!.items!) {
      final submissionId = extractSubmissionId(item);
      if (submissionId == null) continue;

      final value = getCheckerSelection(submissionId);

      if (value == "no") return true;
    }

    return false;
  }

  Future<File> convertUint8ListToFile(Uint8List data, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');

    await file.writeAsBytes(data);

    return file;
  }

  RxBool isPdfLoading = false.obs;

  Future<void> viewSafetyReport({
    required String checklistId,
  }) async {
    try {
      isPdfLoading.value = true;
      final orgId = await LocalPreference.getOrg();
      final url =
          "${ApplicationUrl.baseUrl}/checklists/safety/checklists/$checklistId/report/?org_id=${orgId.toString()}&mode=view";

      final response = await getHttpBytes(url);

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final filePath = "${tempDir.path}/safety_report_$checklistId.pdf";
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        Get.to(
          () => PdfViewerScreen(
            filePath: file.path,
            fileName: "Safety Report",
            isPreviewFile: true,
            onDownload: () async {
              await downloadSafetyReport(
                checklistId: checklistId,
              );
            },
          ),
        );
      } else {
        showToastDialog(
          msg: "${response.statusCode} Failed to load report",
        );
      }
    } catch (e) {
      debugPrint("PDF ERROR : $e");
      showToastDialog(
        msg: e.toString(),
      );
    } finally {
      isPdfLoading.value = false;
    }
  }

  Future<void> downloadSafetyReport({
    required String checklistId,
  }) async {
    try {
      isPdfLoading.value = true;
      final orgID = await LocalPreference.getOrg();

      final url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/checklists/"
          "$checklistId/report/"
          "?org_id=${orgID.toString()}"
          "&mode=download";

      /// =========================
      /// API CALL
      /// =========================
      final response = await getHttpBytes(url);

      if (response.statusCode != 200) {
        showToastDialog(
          msg: "Failed to download PDF",
        );
        return;
      }

      /// =========================
      /// STORAGE PERMISSION
      /// =========================
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        print("SDK => ${androidInfo.version.sdkInt}");
        if (androidInfo.version.sdkInt <= 32) {
          final status = await Permission.storage.request();
          print("STORAGE => $status");
          if (!status.isGranted) {
            showToastDialog(msg: "Storage permission denied");
            return;
          }
        }
      }

      /// =========================
      /// DOWNLOAD PATH
      /// =========================
      Directory? directory;

      if (Platform.isAndroid) {
        directory = Directory(
          "/storage/emulated/0/Download",
        );
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (!await directory.exists()) {
        await directory.create(
          recursive: true,
        );
      }

      /// =========================
      /// FILE NAME
      /// =========================
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final filePath = "${directory.path}/"
          "safety_report_"
          "${checklistId}_"
          "$timestamp.pdf";

      final file = File(filePath);

      /// =========================
      /// SAVE PDF
      /// =========================
      await file.writeAsBytes(
        response.bodyBytes,
      );

      print(
        "PDF SAVED => ${file.path}",
      );

      showToastDialog(
        msg: "PDF downloaded to Downloads folder",
      );

      /// =========================
      /// OPEN PDF
      /// =========================
      await OpenFilex.open(
        file.path,
      );
    } catch (e, stackTrace) {
      print(
        "DOWNLOAD ERROR => $e",
      );

      print(
        "STACKTRACE => $stackTrace",
      );

      showToastDialog(
        msg: e.toString(),
      );
    } finally {
      isPdfLoading.value = false;
    }
  }

  var isHistoryLoading = false.obs;
  var questionHistory = Rxn<SafetyQuestionHistoryModel>();
  var historyError = ''.obs;

  Future<void> fetchQuestionHistory(String checklistID) async {
    try {
      isHistoryLoading(true);
      historyError('');
      questionHistory.value = null;

      final orgID = await LocalPreference.getOrg();
      final url =
          "${ApplicationUrl.baseUrlCheckList}safety/checklists/$checklistID/history/?org_id=$orgID";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        questionHistory.value = SafetyQuestionHistoryModel.fromJson(parsed);
      } else {
        historyError.value = "Failed to load history";
      }
    } catch (e) {
      historyError.value = "Something went wrong";
    } finally {
      isHistoryLoading(false);
    }
  }
}
