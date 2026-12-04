// hoto_questions_screen.dart
import 'dart:io';
import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:konstruct/src/explore/screen/HOTO/new/new_hoto_controller.dart';
import 'package:konstruct/src/project/screen/tower_level_report_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../../../../../constant/color_constant.dart';
import '../../../../../widget/custom_image_widget.dart';
import '../../../../../widget/custom_text_t.dart';
import '../../../../../widget/photoView/photo_view.dart';
import '../../../../../widget/toast_dialog.dart';
import '../../../../checklist/model/check_list_model_csm.dart';

class HotoQuestionsScreen extends StatelessWidget {
  final Checklist checklist;
  final String mode;
  final int towerID;
  final int phaseID;

  const HotoQuestionsScreen({
    super.key,
    required this.checklist,
    required this.mode,
    required this.towerID,
    required this.phaseID,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NewHotoController>();
    final items = checklist.items ?? [];
    final totalItems = items.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: CustomAppBar(
          title: "Questions",
        action: [
          Obx(() {
            final done = controller.submittedItemIds
                .where((id) => items.any((i) => i.id == id))
                .length;
            return Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F5FA),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TText(
                "$done OF $totalItems DONE",
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8A8FA8),
                ),
              ),
            );
          }),

          const SizedBox(width: 15.0,)
        ],
      ),
      body: Column(
        children: [
          /// ── Header ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TText(
                        checklist.name ?? "",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF5B6BF8),
                        ),
                      ),
                    ),

                  ],
                ),
                const SizedBox(height: 4),
                // TText(
                //   checklist.name ?? "",
                //   style: const TextStyle(
                //     fontSize: 13,
                //     color: Color(0xFF8A8FA8),
                //   ),
                // ),

              ],
            ),
          ),

          /// ── Pass All / Fail All ─────────────────────────
          // if (mode.trim().toLowerCase() != "maker")
          //   Container(
          //     color: Colors.white,
          //     padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          //     child: Row(
          //       children: [
          //         Expanded(
          //           child: _ActionButton(
          //             icon: Icons.check,
          //             label: "PASS ALL",
          //             color: const Color(0xFF6B7280),
          //             onTap: () => _passAll(controller, items),
          //           ),
          //         ),
          //         const SizedBox(width: 12),
          //         Expanded(
          //           child: _ActionButton(
          //             icon: Icons.close,
          //             label: "FAIL ALL",
          //             color: const Color(0xFF6B7280),
          //             onTap: () => _failAll(controller, items),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),

          const SizedBox(height: 8),

          /// ── Questions List ──────────────────────────────
          Expanded(
            child: Obx(() {
              final activeItems = items
                  .where((i) => !controller.submittedItemIds.contains(i.id))
                  .toList();

              if (activeItems.isEmpty) {
                return const Center(
                  child: TText(
                    "All questions answered ✓",
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                itemCount: activeItems.length,
                itemBuilder: (ctx, i) {
                  return _QuestionCard(
                    item: activeItems[i],
                    index: i + 1,
                    mode: mode,
                    checklistId: checklist.id.toString(),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ColorConstant.primary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        onPressed: () {
          Get.to(
                () => TowerLevelReportScreen(
              appbar: "Tower",
              towerId: towerID,
              phaseId: phaseID,
              roleId: mode,
            ),
          );
        },
        icon: const Icon(
          Icons.assessment_rounded,
          color: Colors.white,
          size: 20,
        ),
        label: const TText(
          "Reports",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),

      /// ── Submit Report FAB ────────────────────────────────
      // bottomNavigationBar: Container(
      //   padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      //   color: Colors.white,
      //   child: ElevatedButton.icon(
      //     onPressed: () {
      //       showToastDialog(msg: "Report submitted!");
      //       Get.back();
      //     },
      //     icon: const Icon(Icons.cloud_upload_outlined),
      //     label: const TText(
      //       "Submit Report",
      //       style: TextStyle(
      //           fontSize: 15,
      //           fontWeight: FontWeight.w600,
      //           color: Colors.white),
      //     ),
      //     style: ElevatedButton.styleFrom(
      //       backgroundColor: const Color(0xFF5B6BF8),
      //       foregroundColor: Colors.white,
      //       padding: const EdgeInsets.symmetric(vertical: 16),
      //       shape:
      //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      //       minimumSize: const Size(double.infinity, 52),
      //     ),
      //   ),
      // ),
    );
  }

  void _passAll(NewHotoController c, List<Items> items) {
    for (final item in items) {
      final passOption = item.options?.firstWhereOrNull(
            (o) => (o.choice ?? "").toLowerCase() == "p",
      );
      if (passOption != null && item.id != null) {
        c.selectOption(itemId: item.id!, optionId: passOption.id!);
      }
    }
  }

  void _failAll(NewHotoController c, List<Items> items) {
    for (final item in items) {
      final failOption = item.options?.firstWhereOrNull(
            (o) => (o.choice ?? "").toLowerCase() == "n",
      );
      if (failOption != null && item.id != null) {
        c.selectOption(itemId: item.id!, optionId: failOption.id!);
      }
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Question Card  (matches Screenshot 2 style)
// ─────────────────────────────────────────────────────────────────────────────
class _QuestionCard extends StatefulWidget {
  final Items item;
  final int index;
  final String mode;
  final String checklistId;

  const _QuestionCard({
    required this.item,
    required this.index,
    required this.mode,
    required this.checklistId,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool showComment = false;
  bool showLogs = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<NewHotoController>();

    final currentRole = widget.mode.trim().toLowerCase();

    final isMaker = currentRole == "maker";
    final isInitializer = currentRole == "intializer";
    final isChecker = currentRole == "checker";
    final isSupervisor = currentRole == "supervisor";

    /// Checker & Supervisor can select options
    final showOptions = isChecker || isSupervisor;

    final itemStatus =
    (widget.item.status ?? "").trim().toLowerCase();

    final isCompleted = itemStatus == "completed";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final selectedOptionId =
          controller.selectedOptionId(widget.item.id!);

          final isOptionSelected =
              selectedOptionId != null;

          final images =
              controller.images[widget.item.id] ?? [];

          /// ======================================================
          /// QUESTION LEVEL SUBMIT CONDITIONS
          /// ======================================================

          final canMakerSubmit =
              isMaker &&
                  itemStatus == "pending_for_maker" &&
                  !isCompleted;

          final canCheckerSupervisorSubmit =
              showOptions &&
                  isOptionSelected &&
                  !isCompleted;

          final canInitializerSubmit = isInitializer && (itemStatus == "not_started" || itemStatus == "pending" ||
                      itemStatus == "in_progress") &&
                  !isCompleted;

          return Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              /// NUMBER
              TText(
                widget.index
                    .toString()
                    .padLeft(2, '0'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF59E0B),
                ),
              ),

              const SizedBox(height: 6),

              /// QUESTION
              TText(
                widget.item.title ?? "Question",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.shade50
                      : itemStatus == "submitted"
                      ? Colors.blue.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TText(
                  isCompleted
                      ? "Completed"
                      : itemStatus == "submitted"
                      ? "Moved To Next Role"
                      : itemStatus.replaceAll("_", " ").toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isCompleted
                        ? Colors.green
                        : itemStatus == "submitted"
                        ? Colors.blue
                        : Colors.orange,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// ======================================================
              /// OPTIONS
              /// ======================================================

              if (showOptions)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children:
                  widget.item.options
                      ?.map((option) {
                    final isSelected =
                        selectedOptionId ==
                            option.id;

                    final choice =
                    (option.choice ??
                        "")
                        .toLowerCase();

                    Color borderColor;
                    Color bgColor;
                    Color iconColor;
                    Color textColor;
                    IconData iconData;

                    switch (choice) {
                      case 'p':
                        borderColor =
                        isSelected
                            ? const Color(
                            0xFF22C55E)
                            : const Color(
                            0xFFE5E7EB);

                        bgColor =
                        isSelected
                            ? const Color(
                            0xFFEFFDF4)
                            : Colors.white;

                        iconColor =
                        isSelected
                            ? const Color(
                            0xFF22C55E)
                            : const Color(
                            0xFFD1D5DB);

                        textColor =
                        isSelected
                            ? const Color(
                            0xFF22C55E)
                            : const Color(
                            0xFF9CA3AF);

                        iconData =
                        isSelected
                            ? Icons
                            .check_circle
                            : Icons
                            .check_circle_outline;

                        break;

                      case 'n':
                        borderColor =
                        isSelected
                            ? const Color(
                            0xFFEF4444)
                            : const Color(
                            0xFFE5E7EB);

                        bgColor =
                        isSelected
                            ? const Color(
                            0xFFFEF2F2)
                            : Colors.white;

                        iconColor =
                        isSelected
                            ? const Color(
                            0xFFEF4444)
                            : const Color(
                            0xFFD1D5DB);

                        textColor =
                        isSelected
                            ? const Color(
                            0xFFEF4444)
                            : const Color(
                            0xFF9CA3AF);

                        iconData =
                        isSelected
                            ? Icons.cancel
                            : Icons
                            .cancel_outlined;

                        break;

                      default:
                        borderColor =
                        isSelected
                            ? const Color(
                            0xFF8A8FA8)
                            : const Color(
                            0xFFE5E7EB);

                        bgColor =
                        isSelected
                            ? const Color(
                            0xFFF3F4F6)
                            : Colors.white;

                        iconColor =
                        isSelected
                            ? const Color(
                            0xFF6B7280)
                            : const Color(
                            0xFFD1D5DB);

                        textColor =
                        isSelected
                            ? const Color(
                            0xFF6B7280)
                            : const Color(
                            0xFF9CA3AF);

                        iconData = Icons
                            .remove_circle_outline;
                    }

                    return GestureDetector(
                      onTap:
                      isCompleted
                          ? null
                          : () {
                        controller
                            .selectOption(
                          itemId:
                          widget
                              .item
                              .id!,
                          optionId:
                          option
                              .id!,
                        );
                      },
                      child:
                      AnimatedContainer(
                        duration:
                        const Duration(
                          milliseconds:
                          200,
                        ),
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration:
                        BoxDecoration(
                          color: bgColor,
                          borderRadius:
                          BorderRadius
                              .circular(
                              12),
                          border: Border.all(
                            color:
                            borderColor,
                            width:
                            isSelected
                                ? 2
                                : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize:
                          MainAxisSize
                              .min,
                          children: [
                            Icon(
                              iconData,
                              color:
                              iconColor,
                              size: 24,
                            ),
                            const SizedBox(
                                height: 4),
                            TText(
                              option.name ??
                                  "",
                              style:
                              TextStyle(
                                fontSize:
                                13,
                                fontWeight:
                                FontWeight
                                    .w600,
                                color:
                                textColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  })
                      .toList() ??
                      [],
                ),

              /// ======================================================
              /// EVIDENCE
              /// ======================================================

              if (showOptions &&
                  isOptionSelected) ...[
                const SizedBox(height: 10),

                Row(
                  children: [
                    const TText(
                      "EVIDENCE REQUIRED",
                      style: TextStyle(
                        fontSize: 11,
                        color:
                        Color(0xFF8A8FA8),
                        letterSpacing: 0.4,
                      ),
                    ),

                    const Spacer(),

                    if ((widget.item.options
                        ?.firstWhereOrNull(
                          (o) =>
                      o.id ==
                          selectedOptionId,
                    )
                        ?.choice ??
                        "")
                        .toLowerCase() ==
                        "n")
                      const TText(
                        "1 RAISED",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                          FontWeight.w700,
                          color:
                          Color(0xFFEF4444),
                          letterSpacing: 0.4,
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 14),

              /// ======================================================
              /// IMAGE + COMMENT
              /// ======================================================

              if (!isCompleted)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await _openCamera(
                          context,
                          controller,
                        );
                      },
                      child: Row(
                        children: [
                          Icon(
                            images.isNotEmpty
                                ? Icons.image
                                : Icons
                                .add_photo_alternate_outlined,
                            size: 18,
                            color: const Color(
                                0xFF8A8FA8),
                          ),
                          const SizedBox(width: 4),
                          TText(
                            images.isNotEmpty
                                ? "${images.length} Image(s)"
                                : "Add Image",
                            style:
                            const TextStyle(
                              fontSize: 13,
                              color: Color(
                                  0xFF8A8FA8),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showComment =
                          !showComment;
                        });
                      },
                      child: Row(
                        children: [
                          Icon(
                            showComment
                                ? Icons.comment
                                : Icons
                                .comment_outlined,
                            size: 18,
                            color: const Color(
                                0xFF8A8FA8),
                          ),
                          const SizedBox(width: 4),
                          const TText(
                            "Add Comment",
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(
                                  0xFF8A8FA8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

              /// COMMENT FIELD
              if (showComment)
                Padding(
                  padding:
                  const EdgeInsets.only(
                      top: 10),
                  child: TextField(
                    key: ValueKey(widget.item.id),
                    onChanged: (v) {
                      controller.setRemark(
                        widget.item.id!,
                        v,
                      );
                    },
                    decoration:
                    InputDecoration(
                      hintText:
                      "Enter your comment...",
                      filled: true,
                      fillColor:
                      const Color(
                          0xFFF4F5FA),
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                            10),
                        borderSide:
                        BorderSide.none,
                      ),
                    ),
                  ),
                ),

              /// ======================================================
              /// SUBMIT BUTTONS
              /// ======================================================

              /// Checker & Supervisor
              if (canCheckerSupervisorSubmit)
                Padding(
                  padding:
                  const EdgeInsets.only(
                      top: 12),
                  child:
                  CustomMaterialButton(
                    onPressed: () {
                      controller.submitAnswer(
                        itemId:
                        widget.item.id!,
                      );
                    },
                    title: "Submit",
                  ),
                ),

              /// Initializer
              if (canInitializerSubmit)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: CustomMaterialButton(
                    onPressed: () async {
                      // final success =
                      await controller.initializeChecklistItem(
                        checklistId: widget.checklistId,
                        itemId: widget.item.id.toString(),
                      );
                      setState(() {
                        widget.item.status = "submitted";
                      });
                      // if(success == true){
                      //
                      //   /// increase 0 OF 34 counter
                      //   controller.submittedItemIds.add(widget.item.id!);
                      //
                      //   /// update local status
                      //   setState(() {
                      //     widget.item.status = "submitted";
                      //   });
                      //
                      //   showToastDialog(
                      //     msg: "Question moved to next role",
                      //   );
                      // }
                    },
                    title: "Submit",
                  ),
                ),

              /// Maker
              if (canMakerSubmit)
                Padding(
                  padding:
                  const EdgeInsets.only(
                      top: 12),
                  child:
                  CustomMaterialButton(
                    onPressed: () {
                      controller
                          .submitMakerAnswer(
                        itemId:
                        widget.item.id!,
                      );
                    },
                    title: "Submit",
                  ),
                ),

              /// ======================================================
              /// LOGS
              /// ======================================================

              if (widget.item.submissions !=
                  null &&
                  widget.item.submissions!
                      .isNotEmpty) ...[
                const SizedBox(height: 10),

                GestureDetector(
                  onTap: () {
                    setState(() {
                      showLogs = !showLogs;
                    });
                  },
                  child: TText(
                    showLogs
                        ? "Hide Logs ▲"
                        : "View Logs ▼",
                    style: const TextStyle(
                      color:
                      Color(0xFF5B6BF8),
                      fontWeight:
                      FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),

                if (showLogs) _buildLogs(),
              ],
            ],
          );
        }),
      ),
    );
  }

  Widget _buildLogs() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F5FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children:
        widget.item.submissions!.map((sub) {
          return Container(
            margin:
            const EdgeInsets.only(
                bottom: 10),
            padding:
            const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                if (sub.sendMakerMediaMulti != null && sub.sendMakerMediaMulti!.isNotEmpty)
                  _buildMediaGrid('Maker Photos:', sub.sendMakerMediaMulti!),
                if (sub.sendSupervisorMediaMulti != null && sub.sendSupervisorMediaMulti!.isNotEmpty)
                  _buildMediaGrid('Supervisor Photos:', sub.sendSupervisorMediaMulti!),
                if (sub.sendCheckerMediaMulti != null && sub.sendCheckerMediaMulti!.isNotEmpty)
                  _buildMediaGrid('Checker Photos:', sub.sendCheckerMediaMulti!),
                _logRow(
                    'Status:', sub.status),
                _logRow(
                  'Attempts:',
                  sub.attempts?.toString(),
                ),

                if (sub.makerRemarks
                    ?.isNotEmpty ??
                    false)
                  _logRow(
                    'Maker Remarks:',
                    sub.makerRemarks,
                  ),

                if (sub.supervisorRemarks
                    ?.isNotEmpty ??
                    false)
                  _logRow(
                    'Supervisor Remarks:',
                    sub.supervisorRemarks,
                  ),

                if (sub.checkerRemarks
                    ?.isNotEmpty ??
                    false)
                  _logRow(
                    'Checker Remarks:',
                    sub.checkerRemarks,
                  ),

                if (sub.createdAt != null)
                  _logRow(
                    'Submitted At:',
                    _formatDate(
                        sub.createdAt!),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMediaGrid(String title, List<String> urls) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(title, style: _subLabelStyle()),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: urls.map((u) => GestureDetector(
            onTap: () {
              Get.to(() => PhotoViewScreen(imageUrl: u)); // u is image URL or file path string
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CustomImageWidget(
                  url: u,
                  width: 72,
                  height: 72,
                  errorIconSize: 15.0),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _logRow(
      String label,
      String? value,
      ) {
    if (value == null || value.isEmpty) {
      return const SizedBox();
    }

    return Padding(
      padding:
      const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          TText(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),

          const SizedBox(width: 4),

          Expanded(
            child: TText(
              value,
              style: const TextStyle(
                  fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _subLabelStyle() => const TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 13,
  );

  String _formatDate(String d) {
    try {
      final dt =
      DateTime.parse(d).toLocal();

      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return d;
    }
  }

  Future<void> _openCamera(
      BuildContext context,
      NewHotoController controller,
      ) async {
    try {
      final path =
      await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const TText(
                  "Capture Image"),
              backgroundColor:
              Colors.black,
              foregroundColor:
              Colors.white,
            ),
            body:
            CameraAwesomeBuilder.awesome(
              saveConfig:
              SaveConfig.photo(),
              onMediaCaptureEvent:
                  (event) {
                if (event.status ==
                    MediaCaptureStatus
                        .success &&
                    event.isPicture) {
                  event.captureRequest.when(
                    single: (s) {
                      final p =
                          s.file?.path;
                      if (p != null) {
                        Navigator.pop(
                            context, p);
                      }
                    },
                    multiple: (_) {},
                  );
                }
              },
            ),
          ),
        ),
      );

      if (path != null &&
          path.isNotEmpty) {
        final list =
            controller.images[
            widget.item.id] ??
                [];

        list.add(File(path));

        controller.images[
        widget.item.id ?? 0] = list;
      }
    } catch (_) {
      showToastDialog(
          msg: "Camera failed");
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pass All / Fail All button
// ─────────────────────────────────────────────────────────────────────────────
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F5FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            TText(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
