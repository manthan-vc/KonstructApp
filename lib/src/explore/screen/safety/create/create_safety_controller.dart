// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/safety/create/contractor_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_answer_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_category_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_question_model.dart';
import 'package:konstruct/src/explore/screen/safety/create/safety_template_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../../widget/camera/custom_camera.dart';
import '../../../../../widget/photo_annotation_screen.dart';
import '../../../MIRForm/projects_model.dart';
import '../safety_controller.dart';

class CreateSafetyController extends GetxController {
  var projects = Rxn<ProjectModel>();
  var projectList = <Projects>[].obs;

  var safetyCategory = <SafetyCategoryModel>[].obs;
  var selectedSafetyCategory = "".obs;
  var safetyTemplateCategory = <SafetyTemplateModel>[].obs;
  var safetyQuestion = Rxn<SafetyQuestionModel>();
  var safetyInstructionImage = "".obs;
  var safetyInstructionText = "".obs;

  String? _findSafetyInstructionImage(dynamic json) {
    if (json is Map) {
      if (json.containsKey('instruction_image') &&
          json['instruction_image'] != null &&
          json['instruction_image'] != "") {
        return json['instruction_image'];
      }
      for (var key in json.keys) {
        final value = json[key];
        if (value is String && value.contains('safety_instruction_images')) {
          return value;
        }
        final nested = _findSafetyInstructionImage(value);
        if (nested != null) return nested;
      }
    } else if (json is List) {
      for (var item in json) {
        final nested = _findSafetyInstructionImage(item);
        if (nested != null) return nested;
      }
    }
    return null;
  }

  String? _findSafetyInstructionText(dynamic json) {
    if (json is Map) {
      if (json.containsKey('instruction_text') &&
          json['instruction_text'] != null &&
          json['instruction_text'] != "") {
        return json['instruction_text'];
      }
      for (var key in json.keys) {
        final value = json[key];
        final nested = _findSafetyInstructionText(value);
        if (nested != null) return nested;
      }
    } else if (json is List) {
      for (var item in json) {
        final nested = _findSafetyInstructionText(item);
        if (nested != null) return nested;
      }
    }
    return null;
  }

  String? _findHorizontalFormat(dynamic json) {
    if (json is Map) {
      if (json.containsKey('horizontal_format') &&
          json['horizontal_format'] != null &&
          json['horizontal_format'] != "") {
        return json['horizontal_format'].toString();
      }
      for (var key in json.keys) {
        final nested = _findHorizontalFormat(json[key]);
        if (nested != null) return nested;
      }
    } else if (json is List) {
      for (var item in json) {
        final nested = _findHorizontalFormat(item);
        if (nested != null) return nested;
      }
    }
    return null;
  }

  bool get isHorizontalFormat {
    final format = safetyQuestion.value?.horizontalFormat ??
        safetyQuestion.value?.reportLayout?.horizontalFormat;
    final f = format?.trim().toUpperCase();
    return f == "HORIZONTAL_TYPE_B" || f == "HORIZONTAL_TYPE_A";
  }

  bool get isHorizontalTypeB => isHorizontalFormat;

  var selectedProjectId = "".obs;
  var selectedCategoryId = "".obs;
  var selectedTemplateId = "".obs;

  var role = "".obs;
  var isMakerInternal = "".obs;

  var contractorList = <ContractorModel>[].obs;
  var selectedContractorID = "".obs;

  // ─── Multi-Row Support ──────────────────────────────────────────────────
  // Key format: "${questionId}_${rowIndex}"   (e.g. "1456_1", "1456_2")
  var answers = <String, SafetyAnswerModel>{}.obs;

  // How many rows (items) exist
  var rowCount = 1.obs;

  // Which row is currently expanded in the accordion (-1 = none, 0-based index)
  var expandedRowIndex = 0.obs;
  // ────────────────────────────────────────────────────────────────────────

  File? makerSignature;

  var isSubmitting = false.obs;
  var isLoading = false.obs;
  var isQuestionLoading = false.obs;

  final formatNoController = TextEditingController();
  final revisionNoController = TextEditingController();
  final issuedDateController = TextEditingController();
  final revisionDateController = TextEditingController();
  final projectController = TextEditingController();
  final inspectionReportNoController = TextEditingController();
  final dateOfInspectionController = TextEditingController();
  final makeModelController = TextEditingController();
  final identificationController = TextEditingController();
  final locationController = TextEditingController();
  final operatorController = TextEditingController();

