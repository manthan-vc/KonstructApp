// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/project/controller/floor_level_checklist_controller.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_material_button.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../../widget/photoView/photo_view.dart';
import '../../../widget/toast_dialog.dart';
import '../../checklist/model/check_list_model_csm.dart';

// ─── Screen Design Tokens ────────────────────────────────────────────────────

const _kBgColor = Color(0xFFF5F6FA);
const _kBorderColor = Color(0xFFE6EAF2);
const _kSurfaceMuted = Color(0xFFF8FAFC);
const _kTextPrimary = Color(0xFF1E293B);
const _kTextSecondary = Color(0xFF64748B);
const _kPrimarySoft = Color(0xFFEEF2FF);

// ─── Status Presentation Helpers ─────────────────────────────────────────────

String _formatStatusLabel(String? rawStatus) {
  final raw = (rawStatus ?? 'pending').trim();
  if (raw.isEmpty) return 'Pending';
  switch (raw.toLowerCase()) {
    case 'pending_for_maker':
    case 'tetmpory_maker':
    case 'temporary_maker':
      return 'Pending for Maker';
    case 'pending_for_inspector':
      return 'Pending for Checker';
    case 'pending_for_supervisor':
    case 'tetmpory_inspctor':
      return 'Pending for Supervisor';
    case 'rejected_by_checker':
      return 'Rejected by Checker';
    case 'in_progress':
    case 'work_in_progress':
      return 'In Progress';
    case 'not_started':
      return 'Not Started';
    case 'completed':
      return 'Completed';
    default:
      return raw
          .split('_')
          .where((w) => w.isNotEmpty)
          .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
          .join(' ');
  }
}

class _StatusColors {
  final Color bg;
  final Color fg;
  const _StatusColors(this.bg, this.fg);
}

_StatusColors _statusColorsFor(String? rawStatus) {
  switch ((rawStatus ?? '').trim().toLowerCase()) {
    case 'completed':
      return const _StatusColors(Color(0xFFDCFCE7), Color(0xFF15803D));
    case 'rejected_by_checker':
      return const _StatusColors(Color(0xFFFEE2E2), Color(0xFFB91C1C));
    case 'in_progress':
    case 'work_in_progress':
      return const _StatusColors(Color(0xFFDBEAFE), Color(0xFF1D4ED8));
    case 'not_started':
      return const _StatusColors(Color(0xFFF1F5F9), Color(0xFF475569));
    case 'pending_for_inspector':
    case 'pending_for_supervisor':
    case 'tetmpory_inspctor':
      return const _StatusColors(Color(0xFFFEF3C7), Color(0xFFB45309));
    case 'pending_for_maker':
    case 'tetmpory_maker':
    case 'temporary_maker':
    default:
      return const _StatusColors(Color(0xFFFFEDD5), Color(0xFFC2410C));
  }
}

String _formatSubmissionDate(String dateStr) {
  try {
    final dt = DateTime.parse(dateStr).toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = dt.day.toString().padLeft(2, '0');
    final month = months[dt.month - 1];
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final hour = hour12.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day $month ${dt.year}, $hour:$minute $period';
  } catch (_) {
    return dateStr;
  }
}

// ─── Main Screen ─────────────────────────────────────────────────────────────

class FloorLevelChecklistScreen extends StatefulWidget {
  const FloorLevelChecklistScreen({
    super.key,
    required this.mode,
    required this.projectID,
    required this.phaseID,
    required this.towerName,
    required this.towerID,
    required this.floorID,
  });

  final String mode;
  final String projectID;
  final String phaseID;
  final String towerName;
  final String towerID;
  final String floorID;

  @override
  State<FloorLevelChecklistScreen> createState() =>
      _FloorLevelChecklistScreenState();
}

