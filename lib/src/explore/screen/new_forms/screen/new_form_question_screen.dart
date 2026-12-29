// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/function_constant.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/new_form_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_image_widget.dart';
import '../../../../../widget/custom_text_t.dart';
import '../controller/manual_checklist_controller.dart';
import '../model/assign_user_role_model.dart';
import '../model/manual_question_model.dart';

class NewFormQuestionScreen extends StatefulWidget {
  const NewFormQuestionScreen({
    super.key,
    required this.id,
  });

  final String id;

  @override
  State<NewFormQuestionScreen> createState() => _NewFormQuestionScreenState();
}

class _NewFormQuestionScreenState extends State<NewFormQuestionScreen> {
  final ManualChecklistController controller =
      Get.isRegistered<ManualChecklistController>()
          ? Get.find<ManualChecklistController>()
          : Get.put(ManualChecklistController());

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    await controller.fetchManualQuestion(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),
      appBar: CustomAppBar(title: "Question"),
      body: Obx(() {
        if (controller.isQuestionLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.questions.value;
        final threads = data?.questionThreads ?? [];

        if (data == null || threads.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.assignment_outlined,
                      size: 44,
                      color: Colors.orange.shade700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TText(
                    "No questions available",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  TText(
                    "We couldn't retrieve questions for this form. Please retry or browse existing forms.",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstant.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                        ),
                        onPressed: _loadQuestions,
                        icon: const Icon(Icons.refresh_rounded,
                            size: 18, color: Colors.white),
                        label: const Text(
                          "Retry",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                        ),
                        onPressed: () => Get.off(() => const NewFormScreen()),
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: const Text(
                          "Forms List",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      "${data.towerName} - ${data.floorName} - ${data.locationText}",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TText(
                      data.templateName ?? "",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TText(
                      "Total Questions: ${threads.length}",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFDE68A),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Colors.amber.shade800,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.amber.shade900,
                            height: 1.4,
                          ),
                          children: const [
                            TextSpan(
                              text: "Note: ",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text:
                                  "Please note that only the name displayed against each question can take action. Ensure you switch to the correct Maker or Checker role before attempting questions from the Home Screen. Each question must be attempted at least once and can be completed by the Checker only.",
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListView.separated(
                itemCount: threads.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = threads[index];
                  return QuestionCard(
                    index: index,
                    thread: item,
                    controller: controller,
                  );
                },
              ),
              const SizedBox(height: 16),
              if (data.status?.trim().toLowerCase() != "completed")
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Assign User",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Obx(() {
                        return InkWell(
                          onTap: () {
                            _showUserSelectionSheet(
                              context,
                              controller,
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xffF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Assign Users",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (controller.selectedUsers.isEmpty)
                                  Text(
                                    "Tap to select users",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  )
                                else
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children:
                                        controller.selectedUsers.map((user) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.withValues(
                                            alpha: 0.10,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: Text(
                                          user.displayName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: Obx(() {
                                final isSubmitting =
                                    controller.isSubmitting.value;
                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ColorConstant.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: isSubmitting
                                      ? null
                                      : () {
                                          controller.submitManualAnswers(
                                            widget.id,
                                          );
                                        },
                                  child: isSubmitting
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          "Submit",
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                );
                              }),
                            ),
                          ),
                          if (controller.canCompleteQuestion) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 52,
                                child: Obx(() {
                                  final isCompleting =
                                      controller.isCompleting.value;
                                  return ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          14,
                                        ),
                                      ),
                                    ),
                                    onPressed: isCompleting
                                        ? null
                                        : () {
                                            controller.completeQuestions(
                                              widget.id,
                                            );
                                          },
                                    child: isCompleting
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Text(
                                            "Complete",
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  void _showUserSelectionSheet(
    BuildContext context,
    ManualChecklistController controller,
  ) {
    final searchController = TextEditingController();
    final RxList<AssignUserRoleModel> filteredUsers =
        <AssignUserRoleModel>[].obs;
    filteredUsers.assignAll(
      controller.userList,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Obx(() {
              return Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.75,
                  child: Column(
                    children: [
                      TextField(
                        controller: searchController,
                        decoration: const InputDecoration(
                          hintText: "Search users",
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (value) {
                          filteredUsers.assignAll(
                            controller.userList.where((user) {
                              final text = "${user.firstName} "
                                      "${user.lastName} "
                                      "${user.role}"
                                  .toLowerCase();

                              return text.contains(
                                value.toLowerCase(),
                              );
                            }).toList(),
                          );

                          setSheetState(() {});
                        },
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView.builder(
                          itemCount: filteredUsers.length,
                          itemBuilder: (_, index) {
                            final user = filteredUsers[index];

                            final isSelected = controller.selectedUsers.any(
                              (e) =>
                                  e.userId == user.userId &&
                                  e.role == user.role,
                            );

                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (_) {
                                controller.toggleUserSelection(
                                  user,
                                );

                                setSheetState(() {});
                              },
                              title: Text(
                                user.displayName,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            });
          },
        );
      },
    );
  }
}

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.index,
    required this.thread,
    required this.controller,
  });

  final int index;
  final QuestionThreads thread;
  final ManualChecklistController controller;

  @override
  Widget build(BuildContext context) {
    final question = thread.question;
    final options = question?.options ?? [];
    final isCompletedChecklist =
        controller.questions.value?.status?.toLowerCase() == "completed";
    final currentAssignees = thread.currentAssignees ?? [];
    final canEdit = controller.isQuestionEditable(thread);
    final isQuestionLoading =
        controller.questionActionLoading[thread.id] == true;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Obx(() {
                final isChecked = controller.selectedQuestionIds.contains(
                  thread.id,
                );
                if (!canEdit || isCompletedChecklist) {
                  return SizedBox.shrink();
                }
                return Checkbox(
                  value: isChecked,
                  onChanged: isCompletedChecklist
                      ? null
                      : (_) {
                          controller.toggleQuestionSelection(
                            thread.id ?? 0,
                          );
                        },
                );
              }),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: ColorConstant.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "Q${index + 1}",
                  style: TextStyle(
                    color: ColorConstant.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if ((question?.section?.title ?? "").isNotEmpty)
                Text(
                  question!.section!.title ?? "",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question?.title ?? "No question title",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (isQuestionLoading)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(
                  alpha: 0.10,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "Submitting...",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.blue,
                ),
              ),
            ),
          if (currentAssignees.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: currentAssignees.map((assignee) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    assignee.name ?? "-",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.orange,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (question?.photoRequired == true)
            Container(
              margin: const EdgeInsets.only(
                top: 8,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.red.withValues(
                  alpha: 0.10,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                "Photo Required",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.red,
                ),
              ),
            ),
          const SizedBox(height: 14),
          Obx(() {
            final selectedOptionId = controller.selectedOptions[thread.id];

            if (!canEdit || isCompletedChecklist) {
              return SizedBox.shrink();
            }
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((option) {
                final isSelected = selectedOptionId == option.id;
                final optionName = (option.choice ?? "").trim().toUpperCase();

                final Color bgColor;
                final Color borderColor;
                final Color textColor;

                if (optionName == "P") {
                  bgColor = isSelected
                      ? Colors.green
                      : Colors.green.withValues(alpha: 0.10);
                  borderColor = Colors.green;
                  textColor = isSelected ? Colors.white : Colors.green.shade700;
                } else if (optionName == "N") {
                  bgColor = isSelected
                      ? Colors.red
                      : Colors.red.withValues(alpha: 0.10);
                  borderColor = Colors.red;
                  textColor = isSelected ? Colors.white : Colors.red.shade700;
                } else {
                  bgColor = isSelected
                      ? ColorConstant.primary
                      : ColorConstant.primary.withValues(alpha: 0.10);
                  borderColor = ColorConstant.primary;
                  textColor = isSelected ? Colors.white : ColorConstant.primary;
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: (!canEdit || isCompletedChecklist)
                      ? null
                      : () {
                          controller.onOptionSelected(
                            thread.id ?? 0,
                            option.id ?? 0,
                          );
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      option.name ?? "-",
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              if (!isCompletedChecklist && canEdit)
                _MiniIconButton(
                  icon: Icons.comment_outlined,
                  onTap: () {
                    controller.openCommentSheet(context, thread);
                  },
                ),
              const SizedBox(width: 8),

              if (!isCompletedChecklist && canEdit)
                _MiniIconButton(
                  icon: Icons.camera_alt_outlined,
                  onTap: () {
                    controller.pickImageForQuestion(thread.id ?? 0);
                  },
                ),
              const SizedBox(width: 8),
              // TextButton(onPressed: () {
              //   controller.openLogsSheet(context, thread);
              // }, child: Text("View logs")),

              _MiniIconButton(
                icon: Icons.history,
                onTap: () {
                  controller.openLogsSheet(context, thread);
                },
              ),
            ],
          ),
          const SizedBox(
            height: 10.0,
          ),
          Obx(() {
            final comment = controller.comments[thread.id] ?? "";
            final imageCount =
                controller.questionImages[thread.id]?.length ?? 0;
            return Row(
              children: [
                if (imageCount > 0)
                  Expanded(
                    child: SizedBox(
                      height: 70,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            controller.questionImages[thread.id]?.length ?? 0,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, index) {
                          final image =
                              controller.questionImages[thread.id]![index];

                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  image,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: InkWell(
                                  onTap: () {
                                    final images =
                                        controller.questionImages[thread.id] ??
                                            [];

                                    images.removeAt(index);

                                    controller.questionImages[thread.id!] =
                                        images;

                                    controller.questionImages.refresh();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                if (comment.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Comment",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                  ),
              ],
            );
          }),

          // ─── Last Responded ─────────────────────────────────────────────
          Builder(builder: (_) {
            final responses = thread.responses ?? [];
            if (responses.isEmpty) return const SizedBox.shrink();

            final lastResponse = responses.last;
            final lastRouting = (thread.routings ?? []).isNotEmpty
                ? thread.routings!.last
                : null;

            final responderName =
                lastRouting?.respondedByName ?? lastRouting?.fromUserName ?? '';
            final responderRole = lastRouting?.fromRole ?? '';
            final remark = (lastResponse.remarks ?? '').trim();
            final responseImages = lastResponse.images ?? [];

            // Find option name for selected option
            final options = question?.options ?? [];
            final selectedOpt = options.firstWhereOrNull(
              (o) => o.id == lastResponse.selectedOption,
            );
            final optionName = selectedOpt?.name ?? '';
            final optionChoice =
                (selectedOpt?.choice ?? '').trim().toUpperCase();

            final Color optionColor;
            if (optionChoice == 'P') {
              optionColor = Colors.green;
            } else if (optionChoice == 'N') {
              optionColor = Colors.red;
            } else {
              optionColor = ColorConstant.primary;
            }

            // Avatar initials
            final initials = responderName.trim().isNotEmpty
                ? responderName
                    .trim()
                    .split(' ')
                    .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
                    .take(2)
                    .join()
                : '?';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                const Divider(height: 1, thickness: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 14,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Last updated by",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Avatar circle with initials
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ColorConstant.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ColorConstant.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            responderName.isNotEmpty
                                ? responderName
                                : 'Unknown',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          if (responderRole.isNotEmpty)
                            Text(
                              responderRole,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Selected option badge
                    if (optionName.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: optionColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: optionColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          optionName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: optionColor,
                          ),
                        ),
                      ),
                  ],
                ),
                // Comment / remark
                if (remark.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.amber.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 13,
                          color: Colors.amber.shade700,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            remark,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Response images
                if (responseImages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: responseImages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final img = responseImages[i];
                        final fullUrl =
                            '${ApplicationUrl.baseUrlCheckList}${img.image ?? ''}';
                        return GestureDetector(
                          onTap: () {
                            _showImagePopup(context, fullUrl);
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CustomImageWidget(
                              url: fullUrl,
                              width: 72,
                              height: 72,
                              errorIconSize: 16,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Builder(builder: (_) {
                    final rawDate = (responseImages.first.createdAt != null &&
                            responseImages.first.createdAt!.isNotEmpty)
                        ? responseImages.first.createdAt
                        : (lastResponse.createdAt != null &&
                                lastResponse.createdAt!.isNotEmpty
                            ? lastResponse.createdAt
                            : (lastRouting?.actedAt ?? lastRouting?.createdAt));
                    final formattedTime =
                        FunctionConstant.formatDateTime(rawDate);
                    if (formattedTime.isEmpty || formattedTime == 'N/A') {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 12,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  void _showImagePopup(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xEB000000),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: CustomImageWidget(
                  url: imageUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                  errorIconSize: 24.0,
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(dialogContext).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.close, color: Colors.white, size: 22),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          color: const Color(0xffF8F9FC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Icon(
          icon,
          size: 18,
          color: ColorConstant.primary,
        ),
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xffF8F9FC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: ColorConstant.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