  final signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  final headerControllers = <String, TextEditingController>{}.obs;

  TextEditingController getHeaderController(String key) {
    if (!headerControllers.containsKey(key)) {
      headerControllers[key] = TextEditingController();
    }
    return headerControllers[key]!;
  }

  var contractorName = "".obs;

  // ─── Answer Key Helper ──────────────────────────────────────────────────
  String _key(int questionId, int rowIndex) => "${questionId}_$rowIndex";

  SafetyAnswerModel? getAnswer(int questionId, int rowIndex) =>
      answers[_key(questionId, rowIndex)];
  // ────────────────────────────────────────────────────────────────────────

  /// Adds exactly one calendar month to a given date, safely clamping to the target month's maximum days
  DateTime addOneCalendarMonth(DateTime date) {
    int newYear = date.year;
    int newMonth = date.month + 1;
    if (newMonth > 12) {
      newYear += 1;
      newMonth = 1;
    }
    final daysInTargetMonth = DateTime(newYear, newMonth + 1, 0).day;
    final newDay = date.day > daysInTargetMonth ? daysInTargetMonth : date.day;
    return DateTime(newYear, newMonth, newDay);
  }

  /// Helper to safely parse date strings in common formats
  DateTime? _parseDateString(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final trimmed = text.trim();
    final formats = [
      "dd-MM-yyyy",
      "dd/MM/yyyy",
      "yyyy-MM-dd",
      "dd.MM.yyyy",
    ];
    for (final fmt in formats) {
      try {
        return DateFormat(fmt).parseStrict(trimmed);
      } catch (_) {}
    }
    return DateTime.tryParse(trimmed);
  }

  /// Checks if a question has the autoFetchOneMonth option
  bool isAutoFetchOneMonthQuestion(Questions question) {
    final type = (question.type ?? "").trim().toLowerCase();
    if (type != "date") return false;
    return question.options?.any(
          (opt) => opt.trim().toLowerCase() == "autofetchonemonth",
        ) ??
        false;
  }

  /// Recalculates the autoFetchOneMonth date questions for a specific rowIndex (or all rows if null)
  void recalculateAutoFetchDates({int? rowIndex}) {
    final questions = safetyQuestion.value?.questions;
    if (questions == null || questions.isEmpty) return;

    final rows = rowIndex != null
        ? [rowIndex]
        : List.generate(rowCount.value, (index) => index + 1);

    for (final r in rows) {
      for (int i = 0; i < questions.length; i++) {
        final q = questions[i];
        if (!isAutoFetchOneMonthQuestion(q) || q.id == null) continue;

        // Find the most recent date question appearing before this question
        Questions? precedingDateQuestion;
        for (int j = i - 1; j >= 0; j--) {
          final prevQ = questions[j];
          final prevType = (prevQ.type ?? "").trim().toLowerCase();
          if (prevType == "date") {
            precedingDateQuestion = prevQ;
            break;
          }
        }

        DateTime baseDate = DateTime.now();
        if (precedingDateQuestion != null && precedingDateQuestion.id != null) {
          final prevAns = getAnswer(precedingDateQuestion.id!, r)?.answer;
          final parsed = _parseDateString(prevAns);
          if (parsed != null) {
            baseDate = parsed;
          }
        }

        final calculatedDate = addOneCalendarMonth(baseDate);
        final formattedDate = DateFormat("dd-MM-yyyy").format(calculatedDate);

        final key = _key(q.id!, r);
        final old = answers[key];
        if (old != null) {
          if (old.answer != formattedDate) {
            answers[key] = SafetyAnswerModel(
              templateQuestionId: old.templateQuestionId,
              rowIndex: r,
              answer: formattedDate,
              makerRemarks: old.makerRemarks,
              mediaFile: old.mediaFile,
              showComment: old.showComment,
            );
          }
        } else {
          answers[key] = SafetyAnswerModel(
            templateQuestionId: q.id!,
            rowIndex: r,
            answer: formattedDate,
          );
        }
      }
    }
  }

  void selectAnswer(int questionId, int rowIndex, String answer) {
    final key = _key(questionId, rowIndex);
    final old = answers[key];
    if (old == null) return;
    // If the same option is clicked again, unselect it
    final isSameAnswer =
        old.answer.trim().toLowerCase() == answer.trim().toLowerCase();
    answers[key] = SafetyAnswerModel(
      templateQuestionId: old.templateQuestionId,
      rowIndex: rowIndex,
      answer: isSameAnswer ? "" : answer,
      makerRemarks: old.makerRemarks,
      mediaFile: old.mediaFile,
      showComment: old.showComment,
    );
    recalculateAutoFetchDates(rowIndex: rowIndex);
    answers.refresh();
  }

