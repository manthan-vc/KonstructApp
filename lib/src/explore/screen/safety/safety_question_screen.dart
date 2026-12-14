// Dart imports:
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/safety/safety_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../../constant/function_constant.dart';
import '../../../../widget/camera/custom_camera.dart';
import '../../../../widget/custom_image_widget.dart';
import '../../../../widget/custom_text_t.dart';
import '../../../../widget/photoView/photo_view.dart';
import '../../../../widget/photo_annotation_screen.dart';
import 'safety_question_model.dart';

class SafetyQuestionScreen extends StatefulWidget {
  const SafetyQuestionScreen({
    super.key,
    required this.checkListID,
  });

  final String checkListID;

  @override
  State<SafetyQuestionScreen> createState() => _SafetyQuestionScreenState();
}

class _EquipmentGroup {
  final int rowIndex;
  final List<_EquipmentQuestionItem> questions;

  _EquipmentGroup({required this.rowIndex, required this.questions});
}

class _EquipmentQuestionItem {
  final int questionIndex;
  final Items question;
  final Submissions submission;

  _EquipmentQuestionItem({
    required this.questionIndex,
    required this.question,
    required this.submission,
  });
}

class _SafetyQuestionScreenState extends State<SafetyQuestionScreen> {
  final controller = Get.find<SafetyController>();
  final _formKey = GlobalKey<FormState>();
  final RxSet<int> expandedEquipmentIndexes = <int>{}.obs;

  List<_EquipmentGroup> _groupQuestionsByEquipment(SafetyQuestionModel data) {
    final items = data.items ?? [];
    if (items.isEmpty) return [];

    final Map<int, List<_EquipmentQuestionItem>> groupMap = {};

    for (int qIdx = 0; qIdx < items.length; qIdx++) {
      final q = items[qIdx];
      final submissions = q.submissions ?? [];

      if (submissions.isEmpty) {
        final sub = Submissions(id: q.id, status: q.status);
        groupMap.putIfAbsent(1, () => []).add(_EquipmentQuestionItem(
              questionIndex: qIdx,
              question: q,
              submission: sub,
            ));
      } else {
        for (int sIdx = 0; sIdx < submissions.length; sIdx++) {
          final sub = submissions[sIdx];
          final rIndex = sub.rowIndex ?? (sIdx + 1);
          groupMap.putIfAbsent(rIndex, () => []).add(_EquipmentQuestionItem(
                questionIndex: qIdx,
                question: q,
                submission: sub,
              ));
        }
      }
    }

    final sortedKeys = groupMap.keys.toList()..sort();
    return sortedKeys
        .map((rIndex) => _EquipmentGroup(
              rowIndex: rIndex,
              questions: groupMap[rIndex]!,
            ))
        .toList();
  }

