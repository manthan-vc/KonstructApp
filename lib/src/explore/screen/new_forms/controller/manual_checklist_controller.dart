// Dart imports:
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/function_constant.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/new_forms/model/assign_user_model.dart';
import 'package:konstruct/src/explore/screen/new_forms/model/manual_checklist_model.dart';
import 'package:konstruct/src/explore/screen/new_forms/model/manual_question_model.dart';
import 'package:konstruct/widget/custom_image_widget.dart';
import 'package:konstruct/widget/pdfView/pdf_viewer_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../../widget/camera/custom_camera.dart';
import '../../../../../widget/photoView/photo_view.dart';
import '../../../../../widget/photo_annotation_screen.dart';
import '../model/assign_user_role_model.dart';

class ManualChecklistController extends GetxController {
  RxBool isLoading = false.obs;

  var allManualList = <ManualChecklistModel>[].obs;
  var filteredManualList = <ManualChecklistModel>[].obs;

  RxnString selectedStatus = RxnString();
  RxnString selectedTower = RxnString();
  RxSet<String> selectedTowers = <String>{}.obs;
  RxnString selectedPhase = RxnString();
  RxnString selectedCategory = RxnString();
  RxSet<String> selectedCategories = <String>{}.obs;
  RxnString selectedFromDate = RxnString();
  RxnString selectedToDate = RxnString();
  RxnString selectedDate = RxnString();
  RxnString selectedTime = RxnString();

  var masterManualList = <ManualChecklistModel>[];

  List<ManualChecklistModel> get _optionsSource =>
      masterManualList.isNotEmpty ? masterManualList : allManualList;

  List<String> get statusOptions => _optionsSource
      .map((e) => (e.status ?? '').trim())
      .where((e) => e.isNotEmpty)
      .toSet()
      .toList()
    ..sort();

  List<String> get towerOptions => _optionsSource
      .map((e) => (e.towerName ?? '').trim())
      .where((e) => e.isNotEmpty)
      .toSet()
      .toList()
    ..sort();

  List<String> get phaseOptions => _optionsSource
      .map((e) => (e.phaseName ?? '').trim())
      .where((e) => e.isNotEmpty)
      .toSet()
      .toList()
    ..sort();

  // Only keep this if category exists in model/api
  List<String> get categoryOptions => _optionsSource
      .map((e) => (e.templateName ?? '').trim())
      .where((e) => e.isNotEmpty)
      .toSet()
      .toList()
    ..sort();

  Future<void> fetchManualChecklist() async {
    try {
      isLoading(true);
      final role = await LocalPreference.getRole();
      final selectedProject = await LocalPreference.getSelectedProject();

      final queryParams = <String, String>{};
      if (role.isNotEmpty) {
        queryParams['role'] = role;
      }
      if (selectedProject?.projectId != null) {
        queryParams['project_id'] = selectedProject!.projectId.toString();
      }
      if (selectedStatus.value != null && selectedStatus.value!.isNotEmpty) {
        queryParams['status'] = selectedStatus.value!;
      }
      final targetCategory = selectedCategory.value ??
          (selectedCategories.isNotEmpty ? selectedCategories.first : null);
      if (targetCategory != null && targetCategory.isNotEmpty) {
        final matched = _optionsSource.firstWhereOrNull(
          (e) =>
              (e.templateName ?? '').toLowerCase() ==
              targetCategory.toLowerCase(),
        );
        if (matched?.template != null) {
          queryParams['template_id'] = matched!.template.toString();
        }
      }
      if (selectedFromDate.value != null &&
          selectedFromDate.value!.isNotEmpty) {
        queryParams['from_date'] = selectedFromDate.value!;
      }
      if (selectedToDate.value != null && selectedToDate.value!.isNotEmpty) {
        queryParams['to_date'] = selectedToDate.value!;
      }
      if (selectedDate.value != null && selectedDate.value!.isNotEmpty) {
        queryParams['date'] = selectedDate.value!;
      } else if (selectedFromDate.value != null &&
          selectedToDate.value != null &&
          selectedFromDate.value == selectedToDate.value) {
        queryParams['date'] = selectedFromDate.value!;
      }
      if (selectedTime.value != null && selectedTime.value!.isNotEmpty) {
        queryParams['time'] = selectedTime.value!;
      }

      final uri =
          Uri.parse("${ApplicationUrl.baseUrlCheckList}manual-checklists/")
              .replace(
                  queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await getHttp(uri.toString());
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final list = (parsed as List)
            .map((v) {
              final model = ManualChecklistModel.fromJson(v);
              if ((model.projectName == null ||
                      model.projectName!.trim().isEmpty) &&
                  selectedProject?.projectName != null) {
                model.projectName = selectedProject!.projectName;
              }
              return model;
            })
            .where((item) =>
                selectedProject?.projectId == null ||
                item.projectId == selectedProject?.projectId)
            .toList();

        if (!hasActiveFilters || masterManualList.isEmpty) {
          masterManualList = List.from(list);
        }
        allManualList.assignAll(list);
        _applyLocalFilters();
      } else {}
    } catch (e) {
    } finally {
      isLoading(false);
    }
  }