  void updateTextAnswer(int questionId, int rowIndex, String text) {
    final key = _key(questionId, rowIndex);
    final old = answers[key];
    if (old == null) return;
    answers[key] = SafetyAnswerModel(
      templateQuestionId: old.templateQuestionId,
      rowIndex: rowIndex,
      answer: text,
      makerRemarks: old.makerRemarks,
      mediaFile: old.mediaFile,
      showComment: old.showComment,
    );
    recalculateAutoFetchDates(rowIndex: rowIndex);
    answers.refresh();
  }

  void toggleComment(int questionId, int rowIndex) {
    final key = _key(questionId, rowIndex);
    final old = answers[key];
    if (old == null) return;
    answers[key] = SafetyAnswerModel(
      templateQuestionId: old.templateQuestionId,
      rowIndex: rowIndex,
      answer: old.answer,
      makerRemarks: old.makerRemarks,
      mediaFile: old.mediaFile,
      showComment: !old.showComment,
    );
  }

  /// Add a new row — copies the question list with empty answers for the new row
  void addRow() {
    final newRowIndex = rowCount.value + 1;
    final questions = safetyQuestion.value?.questions ?? [];
    for (final q in questions) {
      answers[_key(q.id!, newRowIndex)] = SafetyAnswerModel(
        templateQuestionId: q.id!,
        rowIndex: newRowIndex,
      );
    }
    rowCount.value = newRowIndex;
    recalculateAutoFetchDates(rowIndex: newRowIndex);
    // Auto-expand the newly added row
    expandedRowIndex.value = newRowIndex - 1; // 0-based
    answers.refresh();
  }

  /// Remove a row and re-index rows above it
  void removeRow(int rowIndex) {
    if (rowCount.value <= 1) return; // keep at least 1
    final questions = safetyQuestion.value?.questions ?? [];

    // Remove the target row
    for (final q in questions) {
      answers.remove(_key(q.id!, rowIndex));
    }

    // Shift rows above down by 1
    for (int r = rowIndex + 1; r <= rowCount.value; r++) {
      for (final q in questions) {
        final old = answers.remove(_key(q.id!, r));
        if (old != null) {
          answers[_key(q.id!, r - 1)] = SafetyAnswerModel(
            templateQuestionId: old.templateQuestionId,
            rowIndex: r - 1,
            answer: old.answer,
            makerRemarks: old.makerRemarks,
            mediaFile: old.mediaFile,
            showComment: old.showComment,
          );
        }
      }
    }

    rowCount.value--;
    // Clamp expanded index
    if (expandedRowIndex.value >= rowCount.value) {
      expandedRowIndex.value = rowCount.value - 1;
    }
    answers.refresh();
  }

  Future<File?> exportSignature() async {
    if (signatureController.isEmpty) {
      return null;
    }
    final bytes = await signatureController.toPngBytes();
    if (bytes == null) return null;
    final dir = await getTemporaryDirectory();
    final file = File(
      "${dir.path}/signature.png",
    );
    await file.writeAsBytes(bytes);
    return file;
  }

  @override
  void onInit() {
    super.onInit();
    init();
  }

  init() async {
    await fetchSafetyCategory();
    await fetchSafetyTemplate();
    fetchContractorList();
    loadProject();
  }

  Future<void> loadProject() async {
    final project = await LocalPreference.getSelectedProject();
    selectedProjectId.value = project?.projectId.toString() ?? "";
    contractorName.value = await LocalPreference.getContractorName();
  }