  // ─── Check if this user has already recorded their sign-off ───────────────
  // Uses the signoff data in the model as ground truth.
  //   checker3 / contractor_checker → contractorCheckerSignoff
  //   checker / internal_checker   → internalCheckerSignoff (fallback: checkerSignature)
  //   maker                        → makerSignature
  bool _hasAlreadySignedOff({
    required String role,
    required SafetyQuestionModel? data,
  }) {
    if (data == null) return false;

    final status = (data.status ?? "").toLowerCase();
    if (status == "completed" ||
        status == "approved" ||
        status == "closed_rejected" ||
        status == "rejected") {
      return true;
    }

    final normalizedRole = role.trim().toLowerCase();
    final assigneeRole = (data.currentAssigneeRole ?? "").trim().toLowerCase();

    // If checklist is in_progress / pending and assigned to this reviewer role,
    // let them sign & review (do not treat as already signed off)
    if (status == "in_progress" || status == "pending") {
      if (assigneeRole.isNotEmpty &&
          (assigneeRole == normalizedRole ||
              (assigneeRole.contains("checker") &&
                  normalizedRole.contains("checker")) ||
              (assigneeRole.contains("internal") &&
                  normalizedRole.contains("checker")) ||
              (assigneeRole.contains("contractor") &&
                  (normalizedRole.contains("checker") ||
                      normalizedRole.contains("checker3"))))) {
        return false;
      }
    }

    if (normalizedRole == 'maker') {
      return data.makerSignature != null &&
          data.makerSignature!.trim().isNotEmpty;
    }

    if (normalizedRole == 'checker3' || normalizedRole.contains('contractor')) {
      final signoff = data.contractorCheckerSignoff;
      return signoff != null &&
          ((signoff.signature?.trim().isNotEmpty ?? false) ||
              (signoff.actorName?.trim().isNotEmpty ?? false));
    }

    if (normalizedRole == 'checker' || normalizedRole.contains('internal')) {
      final internal = data.internalCheckerSignoff;
      if (internal != null &&
          ((internal.signature?.trim().isNotEmpty ?? false) ||
              (internal.actorName?.trim().isNotEmpty ?? false))) {
        return true;
      }
      return false;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    controller.fetchQuestionList(widget.checkListID);
  }

  @override
  void dispose() {
    super.dispose();
    controller.clearSignature();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const CustomAppBar(title: "Inspection Checklist"),
      body: Obx(() {
        if (controller.isQuestionLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.questionList.value;
        if (data == null) {
          return const Center(child: TText("No Question Available"));
        }

        final equipmentGroups = _groupQuestionsByEquipment(data);

        // Auto-expand all equipment groups on load
        if (expandedEquipmentIndexes.isEmpty && equipmentGroups.isNotEmpty) {
          expandedEquipmentIndexes
              .addAll(equipmentGroups.map((e) => e.rowIndex));
        }

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ChecklistHeaderCard(data: data),
              _DynamicReportHeaderCard(
                fields: data.reportHeaderFields ?? [],
              ),
              const SizedBox(height: 16),
              TText(
                "Questions",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (equipmentGroups.length > 1) ...[
                ...equipmentGroups.map((group) {
                  final rowIndex = group.rowIndex;
                  return Obx(() {
                    final isExpanded =
                        expandedEquipmentIndexes.contains(rowIndex);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isExpanded
                              ? const Color(0xFFFF7A22)
                              : const Color(0xFFE5E7EB),
                          width: isExpanded ? 1.5 : 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Accordion Header
                          InkWell(
                            onTap: () {
                              if (expandedEquipmentIndexes.contains(rowIndex)) {
                                expandedEquipmentIndexes.remove(rowIndex);
                              } else {
                                expandedEquipmentIndexes.add(rowIndex);
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFFF1F5F9),
                                    child: TText(
                                      "$rowIndex",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TText(
                                          "Equipment $rowIndex",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: isExpanded
                                                ? const Color(0xFFFF7A22)
                                                : const Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        TText(
                                          "${group.questions.length} question(s)",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: isExpanded
                                        ? const Color(0xFFFF7A22)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Expanded Question Cards
                          if (isExpanded) ...[
                            const Divider(height: 1, color: Color(0xFFF3F4F6)),
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: group.questions.map((qItem) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _QuestionCard(
                                      index: qItem.questionIndex,
                                      question: qItem.question,
                                      submission: qItem.submission,
                                      controller: controller,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  });
                }),
              ] else if (equipmentGroups.isNotEmpty) ...[
                ...equipmentGroups.first.questions.map(
                  (qItem) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _QuestionCard(
                      index: qItem.questionIndex,
                      question: qItem.question,
                      submission: qItem.submission,
                      controller: controller,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 15),
              Obx(() {
                final role = controller.role.value.trim().toLowerCase();

                final data = controller.questionList.value;

                // Hide if no items
                if (data?.items == null || data!.items!.isEmpty) {
                  return const SizedBox();
                }

                // ── Has this user already signed off? ──
                final alreadySignedOff = _hasAlreadySignedOff(
                  role: role,
                  data: data,
                );

                // If already signed off, hide signature pad entirely
                if (alreadySignedOff) return const SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const TText(
                      "Signature",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 180,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Signature(
                        controller: controller.signatureController,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: controller.clearSignature,
                          child: const TText("Clear"),
                        ),
                      ],
                    ),
                  ],
                );
              }),
              Obx(() {
                final currentRole = controller.role.value.trim().toLowerCase();
                final isMaker = currentRole == "maker";
                final isReviewer = !isMaker;

                final data = controller.questionList.value;
                final checklistId = data?.id.toString();

                // ── PRIMARY check: has this user already signed off? ──
                final alreadySignedOff = _hasAlreadySignedOff(
                  role: currentRole,
                  data: data,
                );

                // ── SECONDARY check: is it actually this user's turn? ──
                final assigneeRole =
                    (data?.currentAssigneeRole ?? "").trim().toLowerCase();
                final isMyTurn = assigneeRole.isEmpty ||
                    assigneeRole == currentRole ||
                    (assigneeRole.contains("checker") &&
                        currentRole.contains("checker")) ||
                    (assigneeRole.contains("internal") &&
                        currentRole.contains("checker")) ||
                    (assigneeRole.contains("contractor") &&
                        (currentRole.contains("checker") ||
                            currentRole.contains("checker3"))) ||
                    (data?.currentAssigneeName != null &&
                        data!.currentAssigneeName!.isNotEmpty);

                Future<void> handleCheckerSubmit({
                  required bool isRejected,
                }) async {
                  if (checklistId == null || checklistId.isEmpty) {
                    showToastDialog(
                      msg: "Invalid Checklist",
                    );

                    return;
                  }

                  /// SIGNATURE REQUIRED
                  await controller.saveCheckerSignature();

                  if (controller.checkerSignatureFile == null) {
                    showToastDialog(
                      msg: "Please add checker signature",
                    );

                    return;
                  }

                  await controller.submitCheckerSelections(
                    checklistId,
                    isRejected: isRejected,
                  );
                }

                /// ================= CHECKER / REVIEWER UI =================
                if (isReviewer) {
                  // Hide if already signed off OR not their turn yet
                  if (alreadySignedOff || !isMyTurn) {
                    return const SizedBox.shrink();
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: CustomMaterialButton(
                          title: "Approve",
                          buttonColor: Colors.green,
                          onPressed: () async {
                            await handleCheckerSubmit(isRejected: false);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomMaterialButton(
                          title: "Reject",
                          buttonColor: Colors.red,
                          onPressed: () async {
                            await handleCheckerSubmit(isRejected: true);
                          },
                        ),
                      ),
                    ],
                  );
                }

                /// ================= MAKER / OTHER ROLES =================
                // Hide if already submitted OR not their turn
                if (isMaker && (alreadySignedOff || !isMyTurn)) {
                  return const SizedBox.shrink();
                }

                return CustomMaterialButton(
                  onPressed: () async {
                    if (checklistId == null || checklistId.isEmpty) {
                      showToastDialog(msg: "Invalid Checklist");
                      return;
                    }

                    if (isMaker) {
                      await controller.saveSignature();

                      if (controller.makerSignatureFile == null) {
                        showToastDialog(msg: "Please add signature");
                        return;
                      }
                      controller.submitAllMakerQuestions(checklistId);
                    } else {
                      controller.submitInitializerChecklist(checklistId);
                    }
                  },
                  title: isMaker ? "Submit Checklist" : "Initialize Checklist",
                );
              }),
              const SizedBox(height: 60),
              _SignOffSection(data: data),
            ],
          ),
        );
      }),
    );
  }
}

class _SignOffSection extends StatelessWidget {
  final SafetyQuestionModel data;

  const _SignOffSection({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final hasMaker = (data.makerName?.isNotEmpty ?? false) ||
        (data.makerSignature?.isNotEmpty ?? false);

    final hasContractorChecker = data.contractorCheckerSignoff != null &&
        ((data.contractorCheckerSignoff?.actorName?.isNotEmpty ?? false) ||
            (data.contractorCheckerSignoff?.signature?.isNotEmpty ?? false));

    final hasInternalChecker = data.internalCheckerSignoff != null &&
        ((data.internalCheckerSignoff?.actorName?.isNotEmpty ?? false) ||
            (data.internalCheckerSignoff?.signature?.isNotEmpty ?? false));

    final hasStandardChecker = !hasContractorChecker &&
        !hasInternalChecker &&
        ((data.effectiveCheckerName?.isNotEmpty ?? false) ||
            (data.effectiveCheckerSignature?.isNotEmpty ?? false));

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Sign Off",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 16),

          /// MAKER
          if (hasMaker) ...[
            _signatureTile(
              title: "CHECKED BY",
              name: data.makerName ?? "-",
              color: const Color(0xffea580c),
              icon: Icons.perm_identity,
              signatureUrl: data.makerSignature,
            ),
            if (hasContractorChecker ||
                hasInternalChecker ||
                hasStandardChecker)
              const SizedBox(height: 12),
          ],

          /// CONTRACTOR CHECKER
          if (hasContractorChecker) ...[
            _signatureTile(
              title:
                  hasInternalChecker ? "CONTRACTOR VERIFIED BY" : "VERIFIED BY",
              name: data.contractorCheckerSignoff?.actorName ??
                  data.checkerName ??
                  "-",
              color: const Color(0xff2563eb),
              icon: Icons.verified_user_outlined,
              signatureUrl: data.contractorCheckerSignoff?.signature ??
                  data.checkerSignature,
            ),
            if (hasInternalChecker) const SizedBox(height: 12),
          ],

          /// INTERNAL CHECKER
          if (hasInternalChecker) ...[
            _signatureTile(
              title:
                  hasContractorChecker ? "INTERNAL VERIFIED BY" : "VERIFIED BY",
              name: data.internalCheckerSignoff?.actorName ?? "-",
              color: const Color(0xff0284c7),
              icon: Icons.verified_user_outlined,
              signatureUrl: data.internalCheckerSignoff?.signature,
            ),
          ],

          /// STANDARD / FALLBACK CHECKER
          if (hasStandardChecker) ...[
            _signatureTile(
              title: "VERIFIED BY",
              name: data.effectiveCheckerName ?? data.checkerName ?? "-",
              color: const Color(0xff2563eb),
              icon: Icons.verified_user_outlined,
              signatureUrl:
                  data.effectiveCheckerSignature ?? data.checkerSignature,
            ),
          ],
        ],
      ),
    );
  }

  Widget _signatureTile({
    required String title,
    required String name,
    required Color color,
    required IconData icon,
    String? signatureUrl,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                TText(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (signatureUrl != null && signatureUrl.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                // Get.to(() => PhotoViewScreen(
                //     imageUrl: "${ApplicationUrl.baseUrlCheckList}$signatureUrl",
                //   ),
                // );
                FunctionConstant.showSignaturePopup(
                  title,
                  name,
                  "${ApplicationUrl.baseUrlCheckList}$signatureUrl",
                );
              },
              icon: const Icon(Icons.visibility_outlined),
              label: const TText("View"),
            ),
        ],
      ),
    );
  }
}

class _DynamicReportHeaderCard extends StatelessWidget {
  const _DynamicReportHeaderCard({
    required this.fields,
  });

  final List<ReportHeaderFields> fields;

  @override
  Widget build(BuildContext context) {
    final visibleFields =
        fields.where((e) => e.visibleInPreview == true).toList()
          ..sort(
            (a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0),
          );

    if (visibleFields.isEmpty) {
      return const SizedBox();
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Report Details",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...visibleFields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 130,
                    child: TText(
                      field.label ?? "-",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const TText(": "),
                  Expanded(
                    child: TText(
                      (field.value ?? "").trim().isEmpty ? "-" : field.value!,
                      style: const TextStyle(
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistHeaderCard extends StatelessWidget {
  const _ChecklistHeaderCard({required this.data});

  final SafetyQuestionModel data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            data.name ?? "Checklist",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          // const SizedBox(height: 8),
          // TText(
          //   data.templateTitle ?? "-",
          //   style: theme.textTheme.bodyMedium,
          // ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // _InfoChip(label: "Status: ${data.status ?? '-'}"),
              _InfoChip(label: "Questions: ${data.items?.length ?? 0}"),
              // _InfoChip(label: "Assignee: ${data.currentAssigneeName ?? '-'}"),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _buildQuantityValue(String quantityValue) {
  final trimmed = quantityValue.trim();
  if (trimmed.isEmpty) return const SizedBox.shrink();

  final hasQuantityPrefix = trimmed.toLowerCase().startsWith("quantity:");

  String labelText = "Quantity:";
  String valueText = trimmed;

  if (hasQuantityPrefix) {
    final colonIndex = trimmed.indexOf(':');
    if (colonIndex != -1) {
      labelText = trimmed.substring(0, colonIndex + 1).trim();
      valueText = trimmed.substring(colonIndex + 1).trim();
    }
  }

  return Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(
          "$labelText  ",
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Color(0xFF2563EB),
          ),
        ),
        Expanded(
          child: TText(
            valueText,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Color(0xFF2563EB),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildQuestionDescription(String description) {
  final trimmed = description.trim();
  if (trimmed.isEmpty) return const SizedBox.shrink();

  final hasQuantityPrefix = trimmed.toLowerCase().startsWith("quantity:");

  String labelText = "Quantity:";
  String valueText = trimmed;

  if (hasQuantityPrefix) {
    final colonIndex = trimmed.indexOf(':');
    if (colonIndex != -1) {
      labelText = trimmed.substring(0, colonIndex + 1).trim();
      valueText = trimmed.substring(colonIndex + 1).trim();
    }
  }

  return Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(
          "$labelText  ",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: Color(0xFF2563EB),
          ),
        ),
        Expanded(
          child: TText(
            valueText,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(0xFF2563EB),
            ),
          ),
        ),
      ],
    ),
  );
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TText(label),
    );
  }
}

class _QuestionCard extends StatefulWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.submission,
    required this.controller,
  });

  final int index;
  final Items question;
  final Submissions submission;
  final SafetyController controller;

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool showCommentField = false;
  bool showImages = false;

  @override
  Widget build(BuildContext context) {
    final currentRole = widget.controller.role.value.trim().toLowerCase();
    final isMaker = currentRole == "maker";
    final submission = widget.submission;
    final submissionId = submission.id?.toString() ??
        widget.controller.extractSubmissionId(widget.question) ??
        "";
    final isCompleted =
        (submission.status ?? widget.question.status ?? "").toLowerCase() ==
            "completed";
    final isRework = submission.isRejectedForMaker ?? false;
    final isChecker = currentRole == "checker";
    final isOptionEditable = isMaker && !isCompleted;
    final latestSubmission = submission;
    final isResubmitted = latestSubmission.isResubmittedAfterRejection ?? false;
    final makerAnswer = latestSubmission.latestMakerAnswer ?? "";
    final makerComment = (latestSubmission.latestMakerRemarks ??
            latestSubmission.makerRemarks ??
            "")
        .trim();
    final makerImage = (latestSubmission.latestMakerPhotoUrl ??
            latestSubmission.photoUrl ??
            "")
        .trim();
    final checkerComment = (latestSubmission.latestCheckerRemarks ??
            latestSubmission.latestCheckerRejectRemarks ??
            latestSubmission.checkerRemarks ??
            latestSubmission.supervisorRemarks ??
            "")
        .trim();
    final checkerImage = (latestSubmission.latestCheckerPhotoUrl ??
            latestSubmission.latestCheckerRejectPhotoUrl ??
            "")
        .trim();
    final hasMakerData = makerComment.isNotEmpty || makerImage.isNotEmpty;
    final hasCheckerData = checkerComment.isNotEmpty || checkerImage.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isResubmitted
            ? const Color(0xFFFFF8DB)
            : isRework
                ? ColorConstant.makerReworkLight
                : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isResubmitted
              ? const Color(0xFFF4C842)
              : isRework
                  ? ColorConstant.makerReworkDark
                  : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// QUESTION HEADER
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TText(
                  "Q${widget.index + 1}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
              const Spacer(),
              _statusChip(widget.question.status),
            ],
          ),

          const SizedBox(height: 14),

          /// QUESTION
          TText(
            widget.question.title ?? "",
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: Color(0xFF111827),
              height: 1.4,
            ),
          ),