  void _applyLocalFilters() {
    final result = allManualList.where((item) {
      final matchStatus = selectedStatus.value == null ||
          (item.status ?? '').toLowerCase() ==
              selectedStatus.value!.toLowerCase();

      final matchTower = () {
        if (selectedTowers.isNotEmpty) {
          return selectedTowers.any(
              (t) => (item.towerName ?? '').toLowerCase() == t.toLowerCase());
        }
        if (selectedTower.value != null && selectedTower.value!.isNotEmpty) {
          return (item.towerName ?? '').toLowerCase() ==
              selectedTower.value!.toLowerCase();
        }
        return true;
      }();

      final matchPhase = selectedPhase.value == null ||
          (item.phaseName ?? '').toLowerCase() ==
              selectedPhase.value!.toLowerCase();

      final matchCategory = () {
        if (selectedCategories.isNotEmpty) {
          return selectedCategories.any((c) =>
              (item.templateName ?? '').toLowerCase() == c.toLowerCase());
        }
        if (selectedCategory.value != null &&
            selectedCategory.value!.isNotEmpty) {
          return (item.templateName ?? '').toLowerCase() ==
              selectedCategory.value!.toLowerCase();
        }
        return true;
      }();

      final matchDate = () {
        final from = selectedFromDate.value ?? selectedDate.value;
        final to = selectedToDate.value ?? selectedDate.value;
        if (from == null && to == null) return true;

        final itemDateStr = item.checklistDate ??
            (item.createdAt != null && item.createdAt!.length >= 10
                ? item.createdAt!.substring(0, 10)
                : null);
        if (itemDateStr == null) return false;

        if (from != null && to != null) {
          return itemDateStr.compareTo(from) >= 0 &&
              itemDateStr.compareTo(to) <= 0;
        } else if (from != null) {
          return itemDateStr.compareTo(from) >= 0;
        } else if (to != null) {
          return itemDateStr.compareTo(to) <= 0;
        }
        return true;
      }();

      final matchTime = () {
        if (selectedTime.value == null || selectedTime.value!.isEmpty) {
          return true;
        }
        final itemTimeStr = item.checklistTime;
        if (itemTimeStr == null) return false;
        return itemTimeStr.startsWith(selectedTime.value!);
      }();

      return matchStatus &&
          matchTower &&
          matchPhase &&
          matchCategory &&
          matchDate &&
          matchTime;
    }).toList();

    filteredManualList.assignAll(result);
  }

  void applyFilters() {
    _applyLocalFilters();
    fetchManualChecklist();
  }

