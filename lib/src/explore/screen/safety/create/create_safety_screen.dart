import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:konstruct/widget/custom_image_widget.dart';
import 'package:signature/signature.dart';
import '../../../../../widget/custom_text_t.dart';
import 'create_safety_controller.dart';
import 'safety_answer_model.dart';
import 'safety_question_model.dart';

class CreateSafetyScreen extends StatelessWidget {
  CreateSafetyScreen({super.key});

  final controller = Get.put(CreateSafetyController());

  final TextEditingController templateSearchController =
      TextEditingController();

  // Key: "${questionId}_${rowIndex}"
  final Map<String, TextEditingController> _questionControllers = {};

  TextEditingController _getQuestionController(
      String key, String initialValue) {
    return _questionControllers.putIfAbsent(
      key,
      () => TextEditingController(text: initialValue),
    );
  }

  String _formatQuestionText(String? text) {
    if (text == null || text.trim().isEmpty) return "";
    var trimmed = text.trim();
    if (trimmed.endsWith('.')) {
      trimmed = trimmed.substring(0, trimmed.length - 1).trim();
    }
    final capitalized = "${trimmed[0].toUpperCase()}${trimmed.substring(1)}";
    return capitalized.endsWith('?') ? capitalized : "$capitalized?";
  }

  String formatImageUrl(String? path) {
    if (path == null) return '';
    final trimmed = path.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;

    return 'https://konstruct.world/checklists/$cleanPath';
  }