          if (widget.question.quantityValue != null &&
              widget.question.quantityValue!.trim().isNotEmpty) ...[
            _buildQuantityValue(
              widget.question.quantityValue!,
            ),
          ],

          if (widget.question.description != null &&
              widget.question.description!.trim().isNotEmpty) ...[
            _buildQuestionDescription(
              widget.question.description!,
            ),
          ],

          const SizedBox(height: 18),

          /// OPTIONS OR ANSWER DISPLAY
          if (widget.question.options != null &&
              widget.question.options!.isNotEmpty) ...[
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.question.options!.map((option) {
                final localSelection =
                    widget.controller.makerSelections[submissionId];

                final selected = isChecker
                    ? (makerAnswer).toLowerCase()
                    : (localSelection != null && localSelection.isNotEmpty)
                        ? localSelection.toLowerCase()
                        : (makerAnswer).toLowerCase();

                final isSelected =
                    selected.trim() == option.toLowerCase().trim();

                final normalized = option.toLowerCase();

                Color selectedBg;
                Color unselectedBg;
                Color borderColor;
                Color textColor;

                switch (normalized.trim()) {
                  case "ok":
                  case "yes":
                  case "pass":
                  case "safe":
                  case "satisfactory":
                  case "good":
                  case "true":
                    selectedBg = const Color(0xFFDCFCE7);
                    unselectedBg = const Color(0xFFF0FDF4);
                    borderColor = const Color(0xFF16A34A);
                    textColor = const Color(0xFF15803D);
                    break;

                  case "not ok":
                  case "not_ok":
                  case "not-ok":
                  case "notok":
                  case "no":
                  case "fail":
                  case "unsafe":
                  case "unsatisfactory":
                  case "bad":
                  case "false":
                    selectedBg = const Color(0xFFFEE2E2);
                    unselectedBg = const Color(0xFFFEF2F2);
                    borderColor = const Color(0xFFDC2626);
                    textColor = const Color(0xFFB91C1C);
                    break;

                  case "n/a":
                  case "na":
                  case "not applicable":
                    selectedBg = const Color(0xFFFEF3C7);
                    unselectedBg = const Color(0xFFFFFBEB);
                    borderColor = const Color(0xFFD97706);
                    textColor = const Color(0xFFB45309);
                    break;

                  default:
                    selectedBg = const Color(0xFFFEF3C7);
                    unselectedBg = const Color(0xFFFFFBEB);
                    borderColor = const Color(0xFFD97706);
                    textColor = const Color(0xFFB45309);
                }

                return ChoiceChip(
                  label: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: TText(option),
                  ),
                  selected: isSelected,
                  selectedColor: selectedBg,
                  backgroundColor: unselectedBg,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  side: BorderSide(
                    color: isSelected
                        ? borderColor
                        : borderColor.withValues(alpha: 0.45),
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  onSelected: (_) {
                    if (isChecker) return;
                    if (!isOptionEditable) {
                      return;
                    }
                    widget.controller.updateMakerSelection(
                      submissionId,
                      option.toLowerCase(),
                    );
                    setState(() {});
                  },
                );
              }).toList(),
            ),
            if (makerAnswer.isNotEmpty &&
                !widget.question.options!.any((opt) =>
                    opt.trim().toLowerCase() ==
                    makerAnswer.trim().toLowerCase())) ...[
              const SizedBox(height: 10),
              _buildAnswerBadge(makerAnswer),
            ],
          ] else ...[
            if (makerAnswer.isNotEmpty) ...[
              _buildAnswerBadge(makerAnswer),
            ] else if (isOptionEditable) ...[
              TextFormField(
                initialValue: widget.controller.getMakerSelection(submissionId),
                decoration: InputDecoration(
                  labelText: "Enter Answer",
                  hintText: "Type answer here",
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
                onChanged: (value) {
                  widget.controller.updateMakerSelection(submissionId, value);
                },
              ),
            ],
          ],

          const SizedBox(height: 16),

          /// =============================
          /// MAKER RESPONSE (COMMENT & PHOTO)
          /// =============================
          if (hasMakerData) ...[
            _latestActorView(
              title: "Maker",
              comment: makerComment,
              image: makerImage,
              bgColor: const Color(0xFFFFFBEB),
              headerColor: const Color(0xFFD97706),
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
          ],

          /// =============================
          /// CHECKER RESPONSE (COMMENT & PHOTO)
          /// =============================
          if (hasCheckerData) ...[
            _latestActorView(
              title: "Checker",
              comment: checkerComment,
              image: checkerImage,
              bgColor: const Color(0xFFEFF6FF),
              headerColor: const Color(0xFF2563EB),
              icon: Icons.verified_user_outlined,
            ),
            const SizedBox(height: 12),
          ],

          /// ACTION BUTTONS
          if (!isCompleted)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ActionChipButton(
                  icon: Icons.comment_outlined,
                  label: "Add Comment",
                  isActive: showCommentField,
                  activeColor: const Color(0xFF2563EB),
                  onTap: () {
                    setState(() {
                      showCommentField = !showCommentField;
                    });
                  },
                ),
                _ActionChipButton(
                  icon: Icons.camera_alt_outlined,
                  label: "Add Photo",
                  isActive:
                      widget.controller.getCheckerImage(submissionId) != null,
                  activeColor: const Color(0xFF16A34A),
                  onTap: () async {
                    try {
                      final source = await showModalBottomSheet<ImageSource>(
                        context: context,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                        ),
                        builder: (_) {
                          return SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _imageSourceTile(
                                          icon: Icons.camera_alt_rounded,
                                          title: "Camera",
                                          onTap: () {
                                            Get.back(
                                              result: ImageSource.camera,
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: _imageSourceTile(
                                          icon: Icons.photo_library_rounded,
                                          title: "Gallery",
                                          onTap: () {
                                            Get.back(
                                              result: ImageSource.gallery,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      );

                      if (source == null) return;

                      File? imageFile;

                      /// =========================
                      /// CAMERA FLOW
                      /// =========================
                      if (source == ImageSource.camera) {
                        final capturedImage = await Get.to(
                          () => const CameraScreen(
                            isFrontCamera: false,
                          ),
                        );

                        if (capturedImage == null) return;

                        imageFile = File(capturedImage.path);
                      }

                      /// =========================
                      /// GALLERY FLOW
                      /// =========================
                      else {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );

                        if (picked == null) return;

                        imageFile = File(picked.path);
                      }

                      /// =========================
                      /// OPEN ANNOTATION SCREEN
                      /// =========================
                      final annotatedBytes = await Get.to<Uint8List>(
                        () => PhotoAnnotationScreen(
                          imagePath: imageFile!.path,
                        ),
                      );

                      if (annotatedBytes == null) return;

                      final tempDir = await getTemporaryDirectory();

                      final ts = DateTime.now().microsecondsSinceEpoch;

                      final filePath =
                          '${tempDir.path}/checker_${submissionId}_$ts.png';

                      final editedFile = File(filePath)
                        ..writeAsBytesSync(annotatedBytes);

                      if (submissionId.isNotEmpty) {
                        widget.controller.setCheckerImage(
                          submissionId,
                          editedFile,
                        );
                      }

                      setState(() {});
                    } catch (e) {
                      debugPrint(
                        "IMAGE PICK ERROR => $e",
                      );
                    }
                  },
                ),
              ],
            ),

          /// COMMENT FIELD
          if (!isCompleted && showCommentField) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: ValueKey("remark_$submissionId"),
              initialValue: submissionId.isNotEmpty
                  ? isChecker
                      ? widget.controller.getCheckerRemark(
                          submissionId,
                        )
                      : widget.controller.getMakerRemark(
                          submissionId,
                        )
                  : "",
              onChanged: (value) {
                if (submissionId.isNotEmpty) {
                  if (isChecker) {
                    widget.controller.updateCheckerRemark(
                      submissionId,
                      value,
                    );
                  } else {
                    widget.controller.updateMakerRemark(
                      submissionId,
                      value,
                    );
                  }
                }
              },
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Comment",
                hintText: "Write your remarks here",
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5E7EB),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF2563EB),
                    width: 1.3,
                  ),
                ),
              ),
            ),
          ],

          /// IMAGE PREVIEW
          Obx(() {
            final file = widget.controller.getCheckerImage(
              submissionId,
            );

            if (file == null) {
              return const SizedBox();
            }

            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      file,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () {
                        widget.controller.removeCheckerImage(
                          submissionId,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          /// VIEW LOGS
          // if (widget.question.submissions != null &&
          //     widget.question.submissions!.any(
          //           (submission) =>
          //       (submission.latestMakerPhotoUrl ?? "")
          //           .isNotEmpty,
          //     )) ...[
          //
          //   const SizedBox(height: 14),
          //
          //   InkWell(
          //     onTap: () {
          //       setState(() {
          //         showImages = !showImages;
          //       });
          //     },
          //
          //     child: Row(
          //       children: [
          //
          //         Icon(
          //           showImages
          //               ? Icons.keyboard_arrow_up
          //               : Icons.history,
          //           size: 18,
          //           color: Colors.grey.shade700,
          //         ),
          //
          //         const SizedBox(width: 8),
          //
          //         Text(
          //           showImages
          //               ? "Hide Logs"
          //               : "View Logs",
          //
          //           style: TextStyle(
          //             fontWeight: FontWeight.w600,
          //             color: Colors.grey.shade800,
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ],
        ],
      ),
    );
  }

  Widget _buildAnswerBadge(String answer) {
    Color bg = const Color(0xFFEFF6FF);
    Color border = const Color(0xFFBFDBFE);
    Color text = const Color(0xFF1E40AF);
    IconData icon = Icons.check_circle_outline;

    final lower = answer.toLowerCase().trim();
    if (lower == "yes" ||
        lower == "pass" ||
        lower == "ok" ||
        lower == "safe" ||
        lower == "good" ||
        lower == "satisfactory" ||
        lower == "true") {
      bg = const Color(0xFFDCFCE7);
      border = const Color(0xFF16A34A);
      text = const Color(0xFF15803D);
    } else if (lower == "no" ||
        lower == "fail" ||
        lower == "not ok" ||
        lower == "not_ok" ||
        lower == "not-ok" ||
        lower == "notok" ||
        lower == "unsafe" ||
        lower == "unsatisfactory" ||
        lower == "bad" ||
        lower == "false") {
      bg = const Color(0xFFFEE2E2);
      border = const Color(0xFFDC2626);
      text = const Color(0xFFB91C1C);
      icon = Icons.cancel_outlined;
    } else if (lower == "n/a" || lower == "na" || lower == "not applicable") {
      bg = const Color(0xFFFEF3C7);
      border = const Color(0xFFD97706);
      text = const Color(0xFFB45309);
      icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: text),
          const SizedBox(width: 8),
          TText(
            "Answer: $answer",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageSourceTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(
          vertical: 20,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: const Color(0xFF2563EB),
            ),
            const SizedBox(height: 10),
            TText(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMediaUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return '${ApplicationUrl.baseUrlCheckList}$clean';
  }

  Widget _latestActorView({
    required String title,
    required String comment,
    required String image,
    required Color bgColor,
    required Color headerColor,
    required IconData icon,
  }) {
    final fullImageUrl = _formatMediaUrl(image);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: headerColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: headerColor),
              const SizedBox(width: 6),
              TText(
                "$title Response",
                style: TextStyle(
                  fontSize: 12,
                  color: headerColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            TText(
              comment,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Color(0xFF1F2937),
              ),
            ),
          ],
          if (fullImageUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {
                Get.to(
                  () => PhotoViewScreen(
                    imageUrl: fullImageUrl,
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomImageWidget(
                  url: fullImageUrl,
                  width: double.infinity,
                  height: 180,
                  errorIconSize: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(String? status) {
    String value = (status ?? "").toLowerCase();

    String label;

    if (value.contains("pending")) {
      label = "Pending";
    } else if (value.contains("approved")) {
      label = "Approved";
    } else if (value.contains("completed")) {
      label = "Completed";
    } else if (value.contains("rejected")) {
      label = "Rejected";
    } else {
      label = "Unknown";
    }

    Color bg;
    Color text;

    switch (label.toLowerCase()) {
      case 'approved':
      case 'completed':
        bg = Colors.green.shade50;
        text = Colors.green.shade700;
        break;

      case 'rejected':
        bg = Colors.red.shade50;
        text = Colors.red.shade700;
        break;

      case 'pending':
        bg = Colors.orange.shade50;
        text = Colors.orange.shade700;
        break;

      default:
        bg = Colors.grey.shade100;
        text = Colors.grey.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TText(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: text,
        ),
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.10)
              : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive
                ? activeColor.withValues(alpha: 0.35)
                : const Color(0xFFE5E7EB),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? activeColor : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            TText(
              label,
              style: TextStyle(
                color: isActive ? activeColor : const Color(0xFF374151),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