  void clearFilters() {
    selectedStatus.value = null;
    selectedTower.value = null;
    selectedTowers.clear();
    selectedPhase.value = null;
    selectedCategory.value = null;
    selectedCategories.clear();
    selectedFromDate.value = null;
    selectedToDate.value = null;
    selectedDate.value = null;
    selectedTime.value = null;
    applyFilters();
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  int get activeFilterCount {
    int count = 0;
    if (selectedStatus.value != null && selectedStatus.value!.isNotEmpty)
      count++;
    if (selectedTowers.isNotEmpty) {
      count += selectedTowers.length;
    } else if (selectedTower.value != null && selectedTower.value!.isNotEmpty) {
      count++;
    }
    if (selectedPhase.value != null && selectedPhase.value!.isNotEmpty) count++;
    if (selectedCategories.isNotEmpty) {
      count += selectedCategories.length;
    } else if (selectedCategory.value != null &&
        selectedCategory.value!.isNotEmpty) {
      count++;
    }
    if (selectedFromDate.value != null ||
        selectedToDate.value != null ||
        selectedDate.value != null) {
      count++;
    }
    if (selectedTime.value != null && selectedTime.value!.isNotEmpty) count++;
    return count;
  }

  RxBool isQuestionLoading = false.obs;
  var questions = Rxn<ManualQuestionModel>();

  Future<bool> fetchManualQuestion(String id) async {
    try {
      isQuestionLoading(true);
      final role = await LocalPreference.getRole();
      String url =
          "${ApplicationUrl.baseUrlCheckList}manual-checklists/$id/?role=$role";
      log("fetchManualQuestion: calling $url");
      final response = await getHttp(url);
      log("fetchManualQuestion: status=${response.statusCode}");

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final model = ManualQuestionModel.fromJson(parsed);
        if (model.questionThreads != null &&
            model.questionThreads!.isNotEmpty) {
          questions.value = model;
          log("fetchManualQuestion: successfully loaded questions for form #$id");
          return true;
        }
      }

      // Fallback: If id was invalid (e.g. notification row id or year) or returned 404,
      // load the checklist list to locate the correct form (e.g. the newly created form)
      log("fetchManualQuestion: Form #$id did not return questions (status: ${response.statusCode}). Attempting fallback to checklist list...");
      if (allManualList.isEmpty) {
        await fetchManualChecklist();
      }

      if (allManualList.isNotEmpty) {
        final match =
            allManualList.firstWhereOrNull((m) => m.id?.toString() == id);
        final String? fallbackId =
            match?.id?.toString() ?? allManualList.first.id?.toString();

        if (fallbackId != null && fallbackId != id) {
          log("fetchManualQuestion: trying fallback form ID $fallbackId");
          String fallbackUrl =
              "${ApplicationUrl.baseUrlCheckList}manual-checklists/$fallbackId/?role=$role";
          final fbResponse = await getHttp(fallbackUrl);
          if (fbResponse.statusCode == 200) {
            final parsed = jsonDecode(fbResponse.body);
            final model = ManualQuestionModel.fromJson(parsed);
            if (model.questionThreads != null &&
                model.questionThreads!.isNotEmpty) {
              questions.value = model;
              log("fetchManualQuestion: fallback succeeded for form #$fallbackId");
              return true;
            }
          }
        }
      }
      return false;
    } catch (e) {
      log("fetchManualQuestion error: $e");
      return false;
    } finally {
      isQuestionLoading(false);
    }
  }

  var userList = <AssignUserRoleModel>[].obs;
  final selectedUsers = <AssignUserRoleModel>[].obs;