class _FloorLevelChecklistScreenState extends State<FloorLevelChecklistScreen> {
  late FloorLevelChecklistController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<FloorLevelChecklistController>()) {
      controller = Get.find<FloorLevelChecklistController>();
    } else {
      controller = Get.put(FloorLevelChecklistController());
    }
    Future.delayed(
      Duration.zero,
      () async {
        final role = await LocalPreference.getRole();
        if (role.trim().toLowerCase() == "intializer") {
          await controller.fetchInitConTText(
            projectID: widget.projectID,
            phaseID: widget.phaseID,
            towerID: widget.towerID,
            levelID: widget.floorID,
          );
        }

        await controller.fetchTowerChecklistData(
          projectId: widget.projectID,
          phaseId: widget.phaseID,
          towerId: widget.towerID,
          buildingId: widget.towerID,
          levelId: widget.floorID,
        );
      },
    );
  }

  Future<void> _refresh() async {
    await controller.fetchTowerChecklistData(
      projectId: widget.projectID,
      phaseId: widget.phaseID,
      towerId: widget.towerID,
      buildingId: widget.towerID,
      levelId: widget.floorID,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.mode.trim().toLowerCase() == "intializer") {
      return _InitializerView();
    }

    return Scaffold(
      backgroundColor: _kBgColor,
      appBar: const CustomAppBar(
        title: "Floor Checklists",
        backColor: ColorConstant.white,
      ),
      body: Obx(() {
        final model = controller.floorChecklistResponse.value;
        final init = controller.initializerList;

        if (controller.floorNotificationLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: ColorConstant.primary),
          );
        }
        if (model == null && controller.allChecklists.isEmpty) {
          return _buildEmptyState();
        }
        final checklists = controller.allChecklists.isNotEmpty
            ? controller.allChecklists.toList()
            : (model != null
                ? _getAllChecklists(model, init)
                : <Checklist>[]);

        final filteredChecklists = checklists
            .map((checklist) {
              final filteredItems = checklist.items
                  ?.where(
                      (item) => !controller.submittedItemIds.contains(item.id))
                  .toList();

              return Checklist(
                id: checklist.id,
                name: checklist.name,
                status: checklist.status,
                items: filteredItems,
              );
            })
            .where((c) => c.items != null && c.items!.isNotEmpty)
            .toList();

        if (filteredChecklists.isEmpty) {
          return _buildEmptyState();
        }

        final totalItems = filteredChecklists.fold<int>(
          0,
          (sum, c) => sum + (c.items?.length ?? 0),
        );
        final completedItems = filteredChecklists.fold<int>(
          0,
          (sum, c) =>
              sum +
              (c.items
                      ?.where(
                        (i) => (i.status ?? '').trim().toLowerCase() ==
                            'completed',
                      )
                      .length ??
                  0),
        );

        return RefreshIndicator(
          color: ColorConstant.primary,
          onRefresh: _refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              _buildSummaryBanner(
                checklistCount: filteredChecklists.length,
                totalItems: totalItems,
                completedItems: completedItems,
              ),
              const SizedBox(height: 14),
              ...filteredChecklists.asMap().entries.map((entry) {
                return ChecklistGroupCard(
                  key: ValueKey(entry.value.id ?? entry.key),
                  checklist: entry.value,
                  initiallyExpanded: entry.key == 0,
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSummaryBanner({
    required int checklistCount,
    required int totalItems,
    required int completedItems,
  }) {
    final pendingItems = totalItems - completedItems;
    final checklistLabel =
        checklistCount == 1 ? '1 Checklist' : '$checklistCount Checklists';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _kPrimarySoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.layers_outlined,
              color: ColorConstant.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  widget.towerName.isNotEmpty
                      ? widget.towerName
                      : checklistLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _kTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                TText(
                  '$checklistLabel · $totalItems ${totalItems == 1 ? 'item' : 'items'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: _kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (completedItems > 0)
            _MiniCountPill(
              count: completedItems,
              label: 'Done',
              bg: const Color(0xFFDCFCE7),
              fg: const Color(0xFF15803D),
            ),
          if (completedItems > 0 && pendingItems > 0) const SizedBox(width: 6),
          if (pendingItems > 0)
            _MiniCountPill(
              count: pendingItems,
              label: 'Open',
              bg: const Color(0xFFFFEDD5),
              fg: const Color(0xFFC2410C),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: _kPrimarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: ColorConstant.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const TText(
              "No questions found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _kTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const TText(
              "There are no checklists available for this floor right now.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: _kTextSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Checklist> _getAllChecklists(
      CheckListModelCSM model, List<Checklist> check) {
    final List<Checklist> allChecklists = [];

    if (model.results == null) return allChecklists;

    if (widget.mode.trim().toLowerCase() == "maker") {
      allChecklists.addAll(check);
      return allChecklists;
    }

    for (final result in model.results!) {
      if (result.assignedToMe != null) {
        allChecklists.addAll(result.assignedToMe!);
      }
      if (result.availableForMe != null) {
        allChecklists.addAll(result.availableForMe!);
      }
    }

    return allChecklists;
  }
}

// ─── Checklist Group Card ────────────────────────────────────────────────────

class ChecklistGroupCard extends StatefulWidget {
  final Checklist checklist;
  final bool initiallyExpanded;

  const ChecklistGroupCard({
    super.key,
    required this.checklist,
    this.initiallyExpanded = false,
  });

  @override
  State<ChecklistGroupCard> createState() => _ChecklistGroupCardState();
}

class _ChecklistGroupCardState extends State<ChecklistGroupCard> {
  late bool isExpanded;

  @override
  void initState() {
    super.initState();
    isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    final items = widget.checklist.items
            ?.where((item) => !controller.submittedItemIds.contains(item.id))
            .toList() ??
        [];

    if (items.isEmpty) return const SizedBox();

    final completedCount = items
        .where((i) => (i.status ?? '').trim().toLowerCase() == 'completed')
        .length;
    final allDone = completedCount == items.length;
    final itemWord = items.length == 1 ? 'item' : 'items';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Header (entire row tappable) ─────────────────────────
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(16),
                bottom: Radius.circular(isExpanded ? 0 : 16),
              ),
              onTap: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: allDone
                            ? const Color(0xFFDCFCE7)
                            : _kPrimarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        allDone
                            ? Icons.task_alt_rounded
                            : Icons.fact_check_outlined,
                        size: 20,
                        color: allDone
                            ? const Color(0xFF15803D)
                            : ColorConstant.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            widget.checklist.name ?? "Checklist",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _kTextPrimary,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              TText(
                                "${items.length} $itemWord",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _kTextSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 3,
                                height: 3,
                                decoration: const BoxDecoration(
                                  color: _kTextSecondary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              TText(
                                "$completedCount/${items.length} completed",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: allDone
                                      ? const Color(0xFF15803D)
                                      : _kTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _kSurfaceMuted,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: _kBorderColor),
                      ),
                      child: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOut,
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: _kTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── Expanded Questions ───────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Column(
                    children: [
                      const Divider(height: 1, color: _kBorderColor),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: Column(
                          children: items.asMap().entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _QuestionCard(
                                item: entry.value,
                                index: entry.key + 1,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

// ─── Question Card ───────────────────────────────────────────────────────────

class _QuestionCard extends StatefulWidget {
  final Items item;
  final int index;

  const _QuestionCard({required this.item, required this.index});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool showLogs = false;
  bool showComment = false;
  bool showCamera = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    final isMaker = controller.role.value.trim().toLowerCase() == "maker";
    final status = (widget.item.status ?? '').trim().toLowerCase();
    final isCompleted = status == "completed";
    final canAct = _isItemActionable(widget.item, controller.role.value);
    final statusColors = _statusColorsFor(widget.item.status);
    final submissions = widget.item.submissions ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kSurfaceMuted,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _kBorderColor),
      ),
      child: Obx(() {
        final selectedOptionId = controller.selectedOptionId(widget.item.id!);
        final isOptionSelected = selectedOptionId != null;
        final addedImages = controller.images[widget.item.id] ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Question Number + Title ───────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  margin: const EdgeInsets.only(top: 1, right: 9),
                  decoration: BoxDecoration(
                    color: _kPrimarySoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: TText(
                    widget.index.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.primary,
                    ),
                  ),
                ),
                Expanded(
                  child: TText(
                    widget.item.title ?? "Question",
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: _kTextPrimary,
                      height: 1.38,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ─── Status + View Only Badge ──────────────────────────
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColors.bg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColors.fg,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      TText(
                        _formatStatusLabel(widget.item.status),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: statusColors.fg,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!canAct && !isCompleted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF2F6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD8DEE8)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 13,
                          color: _kTextSecondary,
                        ),
                        SizedBox(width: 4),
                        TText(
                          "View Only",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: _kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // ─── Options (non-Maker) ───────────────────────────────
            if (!isMaker &&
                widget.item.options != null &&
                widget.item.options!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.item.options!.map((option) {
                  final isSelected = selectedOptionId == option.id;

                  Color accentColor;
                  IconData optionIcon;

                  switch ((option.choice ?? "").toLowerCase()) {
                    case 'p':
                      accentColor = const Color(0xFF16A34A);
                      optionIcon = Icons.check_circle_rounded;
                      break;
                    case 'n':
                      accentColor = const Color(0xFFDC2626);
                      optionIcon = Icons.cancel_rounded;
                      break;
                    case 'a':
                      accentColor = const Color(0xFFD97706);
                      optionIcon = Icons.remove_circle_rounded;
                      break;
                    default:
                      accentColor = _kTextSecondary;
                      optionIcon = Icons.radio_button_checked_rounded;
                  }

                  final Color bgColor;
                  final Color borderColor;
                  final Color fgColor;

                  if (!canAct) {
                    bgColor = ColorConstant.white;
                    borderColor = _kBorderColor;
                    fgColor = _kTextSecondary;
                  } else if (isSelected) {
                    bgColor = accentColor;
                    borderColor = accentColor;
                    fgColor = ColorConstant.white;
                  } else {
                    bgColor = ColorConstant.white;
                    borderColor = accentColor.withValues(alpha: 0.45);
                    fgColor = accentColor;
                  }

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: !canAct
                          ? null
                          : () {
                              controller.selectOption(
                                itemId: widget.item.id!,
                                optionId: option.id!,
                              );
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 8),
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: borderColor,
                            width: isSelected && canAct ? 1.4 : 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected && canAct
                                  ? optionIcon
                                  : Icons.radio_button_unchecked_rounded,
                              size: 16,
                              color: fgColor,
                            ),
                            const SizedBox(width: 6),
                            TText(
                              option.name ?? "",
                              style: TextStyle(
                                fontSize: 13,
                                color: fgColor,
                                fontWeight: isSelected && canAct
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            // ─── Action Toolbar (only when actionable) ─────────────
            if (canAct) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionChip(
                    icon: showComment
                        ? Icons.chat_bubble_rounded
                        : Icons.chat_bubble_outline_rounded,
                    label: "Comment",
                    active: showComment,
                    onTap: () {
                      setState(() {
                        showComment = !showComment;
                      });
                    },
                  ),
                  _ActionChip(
                    icon: Icons.camera_alt_outlined,
                    label: addedImages.isEmpty
                        ? "Photo"
                        : "Photos (${addedImages.length})",
                    active: showCamera || addedImages.isNotEmpty,
                    onTap: () async {
                      setState(() {
                        showCamera = true;
                      });
                      await openCamera(context, widget.item.id!, controller);
                    },
                  ),
                ],
              ),
            ],

            // ─── Comment Input ─────────────────────────────────────
            if (canAct && showComment)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  key: ValueKey(widget.item.id),
                  maxLines: 3,
                  minLines: 2,
                  style: const TextStyle(fontSize: 13.5, color: _kTextPrimary),
                  onChanged: (value) {
                    controller.setRemark(widget.item.id!, value);
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: ColorConstant.white,
                    hintText: "Write your remark or observation...",
                    hintStyle:
                        const TextStyle(fontSize: 13, color: _kTextSecondary),
                    contentPadding: const EdgeInsets.all(12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: _kBorderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(
                        color: ColorConstant.primary,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),

            // ─── Image Count Info ──────────────────────────────────
            if (canAct && showCamera && addedImages.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 15,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 5),
                    TText(
                      "${addedImages.length} ${addedImages.length == 1 ? 'image' : 'images'} attached",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),

            // ─── Submit Buttons ────────────────────────────────────
            if (!isMaker && canAct && isOptionSelected)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: CustomMaterialButton(
                  onPressed: () {
                    controller.submitAnswer(itemId: widget.item.id!);
                  },
                  title: "Submit",
                ),
              ),

            if (isMaker && canAct)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: CustomMaterialButton(
                  onPressed: () {
                    controller.submitMakerAnswer(itemId: widget.item.id!);
                  },
                  title: "Submit",
                ),
              ),

            // ─── Activity Logs Section ─────────────────────────────
            if (submissions.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: _kBorderColor),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  setState(() {
                    showLogs = !showLogs;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 17,
                        color: ColorConstant.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TText(
                          "Activity Logs (${submissions.length})",
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.primary,
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: showLogs ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: ColorConstant.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: showLogs
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          children: submissions.asMap().entries.map((entry) {
                            return _buildSubmissionCard(
                              entry.value,
                              entry.key + 1,
                            );
                          }).toList(),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildSubmissionCard(dynamic submission, int fallbackAttempt) {
    final sColors = _statusColorsFor(submission.status?.toString());
    final attemptNum = submission.attempts ?? fallbackAttempt;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Attempt Header + Status Pill
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _kBgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _kBorderColor),
                ),
                child: TText(
                  "Attempt $attemptNum",
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _kTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (submission.status != null &&
                  submission.status.toString().trim().isNotEmpty)
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: sColors.bg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TText(
                      _formatStatusLabel(submission.status.toString()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: sColors.fg,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          if (submission.createdAt != null &&
              submission.createdAt.toString().trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 13.5,
                  color: _kTextSecondary,
                ),
                const SizedBox(width: 5),
                TText(
                  _formatSubmissionDate(submission.createdAt.toString()),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: _kTextSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          // Remarks
          if (submission.makerRemarks != null &&
              submission.makerRemarks!.trim().isNotEmpty)
            _buildRemarkBlock('Maker Remarks', submission.makerRemarks!),
          if (submission.supervisorRemarks != null &&
              submission.supervisorRemarks!.trim().isNotEmpty)
            _buildRemarkBlock(
                'Supervisor Remarks', submission.supervisorRemarks!),
          if (submission.checkerRemarks != null &&
              submission.checkerRemarks!.trim().isNotEmpty)
            _buildRemarkBlock('Checker Remarks', submission.checkerRemarks!),
          if (submission.remarks != null &&
              submission.remarks!.trim().isNotEmpty)
            _buildRemarkBlock('Remarks', submission.remarks!),

          // Single Photos
          if (submission.makerMedia != null)
            _buildSinglePhoto('Maker Photo', submission.makerMedia),
          if (submission.reviewerPhoto != null)
            _buildSinglePhoto('Supervisor Photo', submission.reviewerPhoto),
          if (submission.inspectorPhoto != null)
            _buildSinglePhoto('Checker Photo', submission.inspectorPhoto),

          // Multi Photo Grids
          if (submission.sendMakerMediaMulti != null &&
              submission.sendMakerMediaMulti!.isNotEmpty)
            _buildMediaGrid('Maker Photos', submission.sendMakerMediaMulti!),
          if (submission.sendSupervisorMediaMulti != null &&
              submission.sendSupervisorMediaMulti!.isNotEmpty)
            _buildMediaGrid(
                'Supervisor Photos', submission.sendSupervisorMediaMulti!),
          if (submission.sendCheckerMediaMulti != null &&
              submission.sendCheckerMediaMulti!.isNotEmpty)
            _buildMediaGrid(
                'Checker Photos', submission.sendCheckerMediaMulti!),
        ],
      ),
    );
  }

  Widget _buildRemarkBlock(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _kSurfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _kTextSecondary,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 3),
          TText(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: _kTextPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSinglePhoto(String label, dynamic url) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: _kTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () {
              Get.to(() => PhotoViewScreen(imageUrl: url));
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _kBorderColor),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Image.network(
                  url.toString(),
                  height: 96,
                  width: 96,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaGrid(String title, List<String> urls) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: _kTextSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: urls
                .map(
                  (u) => GestureDetector(
                    onTap: () {
                      Get.to(() => PhotoViewScreen(imageUrl: u));
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.network(
                        u,
                        height: 74,
                        width: 74,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  bool _isItemActionable(Items item, String rawRole) {
    final role = rawRole.trim().toUpperCase();
    final status = (item.status ?? '').trim().toLowerCase();

    if (status == 'completed') return false;

    switch (role) {
      case 'MAKER':
        return const {
          'pending_for_maker',
          'tetmpory_maker',
          'temporary_maker',
          'rejected_by_checker',
        }.contains(status);
      case 'CHECKER':
        return status == 'pending_for_inspector';
      case 'SUPERVISOR':
        return const {
          'pending_for_supervisor',
          'tetmpory_inspctor',
        }.contains(status);
      default:
        return false;
    }
  }

  Future<void> openCamera(
    BuildContext context,
    int itemId,
    FloorLevelChecklistController controller,
  ) async {
    try {
      final capturedImagePath = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const TText("Capture Image"),
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            body: CameraAwesomeBuilder.awesome(
              saveConfig: SaveConfig.photo(),
              onMediaCaptureEvent: (event) {
                if (event.status == MediaCaptureStatus.success &&
                    event.isPicture) {
                  event.captureRequest.when(
                    single: (single) {
                      final path = single.file?.path;
                      if (path != null) {
                        Navigator.pop(context, path);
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

      if (capturedImagePath != null && capturedImagePath.isNotEmpty) {
        final file = File(capturedImagePath);
        final list = controller.images[itemId] ?? [];
        list.add(file);
        controller.images[itemId] = list;
      }
    } catch (e) {
      showToastDialog(msg: "Camera failed");
    }
  }
}

// ─── Small Shared UI Widgets ─────────────────────────────────────────────────

class _MiniCountPill extends StatelessWidget {
  final int count;
  final String label;
  final Color bg;
  final Color fg;

  const _MiniCountPill({
    required this.count,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TText(
            count.toString(),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 1),
          TText(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: active ? _kPrimarySoft : ColorConstant.white,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: active ? ColorConstant.primary : _kBorderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? ColorConstant.primary : _kTextSecondary,
              ),
              const SizedBox(width: 6),
              TText(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active ? ColorConstant.primary : _kTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Initializer View ────────────────────────────────────────────────────────

class _InitializerView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FloorLevelChecklistController>();

    return Scaffold(
      backgroundColor: _kBgColor,
      appBar: const CustomAppBar(
        title: "Checklists",
        backColor: ColorConstant.white,
      ),
      body: Obx(() {
        final data = controller.initializerList
            .where((c) =>
                !controller.initializedChecklistIds.contains(c.id.toString()))
            .toList();

        if (data.isEmpty) {
          return const Center(
            child: TText(
              "No checklists found",
              style: TextStyle(color: _kTextSecondary, fontSize: 14),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final checklist = data[index];
            final itemCount = checklist.items?.length ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: ColorConstant.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _kBorderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: _kPrimarySoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.fact_check_outlined,
                      size: 20,
                      color: ColorConstant.primary,
                    ),
                  ),
                  title: TText(
                    checklist.name ?? "Checklist",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _kTextPrimary,
                    ),
                  ),
                  subtitle: TText(
                    "$itemCount ${itemCount == 1 ? 'item' : 'items'}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: _kTextSecondary,
                    ),
                  ),
                  children: [
                    if (checklist.status == "not_started")
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CustomMaterialButton(
                          onPressed: () {
                            controller
                                .initializeChecklist(checklist.id.toString());
                          },
                          title: "Initialize",
                        ),
                      ),
                    ...(checklist.items ?? []).asMap().entries.map((entry) {
                      final qIndex = entry.key;
                      final item = entry.value;
                      final status = (item.status ?? "").trim().toLowerCase();
                      final canInitiateQuestion =
                          status == "not_started" || status == "pending";
                      final sColors = _statusColorsFor(item.status);

                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _kSurfaceMuted,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _kBorderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TText(
                              "${qIndex + 1}. ${item.title ?? "Question"}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: _kTextPrimary,
                              ),
                            ),
                            if (item.description != null &&
                                item.description!.trim().isNotEmpty) ...[
                              const SizedBox(height: 5),
                              TText(
                                item.description!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: _kTextSecondary,
                                ),
                              ),
                            ],
                            if (item.options != null &&
                                item.options!.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: item.options!.map((opt) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorConstant.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: _kBorderColor),
                                    ),
                                    child: TText(
                                      opt.name ?? "",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: _kTextSecondary,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: sColors.bg,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: TText(
                                      _formatStatusLabel(item.status),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: sColors.fg,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                if (canInitiateQuestion) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CustomMaterialButton(
                                      onPressed: () {
                                        controller.initializeChecklistItem(
                                          checklistId: checklist.id.toString(),
                                          itemId: item.id.toString(),
                                        );
                                      },
                                      title: "Initiate",
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                    if (checklist.items == null || checklist.items!.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: TText(
                          "No questions available",
                          style: TextStyle(color: _kTextSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