  Future<void> fetchSafetyCategory() async {
    try {
      final orgId = await LocalPreference.getOrg();
      final project = await LocalPreference.getSelectedProject();

      String url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/categories/"
          "?org_id=$orgId"
          "&project_id=${project?.projectId}"
          "&active=true";

      print("fetchSafetyCategory URL: $url");
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        safetyCategory.value = (parsed as List)
            .map((v) => SafetyCategoryModel.fromJson(v))
            .toList();
        print(
            "Fetched safety categories: ${safetyCategory.map((c) => c.name).toList()}");

        final index = safetyCategory.indexWhere(
          (cat) => cat.name?.trim().toLowerCase() == "safety checklist",
        );
        if (index != -1) {
          selectedSafetyCategory.value = safetyCategory[index].id.toString();
        } else if (safetyCategory.isNotEmpty) {
          selectedSafetyCategory.value = safetyCategory.first.id.toString();
        }
        print("Selected safety category ID: ${selectedSafetyCategory.value}");
      }
    } catch (e) {
      log("fetchSafetyCategory Error : $e");
    }
  }

  Future<void> fetchSafetyTemplate() async {
    try {
      isLoading(true);
      final orgId = await LocalPreference.getOrg();
      final project = await LocalPreference.getSelectedProject();
      role.value = await LocalPreference.getRole();
      isMakerInternal.value = await LocalPreference.getIsMakerInternal();
      String url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/templates/"
          "?org_id=$orgId"
          "&project_id=${project?.projectId.toString()}"
          "&category=${selectedSafetyCategory.value}"
          "&status=ACTIVE"
          "&is_latest=true";
      print("fetchSafetyTemplate URL: $url");
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        safetyTemplateCategory.value = (parsed as List)
            .map((v) => SafetyTemplateModel.fromJson(v))
            .toList();
        print(
            "Fetched safety templates count: ${safetyTemplateCategory.length}");
      }
    } catch (e) {
      log("fetchSafetyTemplate Error : $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchSafetyQuestion(String templateID) async {
    try {
      isQuestionLoading.value = true;
      safetyQuestion.value = null;
      safetyInstructionImage.value = "";
      safetyInstructionText.value = "";
      final selectedProject = await LocalPreference.getSelectedProject();
      String url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/templates/$templateID/";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        safetyQuestion.value = SafetyQuestionModel.fromJson(parsed);

        final String? rawImg = _findSafetyInstructionImage(parsed);
        if (rawImg != null && rawImg.isNotEmpty) {
          safetyInstructionImage.value = rawImg;
        }

        final String? rawText = _findSafetyInstructionText(parsed);
        if (rawText != null && rawText.isNotEmpty) {
          safetyInstructionText.value = rawText;
        }

        final String? rawFormat = _findHorizontalFormat(parsed);
        if (rawFormat != null && rawFormat.isNotEmpty) {
          safetyQuestion.value?.horizontalFormat ??= rawFormat;
        }

        headerControllers.clear();

        for (final field in safetyQuestion.value?.headerFields ?? []) {
          final key = field.key ?? "";
          final controllerField = getHeaderController(key);
          String value = field.defaultValue ?? "";

          switch (key) {
            case "project":
              value = selectedProject?.projectName ?? "";
              break;
            case "date_of_inspection":
              value = DateFormat("dd-MM-yyyy").format(DateTime.now());
              break;
            case "inspection_report_no":
              value =
                  "${safetyQuestion.value?.reportHeaderMeta?.inspectionReportPrefix ?? ""}-Auto";
              break;
            case "name_of_contractor":
              if (!(role.value.trim().toLowerCase() == "maker" &&
                  isMakerInternal.value.trim().toLowerCase() == "internal")) {
                value = contractorName.value;
              }
              break;
          }

          controllerField.text = value;
        }

        formatNoController.text =
            safetyQuestion.value?.reportHeaderMeta?.formatNo ?? "";
        revisionNoController.text =
            safetyQuestion.value?.reportHeaderMeta?.revisionNo ?? "";
        issuedDateController.text =
            safetyQuestion.value?.reportHeaderMeta?.issuedDate ?? "";
        revisionDateController.text =
            safetyQuestion.value?.reportHeaderMeta?.revisionDate ?? "";
        projectController.text = selectedProject?.projectName ?? "";
        inspectionReportNoController.text =
            "${safetyQuestion.value?.reportHeaderMeta?.inspectionReportPrefix ?? ""}-Auto";
        dateOfInspectionController.text =
            DateFormat("dd-MM-yyyy").format(DateTime.now());

        // Reset to 1 row
        answers.clear();
        rowCount.value = 1;
        expandedRowIndex.value = 0;

        for (var q in safetyQuestion.value?.questions ?? []) {
          answers[_key(q.id!, 1)] = SafetyAnswerModel(
            templateQuestionId: q.id!,
            rowIndex: 1,
          );
        }
        recalculateAutoFetchDates(rowIndex: 1);
      }
    } catch (e) {
      log("fetchSafetyQuestion Error : $e");
    } finally {
      isQuestionLoading.value = false;
    }
  }

  /// CAMERA IMAGE — now accepts rowIndex
  Future<void> captureQuestionImage(
    int questionId,
    int rowIndex, {
    required ImageSource source,
  }) async {
    XFile? image;

    if (source == ImageSource.camera) {
      image = await Get.to(
        () => const CameraScreen(
          isFrontCamera: false,
        ),
      );
    } else {
      image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
    }

    if (image == null) return;

    final Uint8List? editedBytes = await Get.to(
      () => PhotoAnnotationScreen(
        imagePath: image!.path,
      ),
    );

    if (editedBytes == null) return;

    final tempDir = await getTemporaryDirectory();
    final editedFile = File(
      '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await editedFile.writeAsBytes(editedBytes);

    final key = _key(questionId, rowIndex);
    final old = answers[key];
    if (old == null) return;

    answers[key] = SafetyAnswerModel(
      templateQuestionId: old.templateQuestionId,
      rowIndex: rowIndex,
      answer: old.answer,
      makerRemarks: old.makerRemarks,
      mediaFile: editedFile,
      showComment: old.showComment,
    );

    answers.refresh();
  }

  Future<void> captureSignature() async {
    final XFile? image = await Get.to(
      () => const CameraScreen(
        isFrontCamera: false,
      ),
    );
    if (image != null) {
      makerSignature = File(image.path);
      update();
    }
  }

  void removeQuestionImage(int questionId, int rowIndex) {
    final key = _key(questionId, rowIndex);
    final old = answers[key];
    if (old == null) return;

    answers[key] = SafetyAnswerModel(
      templateQuestionId: old.templateQuestionId,
      rowIndex: rowIndex,
      answer: old.answer,
      makerRemarks: old.makerRemarks,
      mediaFile: null,
      showComment: old.showComment,
    );

    answers.refresh();
  }

  /// SUBMIT
  /// SUBMIT
  Future<void> submitChecklist() async {
    try {
      isSubmitting.value = true;

      final orgId = await LocalPreference.getOrg();
      final project = await LocalPreference.getSelectedProject();

      final String url = "${ApplicationUrl.baseUrlCheckList}"
          "safety/checklists/create-and-submit/"
          "?org_id=$orgId";

      // ============================================================
      // BUILD ANSWERS
      // ============================================================

      final List<Map<String, dynamic>> answerList = [];

      // Files to upload
      final List<File> files = [];

      // Multipart field names corresponding to each file
      final List<String> fileFieldNames = [];

      answers.forEach((key, value) {
        // Add answer JSON
        answerList.add(value.toJson());

        // ==========================================================
        // QUESTION MEDIA
        // Backend expects:
        //
        // maker_media_<question_id>
        //
        // Example:
        // maker_media_3674
        // maker_media_3675
        // ==========================================================

        if (value.mediaFile != null) {
          final questionId = value.templateQuestionId;

          if (questionId != null) {
            files.add(value.mediaFile!);

            fileFieldNames.add(
              "maker_media_$questionId",
            );
          }
        }
      });

      // ============================================================
      // SIGNATURE
      // ============================================================

      final signatureFile = await exportSignature();

      if (signatureFile != null) {
        files.add(signatureFile);
        fileFieldNames.add("maker_signature");
      }

      // ============================================================
      // REPORT META
      // ============================================================

      final Map<String, dynamic> reportMeta = {};

      for (final field in safetyQuestion.value?.headerFields ?? []) {
        final key = field.key ?? "";

        if (key == "name_of_contractor") {
          reportMeta[key] = role.value.trim().toLowerCase() == "maker" &&
                  isMakerInternal.value.trim().toLowerCase() == "internal"
              ? selectedContractorID.value
              : contractorName.value;
        } else {
          reportMeta[key] = getHeaderController(key).text;
        }
      }

      // ============================================================
      // REQUEST FIELDS
      // ============================================================

      final Map<String, dynamic> fields = {
        "template_id": selectedTemplateId.value,
        "project_id": project?.projectId.toString() ?? "",
        "org_id": orgId.toString(),
        "title": safetyQuestion.value?.title ?? "Safety Checklist",
        "report_meta": jsonEncode(reportMeta),
        "answers": jsonEncode(answerList),
      };

      // ============================================================
      // DEBUG LOG
      // ============================================================

      print(
        "==================== SUBMIT CHECKLIST REQUEST ====================",
      );

      print("URL: $url");

      print(
        "Fields: ${jsonEncode(fields)}",
      );

      print(
        "Report Meta: ${jsonEncode(reportMeta)}",
      );

      print(
        "Answers Count: ${answerList.length}",
      );

      print(
        "Answers: ${jsonEncode(answerList)}",
      );

      print(
        "Attached Files (${files.length}):",
      );

      for (int i = 0; i < files.length; i++) {
        print(
          "  [$i] "
          "Field: '${fileFieldNames[i]}' "
          "=> File Path: '${files[i].path}'",
        );
      }

      print(
        "==================================================================",
      );

      // ============================================================
      // API CALL
      // ============================================================

      final response = await postHttpTokenAttchement(
        url,
        fields,
        files,
        fileFieldNames,
      );

      // ============================================================
      // RESPONSE
      // ============================================================

      print(
        "==================== SUBMIT CHECKLIST RESPONSE ====================",
      );

      print(
        "Status Code: ${response.statusCode}",
      );

      print(
        "Response Body: ${response.body}",
      );

      print(
        "===================================================================",
      );

      // ============================================================
      // SUCCESS
      // ============================================================

      if (response.statusCode == 200 || response.statusCode == 201) {
        showToastDialog(
          msg: "Checklist submitted successfully",
        );

        selectedCategoryId.value = "";
        selectedTemplateId.value = "";

        safetyTemplateCategory.clear();

        // IMPORTANT:
        // This was previously:
        // safetyQuestion.value == null;
        //
        // That is a comparison, NOT an assignment.
        safetyQuestion.value = null;

        answers.clear();

        rowCount.value = 1;
        expandedRowIndex.value = 0;

        makeModelController.clear();
        identificationController.clear();
        locationController.clear();
        operatorController.clear();

        signatureController.clear();

        makerSignature = null;

        if (Get.isRegistered<SafetyController>()) {
          Get.find<SafetyController>().fetchSafetyList();
        }

        Get.back(result: true);
      } else {
        showToastDialog(
          msg: "${response.statusCode} Failed to submit",
        );
      }
    } catch (e) {
      print(
        "==================== SUBMIT CHECKLIST ERROR ====================",
      );

      print(
        "Error: $e",
      );

      print(
        "================================================================",
      );

      showToastDialog(
        msg: e.toString(),
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> fetchContractorList() async {
    try {
      final projectID = await LocalPreference.getSelectedProject();
      final orgID = await LocalPreference.getOrg();
      String url =
          "${ApplicationUrl.baseUrlUser}contractors/?org_id=${orgID.toString()}&project_id=${projectID?.projectId.toString()}";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        contractorList.value =
            (parsed as List).map((v) => ContractorModel.fromJson(v)).toList();
      }
    } catch (e) {}
  }

  bool validateChecklist() {
    if (selectedTemplateId.value.trim().isEmpty) {
      showToastDialog(msg: "Please select a template");
      return false;
    }

    /// Dynamic Header Fields Validation
    for (final field in safetyQuestion.value?.headerFields ?? []) {
      final key = field.key ?? "";
      if (key.isEmpty) continue;

      final editable = field.editableByMaker != false;
      final rawLabel = (field.label ?? "").trim();
      final displayLabel =
          rawLabel.isNotEmpty ? (rawLabel.replaceAll('*', '').trim()) : "Field";

      // Validate all editable header fields or required fields from app side
      if (editable || field.required == true) {
        String value = "";

        if (key == "name_of_contractor") {
          final isInternalMaker = role.value.trim().toLowerCase() == "maker" &&
              isMakerInternal.value.trim().toLowerCase() == "internal";

          value = isInternalMaker
              ? selectedContractorID.value.trim()
              : contractorName.value.trim();

          if (value.isEmpty) {
            showToastDialog(msg: "Please select contractor");
            return false;
          }
          continue;
        }

        value = getHeaderController(key).text.trim();

        if (value.isEmpty) {
          showToastDialog(
            msg: "$displayLabel is required",
          );
          return false;
        }
      }
    }

    final questions = safetyQuestion.value?.questions ?? [];
    if (questions.isEmpty) {
      showToastDialog(msg: "No checklist questions found");
      return false;
    }

    // Validate all rows
    for (int r = 1; r <= rowCount.value; r++) {
      for (final question in questions) {
        final answer = answers[_key(question.id!, r)];
        if (answer == null || answer.answer.trim().isEmpty) {
          showToastDialog(
            msg: "Please answer all questions in Item $r",
          );
          // Auto-expand that row
          expandedRowIndex.value = r - 1;
          return false;
        }
      }
    }

    final hasSignature = signatureController.value.isNotEmpty;
    if (!hasSignature) {
      showToastDialog(msg: "Please add your signature");
      return false;
    }

    return true;
  }
}