  Future<void> fetchUser() async {
    try {
      final project = await LocalPreference.getSelectedProject();

      String url = "${ApplicationUrl.baseUrlUser}"
          "user-list/list/?project_id="
          "${project?.projectId.toString()}";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        final users =
            (parsed as List).map((v) => AssignUserModel.fromJson(v)).toList();
        List<AssignUserRoleModel> flattenedUsers = [];
        for (final user in users) {
          for (final role in user.roles ?? []) {
            flattenedUsers.add(
              AssignUserRoleModel(
                userId: user.userId,
                firstName: user.firstName,
                lastName: user.lastName,
                role: role,
              ),
            );
          }
        }
        userList.value = flattenedUsers;
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  var isPDFView = <String, bool>{}.obs;

  Future<void> viewFormReport({required String formID}) async {
    final key = formID;
    try {
      isPDFView[key] = true;
      final role = await LocalPreference.getRole();
      final url =
          "${ApplicationUrl.baseUrlCheckList}manual-checklists/$formID/report/?role=$role";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final filePath = "${tempDir.path}/form_$formID.pdf";
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        Get.to(() => PdfViewerScreen(
              filePath: file.path,
              fileName: "Form Report",
              isPreviewFile: true,
              onDownload: () async {
                await downloadFormReport(formID: formID);
              },
            ));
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
      isPDFView[key] = false;
    }
  }

  var isPdfLoading = false.obs;

  Future<void> downloadFormReport({
    required String formID,
  }) async {
    try {
      isPdfLoading.value = true;
      final role = await LocalPreference.getRole();
      final url =
          "${ApplicationUrl.baseUrlCheckList}manual-checklists/$formID/report/?role=$role";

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
          "form_"
          "${formID}_"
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

  @override
  void onInit() {
    super.onInit();
    loadCurrentRole();
    fetchManualChecklist();
    fetchUser();
  }

  final selectedOptions = <int, int>{}.obs;
  final comments = <int, String>{}.obs;
  final questionImages = <int, List<File>>{}.obs;

  final commonAssignedUserId = 0.obs;

  void onOptionSelected(int threadId, int optionId) {
    selectedOptions[threadId] = optionId;
  }

  void setComment(int threadId, String value) {
    comments[threadId] = value;
  }

  Future<File> _compressImageIfNeeded(File file,
      {int maxBytes = 400 * 1024}) async {
    try {
      final originalSize = await file.length();
      if (originalSize <= maxBytes) return file;

      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/form_img_${DateTime.now().microsecondsSinceEpoch}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70,
        minWidth: 1280,
        minHeight: 1280,
        format: CompressFormat.jpeg,
        keepExif: false,
        autoCorrectionAngle: true,
      );

      if (compressedFile != null) {
        return File(compressedFile.path);
      }
      return file;
    } catch (e) {
      debugPrint("Error compressing image: $e");
      return file;
    }
  }

  Future<void> pickImageForQuestion(
    int threadId,
  ) async {
    try {
      final XFile? capturedImage = await Get.to<XFile>(
        () => const CameraScreen(
          isFrontCamera: false,
        ),
      );
      if (capturedImage == null) {
        return;
      }
      final editedBytes = await Get.to(
        () => PhotoAnnotationScreen(
          imagePath: capturedImage.path,
        ),
      );
      File finalFile;
      if (editedBytes != null) {
        final dir = await getTemporaryDirectory();
        final file = File(
          "${dir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg",
        );
        await file.writeAsBytes(
          editedBytes,
        );
        finalFile = file;
      } else {
        finalFile = File(
          capturedImage.path,
        );
      }

      final compressedFile = await _compressImageIfNeeded(finalFile);
      final existing = questionImages[threadId] ?? [];
      existing.add(compressedFile);
      questionImages[threadId] = existing;
      questionImages.refresh();
    } catch (e) {
      showToastDialog(
        msg: "Failed to capture image",
      );
    }
  }

  Future<bool> canCurrentUserEditQuestion(
    QuestionThreads thread,
  ) async {
    final currentRole = await LocalPreference.getRole();
    final assignees = thread.currentAssignees ?? [];
    return assignees.any(
      (e) => e.role == currentRole,
    );
  }

  String currentUserRole = "";

  Future<void> loadCurrentRole() async {
    currentUserRole = await LocalPreference.getRole();
  }

  bool isQuestionEditable(
    QuestionThreads thread,
  ) {
    final assignees = thread.currentAssignees ?? [];
    return assignees.any(
      (e) => e.role?.toLowerCase() == currentUserRole.toLowerCase(),
    );
  }

  final selectedQuestionIds = <int>{}.obs;

  void toggleQuestionSelection(int threadId) {
    if (selectedQuestionIds.contains(threadId)) {
      selectedQuestionIds.remove(threadId);
    } else {
      selectedQuestionIds.add(threadId);
    }
  }

  void toggleUserSelection(
    AssignUserRoleModel user,
  ) {
    final exists = selectedUsers.any(
      (e) => e.userId == user.userId && e.role == user.role,
    );
    if (exists) {
      selectedUsers.removeWhere(
        (e) => e.userId == user.userId && e.role == user.role,
      );
    } else {
      selectedUsers.add(user);
    }
  }

  final questionActionLoading = <int, bool>{}.obs;
  RxBool isSubmitting = false.obs;
  RxBool isCompleting = false.obs;

  bool get canCompleteQuestion {
    final role = currentUserRole.toUpperCase();
    return role == "CHECKER" || role == "QUALITY ENGINEER";
  }

  void openCommentSheet(BuildContext context, QuestionThreads thread) {
    final threadId = thread.id ?? 0;
    final textController =
        TextEditingController(text: comments[threadId] ?? "");
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              Text(
                thread.question?.title ?? "Question",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: "Write comment",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setComment(threadId, textController.text.trim());
                    Get.back();
                  },
                  child: const Text("Save Comment"),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<void> openLogsSheet(
    BuildContext context,
    QuestionThreads thread,
  ) async {
    final threadId = thread.id ?? 0;

    /// CLEAR PREVIOUS QUESTION LOGS
    questionTimeline.remove(
      threadId,
    );
    await fetchQuestionTimeline(
      threadId,
    );

    Get.bottomSheet(
      Obx(() {
        final logs = questionTimeline[threadId] ?? [];
        return Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    "Timeline",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      /// CLEAR WHEN CLOSE
                      questionTimeline.remove(
                        threadId,
                      );
                      Get.back();
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (timelineLoading.value)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (logs.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      "No logs available",
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: logs.length,
                    separatorBuilder: (_, __) => const SizedBox(
                      height: 14,
                    ),
                    itemBuilder: (_, index) {
                      final item = logs[index];
                      final assignedUsers = item["assigned_users"] ?? [];
                      final responseImages = item["response_images"] ?? [];

                      return Container(
                        padding: const EdgeInsets.all(
                          14,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xffF8FAFC,
                          ),
                          borderRadius: BorderRadius.circular(
                            16,
                          ),
                          border: Border.all(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// ACTION

                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withValues(
                                      alpha: 0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      30,
                                    ),
                                  ),
                                  child: Text(
                                    item["action"] ?? "-",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  item["status"] ?? "-",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            /// LABEL

                            Text(
                              item["action_label"] ?? "-",
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            /// REMARKS

                            if (item["response_remarks"] != null)
                              Text(
                                item["response_remarks"],
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                ),
                              ),

                            if (item["remarks"] != null) ...[
                              const SizedBox(
                                height: 6,
                              ),
                              Text(
                                item["remarks"],
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],

                            /// OPTION

                            if (item["selected_option"] != null) ...[
                              const SizedBox(
                                height: 10,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(
                                    alpha: 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    30,
                                  ),
                                ),
                                child: Text(
                                  item["selected_option"]["name"] ?? "-",
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],

                            /// ASSIGNED USERS

                            if (assignedUsers.isNotEmpty) ...[
                              const SizedBox(
                                height: 12,
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: assignedUsers.map<Widget>(
                                  (user) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.withValues(
                                          alpha: 0.10,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          30,
                                        ),
                                      ),
                                      child: Text(
                                        "${user["role"]} • "
                                        "${user["status"]}",
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    );
                                  },
                                ).toList(),
                              ),
                            ],

                            /// IMAGES

                            if (responseImages.isNotEmpty) ...[
                              const SizedBox(
                                height: 12,
                              ),
                              SizedBox(
                                height: 80,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: responseImages.length,
                                  separatorBuilder: (_, __) => const SizedBox(
                                    width: 10,
                                  ),
                                  itemBuilder: (_, imageIndex) {
                                    final image = responseImages[imageIndex];

                                    return GestureDetector(
                                      onTap: () {
                                        Get.to(() => PhotoViewScreen(
                                              imageUrl:
                                                  "${ApplicationUrl.baseUrlCheckList}${image["image"]}",
                                            ));
                                      },
                                      child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: CustomImageWidget(
                                              url:
                                                  "${ApplicationUrl.baseUrlCheckList}${image["image"]}",
                                              width: 80,
                                              height: 80,
                                              errorIconSize: 15)),
                                    );
                                  },
                                ),
                              ),
                            ],

                            const SizedBox(
                              height: 12,
                            ),

                            /// TIME

                            Text(
                              FunctionConstant.formatDateTime(
                                  item["acted_at"] ?? "-"),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      }),
      isScrollControlled: true,
    ).whenComplete(() {
      /// CLEAR AFTER CLOSE

      questionTimeline.remove(
        threadId,
      );
    });
  }

  Future<void> submitManualAnswers(
    String checklistId,
  ) async {
    if (selectedQuestionIds.isEmpty) {
      showToastDialog(msg: "Please select at least one question");
      return;
    }
    if (selectedUsers.isEmpty) {
      showToastDialog(msg: "Please select assigned users");
      return;
    }

    try {
      isSubmitting.value = true;

      final role = await LocalPreference.getRole();
      final selectedQuestions = List<int>.from(selectedQuestionIds);
      final String submitUrl =
          "${ApplicationUrl.baseUrlCheckList}manual-checklists/questions/respond/";

      // ─── Validate all questions upfront before firing any request ───────────
      final validThreads = <_SubmitThreadPayload>[];

      for (final threadId in selectedQuestions) {
        final selectedOption = selectedOptions[threadId];
        if (selectedOption == null) {
          showToastDialog(
              msg: "Please select option for all selected questions");
          isSubmitting.value = false;
          return;
        }

        final thread = questions.value?.questionThreads
            ?.firstWhereOrNull((e) => e.id == threadId);
        if (thread == null) continue;

        final requiresPhoto = thread.question?.photoRequired == true;
        final uploadedImages = questionImages[threadId] ?? [];

        if (requiresPhoto && uploadedImages.isEmpty) {
          showToastDialog(
            msg:
                "Photo required for: ${thread.question?.title ?? 'Q$threadId'}",
          );
          isSubmitting.value = false;
          return;
        }

        // Compress images in parallel to keep payload tiny (< 350KB each) and speed up uploads
        final compressedImages = await Future.wait(
          uploadedImages
              .map((f) => _compressImageIfNeeded(f, maxBytes: 350 * 1024)),
        );

        final routing =
            thread.routings?.isNotEmpty == true ? thread.routings!.last : null;

        validThreads.add(_SubmitThreadPayload(
          threadId: threadId,
          thread: thread,
          payload: {
            "thread": threadId.toString(),
            "routing": routing?.id?.toString() ?? "",
            "role": role,
            "assigned_to": jsonEncode(
              selectedUsers
                  .map((user) => {
                        "user_id": user.userId,
                        "name": "${user.firstName ?? ''} ${user.lastName ?? ''}"
                            .trim(),
                        "role": user.role ?? "",
                      })
                  .toList(),
            ),
            "selected_option": selectedOption.toString(),
            "remarks": comments[threadId] ?? "",
          },
          images: compressedImages,
          fileFieldNames: List.generate(
            compressedImages.length,
            (_) => "uploaded_images",
          ),
        ));
      }

      if (validThreads.isEmpty) {
        isSubmitting.value = false;
        return;
      }

      // ─── Fire ALL requests in parallel ──────────────────────────────────────
      final results = await Future.wait(
        validThreads.map((t) => postHttpTokenAttchement(
              submitUrl,
              t.payload,
              t.images,
              t.fileFieldNames,
            )),
      );

      // ─── Process results ─────────────────────────────────────────────────────
      int successCount = 0;
      for (int i = 0; i < results.length; i++) {
        final response = results[i];
        final t = validThreads[i];

        if (response.statusCode == 200 || response.statusCode == 201) {
          successCount++;
          t.thread.currentAssignees = selectedUsers.map((e) {
            return CurrentAssignees(role: e.role);
          }).toList();
          comments.remove(t.threadId);
          questionImages.remove(t.threadId);
        } else {
          showToastDialog(msg: "Failed to submit Q${t.threadId}");
        }
      }

      comments.refresh();
      questionImages.refresh();

      await fetchManualQuestion(checklistId);

      if (successCount > 0) {
        showToastDialog(
          msg: successCount == validThreads.length
              ? "All questions submitted successfully"
              : "$successCount of ${validThreads.length} questions submitted",
        );
      }
    } catch (e) {
      showToastDialog(msg: e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> completeQuestions(
    String checklistId,
  ) async {
    try {
      if (selectedQuestionIds.isEmpty) {
        showToastDialog(
          msg: "Please select at least one question",
        );
        return;
      }

      isCompleting.value = true;
      final selectedQuestions = List<int>.from(selectedQuestionIds);

      // Pre-check if any selected questions haven't been attempted at all
      final unattemptedSelected = questions.value?.questionThreads
          ?.where((qt) =>
              selectedQuestionIds.contains(qt.id) &&
              (qt.responses == null || qt.responses!.isEmpty) &&
              (qt.latestAction == null || qt.latestAction!.trim().isEmpty))
          .toList();

      if (unattemptedSelected != null && unattemptedSelected.isNotEmpty) {
        _showCannotCompleteDialog(
          message:
              "Please select only questions that have been attempted at least once. Only attempted questions can be completed.",
        );
        isCompleting.value = false;
        return;
      }

      String? firstErrorMessage;

      for (final threadId in selectedQuestions) {
        try {
          questionActionLoading[threadId] = true;
          questionActionLoading.refresh();
          final payload = {
            "thread_id": threadId.toString(),
            "remarks": comments[threadId] ?? "",
            "role": currentUserRole,
          };

          String url = "${ApplicationUrl.baseUrlCheckList}"
              "manual-checklists/questions/complete/";

          final response = await postHttpToken(
            url,
            jsonEncode(payload),
          );

          if (response.statusCode == 200 || response.statusCode == 201) {
            /// CLEAR ONLY SUCCESS QUESTION
            comments.remove(threadId);
            questionImages.remove(threadId);
            selectedOptions.remove(threadId);
            selectedQuestionIds.remove(
              threadId,
            );
            comments.refresh();
            questionImages.refresh();
            selectedOptions.refresh();
            selectedQuestionIds.refresh();
          } else {
            final errorMsg = _extractErrorMessage(response.body);
            firstErrorMessage ??= errorMsg;
            log("Complete error (${response.statusCode}): ${response.body}");
          }
        } catch (e) {
          firstErrorMessage ??= e.toString();
        } finally {
          questionActionLoading[threadId] = false;
          questionActionLoading.refresh();
        }
      }

      if (firstErrorMessage != null) {
        _showCannotCompleteDialog(message: firstErrorMessage);
      }

      await fetchManualQuestion(
        checklistId,
      );
    } catch (e) {
      showToastDialog(
        msg: e.toString(),
      );
    } finally {
      isCompleting.value = false;
    }
  }

  void _showCannotCompleteDialog({String? title, required String message}) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amber.shade800,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title ?? "Cannot Complete Question",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstant.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Get.back(),
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  String _extractErrorMessage(dynamic body) {
    try {
      final decoded = (body is String) ? jsonDecode(body) : body;
      String rawError = "";
      if (decoded is Map) {
        if (decoded['message'] != null &&
            decoded['message'].toString().trim().isNotEmpty) {
          rawError = decoded['message'].toString();
        } else if (decoded['detail'] != null &&
            decoded['detail'].toString().trim().isNotEmpty) {
          rawError = decoded['detail'].toString();
        } else if (decoded['error'] != null &&
            decoded['error'].toString().trim().isNotEmpty) {
          rawError = decoded['error'].toString();
        } else if (decoded['error_message'] != null &&
            decoded['error_message'].toString().trim().isNotEmpty) {
          rawError = decoded['error_message'].toString();
        } else if (decoded['non_field_errors'] != null) {
          final nfe = decoded['non_field_errors'];
          if (nfe is List && nfe.isNotEmpty) {
            rawError = nfe.first.toString();
          } else {
            rawError = nfe.toString();
          }
        } else {
          for (final entry in decoded.entries) {
            final val = entry.value;
            if (val is List && val.isNotEmpty) {
              rawError =
                  "${entry.key.toString().capitalizeFirst ?? entry.key}: ${val.first}";
              break;
            }
            if (val is String && val.trim().isNotEmpty) {
              rawError =
                  "${entry.key.toString().capitalizeFirst ?? entry.key}: $val";
              break;
            }
          }
        }
      } else if (decoded is List && decoded.isNotEmpty) {
        rawError = decoded.first.toString();
      }

      if (rawError.isNotEmpty) {
        final rawLower = rawError.toLowerCase();
        if (rawLower.contains("without any response") ||
            rawLower.contains("cannot complete") ||
            rawLower.contains("response") ||
            rawLower.contains("not attempted") ||
            rawLower.contains("at least one") ||
            rawLower.contains("attempted")) {
          return "Please select only questions that have been attempted at least once. Only attempted questions can be completed.";
        }
        return rawError.replaceAll(RegExp(r'^\[|\]$'), '').trim();
      }
    } catch (_) {}
    return "Please select only questions that have been attempted at least once. Only attempted questions can be completed.";
  }

  final questionTimeline = <int, List<dynamic>>{}.obs;
  final timelineLoading = false.obs;

  Future<void> fetchQuestionTimeline(
    int threadId,
  ) async {
    try {
      timelineLoading(true);

      String url = "${ApplicationUrl.baseUrlCheckList}"
          "manual-checklists/questions/"
          "$threadId/timeline/";

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);

        questionTimeline[threadId] = parsed;

        questionTimeline.refresh();
      } else {
        showToastDialog(
          msg: "Failed to load timeline",
        );
      }
    } catch (e) {
      debugPrint(e.toString());

      showToastDialog(
        msg: e.toString(),
      );
    } finally {
      timelineLoading(false);
    }
  }
}

// ─── Helper to bundle per-thread data for parallel submission ────────────────
class _SubmitThreadPayload {
  final int threadId;
  final QuestionThreads thread;
  final Map<String, String> payload;
  final List<File> images;
  final List<String> fileFieldNames;

  _SubmitThreadPayload({
    required this.threadId,
    required this.thread,
    required this.payload,
    required this.images,
    required this.fileFieldNames,
  });
}