  void _viewImage(BuildContext context, String imageUrl) {
    final formattedUrl = formatImageUrl(imageUrl);
    if (formattedUrl.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: CustomImageWidget(
                  url: formattedUrl,
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.7,
                  errorIconSize: 40,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fieldWidth = MediaQuery.of(context).size.width - 32 - 32;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const TText(
          "Safety Checklist",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final fields = List<HeaderFields>.from(
          controller.safetyQuestion.value?.headerFields ?? [],
        )..sort(
            (a, b) => (a.orderIndex ?? 0).compareTo(b.orderIndex ?? 0),
          );

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),

              /// TEMPLATE SECTION
              if (controller.safetyTemplateCategory.isNotEmpty)
                _SectionCard(
                  title: "Template",
                  subtitle: "Choose the checklist to start inspection.",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownMenu<String>(
                        controller: templateSearchController,
                        width: fieldWidth,
                        requestFocusOnTap: true,
                        enableSearch: true,
                        enableFilter: true,
                        menuHeight: 300,
                        leadingIcon: const Icon(
                          Icons.assignment_outlined,
                          color: Color(0xFF6B7280),
                        ),
                        hintText: "Search And Select Checklist",
                        initialSelection:
                            controller.selectedTemplateId.value.isEmpty
                                ? null
                                : controller.selectedTemplateId.value,
                        inputDecorationTheme: _dropdownDecorationTheme(),
                        onSelected: (value) async {
                          if (value == null) return;
                          controller.selectedTemplateId.value = value;
                          await controller.fetchSafetyQuestion(value);
                        },
                        dropdownMenuEntries: controller.safetyTemplateCategory
                            .map((template) => DropdownMenuEntry<String>(
                                  value: template.id.toString(),
                                  label: template.title ?? "",
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              if (controller.isQuestionLoading.value) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ] else if (controller.safetyQuestion.value != null) ...[
                _SectionCard(
                  title: "Inspection Details",
                  subtitle: (controller.role.value.trim().toLowerCase() ==
                              "maker" &&
                          controller.isMakerInternal.value
                                  .trim()
                                  .toLowerCase() ==
                              "internal")
                      ? ""
                      // ? "If no contractor is selected, organization name will be used in the report."
                      : "",
                  child: Column(
                    children: fields.map<Widget>((field) {
                      final key = field.key ?? "";
                      final editable = field.editableByMaker != false;
                      final isContractor = key == "name_of_contractor";
                      final rawLabel = (field.label ?? "").trim();
                      final fieldLabel = rawLabel.isNotEmpty
                          ? (rawLabel.endsWith('*') ? rawLabel : "$rawLabel *")
                          : "*";

                      if (isContractor &&
                          controller.role.value.trim().toLowerCase() ==
                              "maker" &&
                          controller.isMakerInternal.value
                                  .trim()
                                  .toLowerCase() ==
                              "internal") {
                        return Column(
                          children: [
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              value:
                                  controller.selectedContractorID.value.isEmpty
                                      ? null
                                      : controller.selectedContractorID.value,
                              decoration:
                                  _inputDecoration(label: fieldLabel),
                              items: controller.contractorList.map((c) {
                                return DropdownMenuItem<String>(
                                  value: c.name,
                                  child: TText(c.name ?? ""),
                                );
                              }).toList(),
                              onChanged: (value) {
                                controller.selectedContractorID.value =
                                    value ?? "";
                                controller.getHeaderController(key).text =
                                    value ?? "";
                              },
                            ),
                            const SizedBox(height: 14),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          TextField(
                            controller: controller.getHeaderController(key),
                            readOnly: !editable,
                            decoration:
                                _inputDecoration(label: fieldLabel),
                          ),
                          const SizedBox(height: 14),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              /// SAFETY INSTRUCTIONS CARD
              if (controller.safetyInstructionImage.value.isNotEmpty ||
                  controller.safetyInstructionText.value.isNotEmpty) ...[
                _SectionCard(
                  title: "Safety Instruction",
                  subtitle:
                      "Please review the safety instructions before proceeding.",
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (controller
                          .safetyInstructionImage.value.isNotEmpty) ...[
                        Builder(builder: (context) {
                          final imgUrl = formatImageUrl(
                              controller.safetyInstructionImage.value);
                          if (imgUrl.isEmpty) return const SizedBox.shrink();

                          return GestureDetector(
                            onTap: () => _viewImage(context, imgUrl),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CustomImageWidget(
                                url: imgUrl,
                                width: double.infinity,
                                height: 180,
                                errorIconSize: 30,
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        }),
                      ],
                      if (controller.safetyInstructionImage.value.isNotEmpty &&
                          controller.safetyInstructionText.value.isNotEmpty)
                        const SizedBox(height: 16),
                      if (controller
                          .safetyInstructionText.value.isNotEmpty) ...[
                        _buildBulletedText(
                          controller.safetyInstructionText.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4B5563),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              /// CHECKLIST ITEMS (multi-row accordion)
              if (controller.safetyQuestion.value != null) ...[
                _buildSectionHeader(
                  title: "Checklist Items",
                  subtitle: controller.isHorizontalTypeB
                      ? "Each item represents one inspection. Add multiple items as needed."
                      : "Each item represents one inspection.",
                ),
                const SizedBox(height: 12),

                // Accordion rows
                Obx(() {
                  final rows = controller.rowCount.value;
                  final showAddButton = controller.isHorizontalTypeB;

                  return Column(
                    children: [
                      for (int rowIndex = 1; rowIndex <= rows; rowIndex++)
                        _buildItemAccordion(context, rowIndex),
                      if (showAddButton) ...[
                        const SizedBox(height: 14),

                        // ── Add Item button ──
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: controller.addRow,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF7A22),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.add, size: 20),
                            label: const TText(
                              "Add Equipment",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ],

              const SizedBox(height: 18),

              /// SIGNATURE
              if (controller.safetyQuestion.value != null) ...[
                _SectionCard(
                  title: "Signature",
                  subtitle:
                      "Please sign inside the box below before submission.",
                  trailing: TextButton.icon(
                    onPressed: () {
                      controller.signatureController.clear();
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const TText("Clear"),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: 14,
                              top: 12,
                              child: TText(
                                "Sign here",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Signature(
                              controller: controller.signatureController,
                              backgroundColor: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              /// SUBMIT
              if (controller.safetyQuestion.value != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => ElevatedButton.icon(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () {
                              if (!controller.validateChecklist()) return;
                              controller.submitChecklist();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A22),
                        disabledBackgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      icon: controller.isSubmitting.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 20),
                      label: TText(
                        controller.isSubmitting.value
                            ? "Submitting..."
                            : "Submit Checklist",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  /// ── Accordion card for one row (item) ─────────────────────────────────
  Widget _buildItemAccordion(BuildContext context, int rowIndex) {
    return Obx(() {
      final isExpanded = controller.expandedRowIndex.value == rowIndex - 1;
      final totalRows = controller.rowCount.value;

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isExpanded ? const Color(0xFFFF7A22) : const Color(0xFFE5E7EB),
            width: isExpanded ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Header row ──
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                controller.expandedRowIndex.value =
                    isExpanded ? -1 : rowIndex - 1;
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    // Numbered badge
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? const Color(0xFFFF7A22)
                            : const Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: TText(
                        "$rowIndex",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: isExpanded
                              ? Colors.white
                              : const Color(0xFF374151),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TText(
                        "Equipment $rowIndex",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: isExpanded
                              ? const Color(0xFFFF7A22)
                              : const Color(0xFF111827),
                        ),
                      ),
                    ),
                    // Delete button (only if multi-row enabled and more than 1 row)
                    if (totalRows > 1 && controller.isHorizontalTypeB)
                      GestureDetector(
                        onTap: () => controller.removeRow(rowIndex),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                            size: 18,
                          ),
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

            // ── Expanded content ──
            if (isExpanded) ...[
              const Divider(height: 1, color: Color(0xFFF3F4F6)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount:
                      controller.safetyQuestion.value?.questions?.length ?? 0,
                  itemBuilder: (context, qIndex) {
                    final question =
                        controller.safetyQuestion.value?.questions![qIndex];
                    if (question == null) return const SizedBox.shrink();

                    return Obx(() {
                      final answer =
                          controller.getAnswer(question.id!, rowIndex);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEEEEEE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Question badge
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: TText(
                                    "Q${qIndex + 1}",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TText(
                              _formatQuestionText(question.text),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: Color(0xFF111827),
                                height: 1.35,
                              ),
                            ),
                            if (question.quantityValue != null &&
                                question.quantityValue!.trim().isNotEmpty) ...[
                              _buildQuantityValue(
                                question.quantityValue!,
                              ),
                            ],
                            if (question.description != null &&
                                question.description!.trim().isNotEmpty) ...[
                              _buildQuestionDescription(
                                question.description!,
                              ),
                            ],
                            if (question.referenceImage != null &&
                                question.referenceImage!.trim().isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Builder(builder: (context) {
                                final imageUrl =
                                    formatImageUrl(question.referenceImage);

                                if (imageUrl.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                return GestureDetector(
                                  onTap: () => _viewImage(context, imageUrl),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      constraints:
                                          const BoxConstraints(maxHeight: 200),
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: const Color(0xFFE5E7EB)),
                                      ),
                                      child: CustomImageWidget(
                                        url: imageUrl,
                                        width: double.infinity,
                                        height: 180,
                                        errorIconSize: 30,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                            const SizedBox(height: 12),
                            _buildAnswerField(
                                context, question, answer, rowIndex),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _ActionChipButton(
                                  icon: Icons.comment_outlined,
                                  label: "Add Comment",
                                  isActive: answer?.showComment == true,
                                  activeColor: const Color(0xFF2563EB),
                                  onTap: () {
                                    controller.toggleComment(
                                        question.id!, rowIndex);
                                  },
                                ),
                                _ActionChipButton(
                                  icon: Icons.camera_alt_outlined,
                                  label: "Add Photo",
                                  isActive: answer?.mediaFile != null,
                                  activeColor: const Color(0xFF16A34A),
                                  onTap: () async {
                                    final source =
                                        await showModalBottomSheet<ImageSource>(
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
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            20),
                                                  ),
                                                ),
                                                const SizedBox(height: 24),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: _imageSourceTile(
                                                        icon: Icons
                                                            .camera_alt_rounded,
                                                        title: "Camera",
                                                        onTap: () {
                                                          Get.back(
                                                            result: ImageSource
                                                                .camera,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 14),
                                                    Expanded(
                                                      child: _imageSourceTile(
                                                        icon: Icons
                                                            .photo_library_rounded,
                                                        title: "Gallery",
                                                        onTap: () {
                                                          Get.back(
                                                            result: ImageSource
                                                                .gallery,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );

                                    if (source == null) return;

                                    controller.captureQuestionImage(
                                      question.id!,
                                      rowIndex,
                                      source: source,
                                    );
                                  },
                                ),
                              ],
                            ),
                            // Comment field
                            if (answer?.showComment == true) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                initialValue: answer?.makerRemarks ?? "",
                                maxLines: 3,
                                decoration: _inputDecoration(
                                  label: "Comment",
                                  hint: "Write your remarks here",
                                  prefixIcon: Icons.edit_note_outlined,
                                ),
                                onChanged: (value) {
                                  final key = "${question.id!}_$rowIndex";
                                  final old = controller.answers[key];
                                  if (old == null) return;
                                  controller.answers[key] = SafetyAnswerModel(
                                    templateQuestionId: old.templateQuestionId,
                                    rowIndex: rowIndex,
                                    answer: old.answer,
                                    makerRemarks: value,
                                    mediaFile: old.mediaFile,
                                    showComment: old.showComment,
                                  );
                                },
                              ),
                            ],
                            // Photo preview
                            if (answer?.mediaFile != null) ...[
                              const SizedBox(height: 12),
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      answer!.mediaFile!,
                                      height: 72,
                                      width: 72,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () {
                                        controller.removeQuestionImage(
                                            question.id!, rowIndex);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    });
                  },
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildAnswerField(
    BuildContext context,
    Questions question,
    SafetyAnswerModel? answer,
    int rowIndex,
  ) {
    final normalizedType = (question.type ?? "").trim().toLowerCase();
    final controllerKey = "${question.id}_$rowIndex";

    if (normalizedType == "short_answer") {
      final textController =
          _getQuestionController(controllerKey, answer?.answer ?? "");
      return TextField(
        controller: textController,
        decoration: _inputDecoration(
          label: "Answer",
          hint: "Enter short answer",
        ),
        onChanged: (value) {
          controller.updateTextAnswer(question.id!, rowIndex, value);
        },
      );
    } else if (normalizedType == "date") {
      final textController =
          _getQuestionController(controllerKey, answer?.answer ?? "");
      if (textController.text != (answer?.answer ?? "")) {
        textController.text = answer?.answer ?? "";
      }
      return TextField(
        controller: textController,
        readOnly: true,
        decoration: _inputDecoration(
          label: "Select Date",
          hint: "Choose a date",
          suffixIcon:
              const Icon(Icons.calendar_today, color: Color(0xFF6B7280)),
        ),
        onTap: () async {
          final now = DateTime.now();
          DateTime? parsedDate;
          if (answer?.answer != null && answer!.answer.isNotEmpty) {
            try {
              parsedDate = DateFormat("dd-MM-yyyy").parseStrict(answer.answer);
            } catch (_) {
              try {
                parsedDate =
                    DateFormat("dd/MM/yyyy").parseStrict(answer.answer);
              } catch (_) {
                parsedDate = DateTime.tryParse(answer.answer);
              }
            }
          }
          final picked = await showDatePicker(
            context: context,
            initialDate: parsedDate ?? now,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            final formattedDate = DateFormat("dd-MM-yyyy").format(picked);
            textController.text = formattedDate;
            controller.updateTextAnswer(question.id!, rowIndex, formattedDate);
          }
        },
      );
    } else if (normalizedType == "paragraph") {
      final textController =
          _getQuestionController(controllerKey, answer?.answer ?? "");
      return TextField(
        controller: textController,
        maxLines: 5,
        minLines: 3,
        decoration: _inputDecoration(
          label: "Answer",
          hint: "Enter your answer here...",
        ),
        onChanged: (value) {
          controller.updateTextAnswer(question.id!, rowIndex, value);
        },
      );
    } else {
      if (question.options == null || question.options!.isEmpty) {
        final textController =
            _getQuestionController(controllerKey, answer?.answer ?? "");
        return TextField(
          controller: textController,
          decoration: _inputDecoration(
            label: "Answer",
            hint: "Enter answer",
          ),
          onChanged: (value) {
            controller.updateTextAnswer(question.id!, rowIndex, value);
          },
        );
      }

      // Color palette cycling for generic multiple-choice options
      final List<Map<String, Color>> multiChoicePalette = [
        {
          'selectedBg': const Color(0xFFDCFCE7),
          'unselectedBg': const Color(0xFFF0FDF4),
          'border': const Color(0xFF16A34A),
          'text': const Color(0xFF15803D),
        },
        {
          'selectedBg': const Color(0xFFFEE2E2),
          'unselectedBg': const Color(0xFFFEF2F2),
          'border': const Color(0xFFDC2626),
          'text': const Color(0xFFB91C1C),
        },
        {
          'selectedBg': const Color(0xFFFEF3C7),
          'unselectedBg': const Color(0xFFFFFBEB),
          'border': const Color(0xFFFF7A22),
          'text': const Color(0xFFFF7A22),
        },
      ];

      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: question.options!.asMap().entries.map((entry) {
          final optionIndex = entry.key;
          final option = entry.value;
          final selected = answer?.answer == option;
          final normalizedOption = option.trim().toLowerCase();

          Color selectedBgColor;
          Color unselectedBgColor;
          Color borderColor;
          Color textColor;

          switch (normalizedOption) {
            case "ok":
            case "yes":
            case "pass":
            case "safe":
            case "satisfactory":
            case "good":
            case "true":
              selectedBgColor = const Color(0xFFDCFCE7);
              unselectedBgColor = const Color(0xFFF0FDF4);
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
              selectedBgColor = const Color(0xFFFEE2E2);
              unselectedBgColor = const Color(0xFFFEF2F2);
              borderColor = const Color(0xFFDC2626);
              textColor = const Color(0xFFB91C1C);
              break;
            case "n/a":
            case "na":
            case "not applicable":
              selectedBgColor = const Color(0xFFFEF3C7);
              unselectedBgColor = const Color(0xFFFFFBEB);
              borderColor = const Color(0xFFFF7A22);
              textColor = const Color(0xFFFF7A22);
              break;
            default:
              final palette =
                  multiChoicePalette[optionIndex % multiChoicePalette.length];
              selectedBgColor = palette['selectedBg']!;
              unselectedBgColor = palette['unselectedBg']!;
              borderColor = palette['border']!;
              textColor = palette['text']!;
          }

          return ChoiceChip(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(option),
            ),
            selected: selected,
            selectedColor: selectedBgColor,
            backgroundColor: unselectedBgColor,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
            side: BorderSide(
              color:
                  selected ? borderColor : borderColor.withValues(alpha: 0.45),
              width: 1.2,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            onSelected: (_) {
              controller.selectAnswer(question.id!, rowIndex, option);
            },
          );
        }).toList(),
      );
    }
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
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: const Color(0xFF2563EB)),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildSectionHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  static InputDecoration _inputDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.3),
      ),
    );
  }

  static InputDecorationTheme _dropdownDecorationTheme() {
    return InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.3),
      ),
    );
  }

  static Widget _buildBulletedText(
    String text, {
    TextStyle? style,
    double itemSpacing = 6,
  }) {
    final lines = text
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (lines.isEmpty) return const SizedBox.shrink();

    final defaultStyle = style ??
        const TextStyle(
          fontSize: 14,
          color: Color(0xFF4B5563),
          height: 1.4,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines.map((line) {
        final cleanedLine = line.replaceFirst(
          RegExp(r'^(?:[\bullet\-\*\u2022]\s*|\d+[\.\)]\s*)'),
          '',
        );
        final displayText = cleanedLine.isNotEmpty ? cleanedLine : line;

        return Padding(
          padding: EdgeInsets.only(bottom: itemSpacing),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "•  ",
                style: defaultStyle.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFFFF7A22),
                ),
              ),
              Expanded(
                child: Text(
                  displayText,
                  style: defaultStyle,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  static Widget _buildQuantityValue(String quantityValue) {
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
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: "$labelText  ",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF2563EB),
              ),
            ),
            TextSpan(
              text: valueText,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(0xFF2563EB),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildQuestionDescription(String description) {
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
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: "$labelText  ",
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Color(0xFF2563EB),
              ),
            ),
            TextSpan(
              text: valueText,
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Color(0xFF2563EB),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section Card ──────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CreateSafetyScreen._buildSectionHeader(
                  title: title,
                  subtitle: subtitle,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ─── Action Chip Button ────────────────────────────────────────────────────────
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
            Text(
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
