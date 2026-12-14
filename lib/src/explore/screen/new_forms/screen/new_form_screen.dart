// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/function_constant.dart';
import 'package:konstruct/src/explore/screen/new_forms/controller/manual_checklist_controller.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/create_new_form_screen.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/new_form_question_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../../../widget/custom_text_t.dart';
import '../model/manual_checklist_model.dart';

class NewFormScreen extends StatelessWidget {
  const NewFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ManualChecklistController());

    return Scaffold(
      appBar: CustomAppBar(
        title: "Forms",
        action: [
          Obx(() => IconButton(
                onPressed: () => _openFilterSheet(context, controller),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.filter_alt),
                    if (controller.hasActiveFilters)
                      Positioned(
                        right: -1,
                        top: -1,
                        child: Container(
                          height: 10,
                          width: 10,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                  ],
                ),
              )),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.filteredManualList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                TText(
                  controller.allManualList.isEmpty
                      ? "No Checklist Available"
                      : "No matching forms found",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TText(
                  controller.allManualList.isEmpty
                      ? "Tap + to create a new form"
                      : "Try changing or clearing filters",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchManualChecklist();
          },
          child: Column(
            children: [
              Obx(() {
                if (!controller.hasActiveFilters) {
                  return const SizedBox.shrink();
                }

                return Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: Colors.grey.shade50,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (controller.selectedStatus.value != null)
                        _activeChip(
                          "Status: ${_formatStatus(controller.selectedStatus.value!)}",
                          () {
                            controller.selectedStatus.value = null;
                            controller.applyFilters();
                          },
                        ),
                      if (controller.selectedTowers.isNotEmpty)
                        ...controller.selectedTowers.map(
                          (t) => _activeChip(
                            "Tower: $t",
                            () {
                              controller.selectedTowers.remove(t);
                              controller.applyFilters();
                            },
                          ),
                        )
                      else if (controller.selectedTower.value != null)
                        _activeChip(
                          "Tower: ${controller.selectedTower.value}",
                          () {
                            controller.selectedTower.value = null;
                            controller.applyFilters();
                          },
                        ),
                      if (controller.selectedPhase.value != null)
                        _activeChip(
                          "Phase: ${controller.selectedPhase.value}",
                          () {
                            controller.selectedPhase.value = null;
                            controller.applyFilters();
                          },
                        ),
                      if (controller.selectedCategories.isNotEmpty)
                        ...controller.selectedCategories.map(
                          (c) => _activeChip(
                            "Checklist: ${_formatTemplateName(c)}",
                            () {
                              controller.selectedCategories.remove(c);
                              controller.applyFilters();
                            },
                          ),
                        )
                      else if (controller.selectedCategory.value != null)
                        _activeChip(
                          "Checklist: ${_formatTemplateName(controller.selectedCategory.value!)}",
                          () {
                            controller.selectedCategory.value = null;
                            controller.applyFilters();
                          },
                        ),
                      if (controller.selectedFromDate.value != null ||
                          controller.selectedToDate.value != null ||
                          controller.selectedDate.value != null)
                        _activeChip(
                          () {
                            final from = controller.selectedFromDate.value ??
                                controller.selectedDate.value;
                            final to = controller.selectedToDate.value ??
                                controller.selectedDate.value;
                            if (from != null && to != null && from == to) {
                              return "Date: $from";
                            } else if (from != null && to != null) {
                              return "Date: $from to $to";
                            } else if (from != null) {
                              return "From: $from";
                            } else {
                              return "To: $to";
                            }
                          }(),
                          () {
                            controller.selectedFromDate.value = null;
                            controller.selectedToDate.value = null;
                            controller.selectedDate.value = null;
                            controller.applyFilters();
                          },
                        ),
                      if (controller.selectedTime.value != null)
                        _activeChip(
                          "Time: ${controller.selectedTime.value}",
                          () {
                            controller.selectedTime.value = null;
                            controller.applyFilters();
                          },
                        ),
                    ],
                  ),
                );
              }),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: controller.filteredManualList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = controller.filteredManualList[index];
                    return ManualChecklistCard(
                      item: item,
                      controller: controller,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorConstant.primary,
        shape: const CircleBorder(),
        child: Icon(Icons.add, color: ColorConstant.white),
        onPressed: () async {
          final result = await Get.to(() => const CreateNewFormScreen(),
              transition: Transition.cupertino);
          if (result == true) {
            controller.fetchManualChecklist();
          }
        },
      ),
    );
  }

  void _openFilterSheet(
    BuildContext context,
    ManualChecklistController controller,
  ) {
    String searchQuery = '';
    bool isChecklistExpanded = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Obx(() {
              final activeCount = controller.activeFilterCount;
              final formCount = controller.filteredManualList.length;

              return Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.90,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Header (Pinned at top) ──────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 16, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF2FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              color: ColorConstant.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const TText(
                            "Filter Forms",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (activeCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: ColorConstant.primary,
                                shape: BoxShape.circle,
                              ),
                              child: TText(
                                "$activeCount",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          InkWell(
                            onTap: () => Get.back(),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(
                        height: 1, thickness: 1, color: Color(0xFFE2E8F0)),

                    // ── Scrollable Body ─────────────────────────────
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusSection(controller),
                            const SizedBox(height: 20),
                            _buildTowerSection(controller),
                            const SizedBox(height: 20),
                            _buildPhaseSection(controller),
                            const SizedBox(height: 20),
                            _buildChecklistSection(
                              controller: controller,
                              searchQuery: searchQuery,
                              onSearchChanged: (val) {
                                setSheetState(() {
                                  searchQuery = val;
                                });
                              },
                              isExpanded: isChecklistExpanded,
                              onToggleExpand: () {
                                setSheetState(() {
                                  isChecklistExpanded = !isChecklistExpanded;
                                });
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildDateTimeSection(context, controller),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),

                    // ── Pinned Bottom Bar ───────────────────────────
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        MediaQuery.of(context).viewInsets.bottom + 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                controller.clearFilters();
                                setSheetState(() {
                                  searchQuery = '';
                                  isChecklistExpanded = false;
                                });
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 48),
                                side:
                                    const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const TText(
                                "Clear all",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                controller.applyFilters();
                                Get.back();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorConstant.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(double.infinity, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: TText(
                                formCount > 0
                                    ? "Show $formCount Forms"
                                    : "Show Forms",
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );
  }

  // ─── Status Section ───────────────────────────
  Widget _buildStatusSection(ManualChecklistController controller) {
    final statusList = controller.statusOptions.isNotEmpty
        ? controller.statusOptions
        : ["completed", "in_progress"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            TText(
              "Status",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            TText(
              "Single select",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: ColorConstant.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: statusList.map((status) {
            final isSelected = controller.selectedStatus.value?.toLowerCase() ==
                status.toLowerCase();
            final isCompleted = status.toLowerCase() == "completed";
            final dotColor =
                isCompleted ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
            final label = isCompleted ? "Completed" : "In Progress";

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: status == statusList.last ? 0 : 8,
                  left: status == statusList.first ? 0 : 4,
                ),
                child: InkWell(
                  onTap: () {
                    controller.selectedStatus.value =
                        isSelected ? null : status;
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF0F5FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? ColorConstant.primary
                            : const Color(0xFFE2E8F0),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TText(
                            label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? ColorConstant.primary
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: ColorConstant.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── Tower Section ────────────────────────────
  Widget _buildTowerSection(ManualChecklistController controller) {
    final towers = controller.towerOptions;
    final allSelected =
        towers.isNotEmpty && controller.selectedTowers.length == towers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const TText(
                  "Tower",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                if (controller.selectedTowers.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF2FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TText(
                      "${controller.selectedTowers.length}",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (towers.isNotEmpty)
              GestureDetector(
                onTap: () {
                  if (allSelected) {
                    controller.selectedTowers.clear();
                    controller.selectedTower.value = null;
                  } else {
                    controller.selectedTowers.addAll(towers);
                    controller.selectedTower.value = null;
                  }
                },
                child: TText(
                  allSelected ? "Clear all" : "Select all",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (towers.isEmpty)
          const TText(
            "No Tower available",
            style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: towers.map((tower) {
              final isSelected = controller.selectedTowers.contains(tower) ||
                  controller.selectedTower.value == tower;
              return InkWell(
                onTap: () {
                  if (controller.selectedTowers.contains(tower)) {
                    controller.selectedTowers.remove(tower);
                  } else {
                    controller.selectedTowers.add(tower);
                  }
                  controller.selectedTower.value = null;
                },
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF0F5FF)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? ColorConstant.primary
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: TText(
                    tower,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? ColorConstant.primary
                          : const Color(0xFF334155),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  // ─── Phase Section ────────────────────────────
  Widget _buildPhaseSection(ManualChecklistController controller) {
    final phases = controller.phaseOptions.isNotEmpty
        ? controller.phaseOptions
        : ["Checklist", "HOTO"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText(
          "Phase",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: phases.map((phase) {
            final isSelected = controller.selectedPhase.value?.toLowerCase() ==
                phase.toLowerCase();
            final isChecklist = phase.toLowerCase().contains("check");

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: phase == phases.last ? 0 : 8,
                  left: phase == phases.first ? 0 : 4,
                ),
                child: InkWell(
                  onTap: () {
                    controller.selectedPhase.value = isSelected ? null : phase;
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF0F5FF)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? ColorConstant.primary
                            : const Color(0xFFE2E8F0),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isChecklist
                              ? Icons.assignment_outlined
                              : Icons.swap_horiz_rounded,
                          size: 18,
                          color: isSelected
                              ? ColorConstant.primary
                              : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TText(
                            phase,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected
                                  ? ColorConstant.primary
                                  : const Color(0xFF334155),
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: ColorConstant.primary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─── Checklist Section ────────────────────────
  Widget _buildChecklistSection({
    required ManualChecklistController controller,
    required String searchQuery,
    required ValueChanged<String> onSearchChanged,
    required bool isExpanded,
    required VoidCallback onToggleExpand,
  }) {
    final allChecklists = controller.categoryOptions;
    final filtered = searchQuery.trim().isEmpty
        ? allChecklists
        : allChecklists
            .where((c) =>
                c.toLowerCase().contains(searchQuery.trim().toLowerCase()))
            .toList();

    final displayList = (!isExpanded && filtered.length > 3)
        ? filtered.take(3).toList()
        : filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const TText(
                  "Checklist",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                if (controller.selectedCategories.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF2FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TText(
                      "${controller.selectedCategories.length}",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: ColorConstant.primary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (controller.selectedCategories.isNotEmpty ||
                controller.selectedCategory.value != null)
              GestureDetector(
                onTap: () {
                  controller.selectedCategories.clear();
                  controller.selectedCategory.value = null;
                },
                child: const TText(
                  "Reset",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        // Search bar
        Container(
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            onChanged: onSearchChanged,
            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
            decoration: InputDecoration(
              hintText: allChecklists.isNotEmpty
                  ? "Search ${allChecklists.length} checklists..."
                  : "Search checklists...",
              hintStyle: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF94A3B8),
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (displayList.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: TText(
              "No checklists match search",
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          )
        else
          ...displayList.map((item) {
            final isSelected = controller.selectedCategories.contains(item) ||
                controller.selectedCategory.value == item;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  if (controller.selectedCategories.contains(item)) {
                    controller.selectedCategories.remove(item);
                  } else {
                    controller.selectedCategories.add(item);
                  }
                  controller.selectedCategory.value = null;
                },
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF0F5FF)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? ColorConstant.primary
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 20,
                        color: isSelected
                            ? ColorConstant.primary
                            : const Color(0xFFCBD5E1),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TText(
                          _formatTemplateName(item),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? const Color(0xFF0F172A)
                                : const Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        if (filtered.length > 3)
          Center(
            child: TextButton.icon(
              onPressed: onToggleExpand,
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: ColorConstant.primary,
              ),
              label: TText(
                isExpanded
                    ? "Show less"
                    : "Show all ${filtered.length} checklists",
                style: const TextStyle(
                  color: ColorConstant.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ─── Date & Time Section ──────────────────────
  Widget _buildDateTimeSection(
    BuildContext context,
    ManualChecklistController controller,
  ) {
    final now = DateTime.now();
    final todayStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayStr =
        "${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}";
    final last7 = now.subtract(const Duration(days: 6));
    final last7Str =
        "${last7.year}-${last7.month.toString().padLeft(2, '0')}-${last7.day.toString().padLeft(2, '0')}";

    final currentFrom =
        controller.selectedFromDate.value ?? controller.selectedDate.value;
    final currentTo =
        controller.selectedToDate.value ?? controller.selectedDate.value;

    final isToday = currentFrom == todayStr && currentTo == todayStr;
    final isYesterday =
        currentFrom == yesterdayStr && currentTo == yesterdayStr;
    final isLast7 = currentFrom == last7Str && currentTo == todayStr;
    final isCustom = (currentFrom != null || currentTo != null) &&
        !isToday &&
        !isYesterday &&
        !isLast7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TText(
          "Date & Time",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        // Quick Date Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _quickPill(
                label: "Today",
                isSelected: isToday,
                onTap: () {
                  if (isToday) {
                    controller.selectedFromDate.value = null;
                    controller.selectedToDate.value = null;
                    controller.selectedDate.value = null;
                  } else {
                    controller.selectedFromDate.value = todayStr;
                    controller.selectedToDate.value = todayStr;
                    controller.selectedDate.value = todayStr;
                  }
                },
              ),
              const SizedBox(width: 8),
              _quickPill(
                label: "Yesterday",
                isSelected: isYesterday,
                onTap: () {
                  if (isYesterday) {
                    controller.selectedFromDate.value = null;
                    controller.selectedToDate.value = null;
                    controller.selectedDate.value = null;
                  } else {
                    controller.selectedFromDate.value = yesterdayStr;
                    controller.selectedToDate.value = yesterdayStr;
                    controller.selectedDate.value = yesterdayStr;
                  }
                },
              ),
              const SizedBox(width: 8),
              _quickPill(
                label: "Last 7 Days",
                isSelected: isLast7,
                onTap: () {
                  if (isLast7) {
                    controller.selectedFromDate.value = null;
                    controller.selectedToDate.value = null;
                    controller.selectedDate.value = null;
                  } else {
                    controller.selectedFromDate.value = last7Str;
                    controller.selectedToDate.value = todayStr;
                    controller.selectedDate.value = null;
                  }
                },
              ),
              const SizedBox(width: 8),
              _quickPill(
                label: "Custom",
                isSelected: isCustom,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    final formatted =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                    controller.selectedFromDate.value = formatted;
                    controller.selectedToDate.value = formatted;
                    controller.selectedDate.value = formatted;
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // From Date / To Date Cards
        Row(
          children: [
            Expanded(
              child: _dateCard(
                label: "From Date",
                value: controller.selectedFromDate.value,
                onTap: () async {
                  final initial = _parseDateOrDefault(
                      controller.selectedFromDate.value, now);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    final formatted =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                    controller.selectedFromDate.value = formatted;
                    if (controller.selectedToDate.value == formatted) {
                      controller.selectedDate.value = formatted;
                    } else {
                      controller.selectedDate.value = null;
                    }
                  }
                },
                onClear: controller.selectedFromDate.value != null
                    ? () {
                        controller.selectedFromDate.value = null;
                        controller.selectedDate.value = null;
                      }
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _dateCard(
                label: "To Date",
                value: controller.selectedToDate.value,
                onTap: () async {
                  final initial =
                      _parseDateOrDefault(controller.selectedToDate.value, now);
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (picked != null) {
                    final formatted =
                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                    controller.selectedToDate.value = formatted;
                    if (controller.selectedFromDate.value == formatted) {
                      controller.selectedDate.value = formatted;
                    } else {
                      controller.selectedDate.value = null;
                    }
                  }
                },
                onClear: controller.selectedToDate.value != null
                    ? () {
                        controller.selectedToDate.value = null;
                        controller.selectedDate.value = null;
                      }
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Time / Shift Card
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 15,
                        color: Color(0xFF64748B),
                      ),
                      SizedBox(width: 6),
                      TText(
                        "Time / Shift",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => _pickTime(context, controller),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: controller.selectedTime.value != null
                            ? const Color(0xFFEBF2FF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: controller.selectedTime.value != null
                              ? ColorConstant.primary
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TText(
                            controller.selectedTime.value != null
                                ? _formatTimeDisplay(
                                    controller.selectedTime.value!)
                                : "Select Time",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: controller.selectedTime.value != null
                                  ? ColorConstant.primary
                                  : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: controller.selectedTime.value != null
                                ? ColorConstant.primary
                                : const Color(0xFF64748B),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Option pills: Morning and Evening removed as requested! Only All Day & Custom Time
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        controller.selectedTime.value = null;
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: controller.selectedTime.value == null
                              ? const Color(0xFFF0F5FF)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: controller.selectedTime.value == null
                                ? ColorConstant.primary
                                : const Color(0xFFE2E8F0),
                            width:
                                controller.selectedTime.value == null ? 1.5 : 1,
                          ),
                        ),
                        child: TText(
                          "All Day",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: controller.selectedTime.value == null
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: controller.selectedTime.value == null
                                ? ColorConstant.primary
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickTime(context, controller),
                      borderRadius: BorderRadius.circular(8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: controller.selectedTime.value != null
                              ? ColorConstant.primary
                              : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: controller.selectedTime.value != null
                                ? ColorConstant.primary
                                : const Color(0xFFE2E8F0),
                            width:
                                controller.selectedTime.value != null ? 1.5 : 1,
                          ),
                        ),
                        child: TText(
                          "Custom Time",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: controller.selectedTime.value != null
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: controller.selectedTime.value != null
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _quickPill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F5FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? ColorConstant.primary : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: TText(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? ColorConstant.primary : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  static Widget _dateCard({
    required String label,
    required String? value,
    required VoidCallback onTap,
    required VoidCallback? onClear,
  }) {
    final hasValue = value != null && value.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: hasValue ? const Color(0xFFF0F5FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? ColorConstant.primary : const Color(0xFFE2E8F0),
            width: hasValue ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TText(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color:
                    hasValue ? ColorConstant.primary : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: hasValue
                      ? ColorConstant.primary
                      : const Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: TText(
                    hasValue ? _formatDateDisplay(value) : "Select Date",
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: hasValue
                          ? const Color(0xFF0F172A)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                if (hasValue && onClear != null)
                  GestureDetector(
                    onTap: onClear,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE2E8F0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickTime(
    BuildContext context,
    ManualChecklistController controller,
  ) async {
    TimeOfDay initial = TimeOfDay.now();
    if (controller.selectedTime.value != null) {
      try {
        final parts = controller.selectedTime.value!.split(':');
        if (parts.length >= 2) {
          initial = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      } catch (_) {}
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      final formatted =
          "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      controller.selectedTime.value = formatted;
    }
  }

  static DateTime _parseDateOrDefault(String? dateStr, DateTime def) {
    if (dateStr == null || dateStr.isEmpty) return def;
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return def;
    }
  }

  static String _formatDateDisplay(String yyyyMmDd) {
    try {
      final dt = DateTime.parse(yyyyMmDd);
      return "${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}/${dt.year}";
    } catch (_) {
      return yyyyMmDd;
    }
  }

  static String _formatTimeDisplay(String hhMm) {
    try {
      final parts = hhMm.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final period = hour >= 12 ? "PM" : "AM";
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
        return "${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period";
      }
    } catch (_) {}
    return hhMm;
  }

  static String _formatTemplateName(String name) {
    final words = name.split(RegExp(r'[\s_]+'));
    return words.map((w) {
      if (w.isEmpty) return "";
      if (w.toUpperCase() == "AAC" ||
          w.toUpperCase() == "HOTO" ||
          w.toUpperCase() == "BB" ||
          w.toUpperCase() == "MS" ||
          w.toUpperCase() == "GI") {
        return w.toUpperCase();
      }
      return "${w[0].toUpperCase()}${w.substring(1).toLowerCase()}";
    }).join(" ");
  }

  static String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case "completed":
        return "Completed";
      case "in_progress":
        return "In Progress";
      default:
        return status
            .split("_")
            .map((w) => w.isEmpty
                ? ""
                : "${w[0].toUpperCase()}${w.substring(1).toLowerCase()}")
            .join(" ");
    }
  }

  static Widget _activeChip(String label, VoidCallback onTap) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TText(label, style: TextStyle(color: ColorConstant.primary)),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onTap,
            child: Icon(Icons.close, size: 16, color: ColorConstant.primary),
          ),
        ],
      ),
    );
  }
}

class ManualChecklistCard extends StatelessWidget {
  final ManualChecklistModel item;
  final ManualChecklistController controller;

  const ManualChecklistCard(
      {super.key, required this.item, required this.controller});

  @override
  Widget build(BuildContext context) {
    final total = item.totalQuestions ?? 0;
    final completed = item.completedQuestions ?? 0;
    final pending = item.pendingQuestions ?? 0;
    final progress = total > 0 ? completed / total : 0.0;

    final statusColor = _getStatusColor(item.status);
    final formattedDate = FunctionConstant.formatDateTime(item.createdAt);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Get.to(() => NewFormQuestionScreen(id: item.id.toString()));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// top row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    color: ColorConstant.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TText(
                        () {
                          final titleParts = [
                            if (item.towerName != null &&
                                item.towerName!.trim().isNotEmpty)
                              item.towerName!.trim(),
                            if (item.floorName != null &&
                                item.floorName!.trim().isNotEmpty)
                              item.floorName!.trim(),
                            if (item.locationText != null &&
                                item.locationText!.trim().isNotEmpty)
                              item.locationText!.trim(),
                          ];
                          if (titleParts.isNotEmpty) {
                            return titleParts.join(" - ");
                          }
                          return item.templateName?.trim().isNotEmpty == true
                              ? item.templateName!.trim()
                              : "Form #${item.id ?? ''}";
                        }(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      if (item.templateName != null &&
                          item.templateName!.trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.templateName!.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            /// Project and Phase badges
            () {
              final projectName = item.projectName?.trim();
              final phaseName = item.phaseName?.trim();
              final hasProject = projectName != null && projectName.isNotEmpty;
              final hasPhase = phaseName != null && phaseName.isNotEmpty;

              if (!hasProject && !hasPhase) {
                return const SizedBox(height: 8);
              }

              return Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (hasProject)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xffF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xffCBD5E1),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.business_outlined,
                              size: 13,
                              color: Color(0xff475569),
                            ),
                            const SizedBox(width: 5),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                projectName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff1E293B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (hasPhase)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xffEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xffBFDBFE),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.layers_outlined,
                              size: 13,
                              color: Color(0xff2563EB),
                            ),
                            const SizedBox(width: 5),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 140),
                              child: Text(
                                phaseName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff1D4ED8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }(),

            const SizedBox(height: 6),

            Row(
              children: [
                Expanded(
                  child: Text(
                    "Created: $formattedDate",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    item.status ?? "N/A",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            /// progress
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Progress",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "$completed / $total completed",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
              ),
            ),

            const SizedBox(height: 16),

            /// stats row
            Row(
              children: [
                Expanded(
                  child: _buildStatBox(
                    title: "Total",
                    value: total.toString(),
                    icon: Icons.list_alt_outlined,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatBox(
                    title: "Done",
                    value: completed.toString(),
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatBox(
                    title: "Pending",
                    value: pending.toString(),
                    icon: Icons.pending_actions_outlined,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Obx(() {
              final loading = controller.isPDFView[item.id.toString()] ?? false;

              return SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: loading
                      ? null
                      : () =>
                          controller.viewFormReport(formID: item.id.toString()),
                  icon: loading
                      ? SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorConstant.primary,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(loading ? "Opening Report..." : "View Report"),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor:
                        ColorConstant.primary.withValues(alpha: 0.08),
                    foregroundColor: ColorConstant.primary,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: BorderSide(
                      color: ColorConstant.primary.withValues(alpha: 0.18),
                    ),
                  ),
                ),
              );
            })
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
      case 'in progress':
        return Colors.orange;
      case 'pending':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }
}
