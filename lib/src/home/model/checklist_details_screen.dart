// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/screen/check_list_screen.dart';
import '../../../widget/custom_text_t.dart';
import 'checklist_details_controller.dart';
import 'checklist_details_model.dart';

class ChecklistDetailsScreen extends StatelessWidget {
  const ChecklistDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChecklistDetailsController());
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 0,
        title: const TText(
          "Checklist Details",
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontFamily: "Inter",
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Get.back(),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: Column(
        children: [
          // Top Filters & Summary Section
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Row(
                    children: [
                      // Project Dropdown
                      Expanded(
                        flex: 3,
                        child: _buildDropdown(
                          label: "Project",
                          child: Obx(() => DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  isDense: true,
                                  value: controller
                                      .selectedProject.value?.projectId
                                      .toString(),
                                  hint: const TText(
                                    "Select Project",
                                    style: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF475569),
                                    size: 20,
                                  ),
                                  dropdownColor: Colors.white,
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: "Inter",
                                  ),
                                  items: controller.accessList.map((project) {
                                    return DropdownMenuItem(
                                      value: project.projectId.toString(),
                                      child: TText(
                                        project.projectName ?? "",
                                        style: const TextStyle(
                                          color: Color(0xFF0F172A),
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      final project =
                                          controller.accessList.firstWhere(
                                        (p) => p.projectId.toString() == value,
                                      );
                                      controller.updateSelectedProject(project);
                                    }
                                  },
                                ),
                              )),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Role Display
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color:
                                ColorConstant.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  ColorConstant.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.badge_outlined,
                                color: ColorConstant.primary,
                                size: 17,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Obx(() => TText(
                                      controller.role.value.isNotEmpty
                                          ? controller.role.value.toUpperCase()
                                          : "Role",
                                      style: const TextStyle(
                                        color: ColorConstant.primary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: "Inter",
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Summary Boxes Section
                Obx(() {
                  if (controller.checklistDetails.value?.summary == null) {
                    return const SizedBox(height: 6);
                  }
                  return _buildSummaryBoxes(controller);
                }),
              ],
            ),
          ),

          // Main Content - Split View
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                  ),
                );
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.error_outline_rounded,
                            size: 44,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TText(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: controller.refreshData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstant.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const TText('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (controller.checklistDetails.value == null ||
                  controller.checklistDetails.value!.tree == null ||
                  controller.checklistDetails.value!.tree!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.inbox_outlined,
                          size: 40,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const TText(
                        'No data available',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return _buildSplitView(controller);
            }),
          ),
        ],
      ),
    );
  }

  // Summary Boxes Widget
  Widget _buildSummaryBoxes(ChecklistDetailsController controller) {
    final summary = controller.checklistDetails.value!.summary!;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryBox(
              label: "Total",
              count: summary.totalUnits ?? 0,
              color: const Color(0xFF475569),
              statusCode: "",
              controller: controller,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _buildSummaryBox(
              label: "Pending",
              count: summary.pendingUnits ?? 0,
              color: const Color(0xFF2563EB),
              statusCode: "P",
              controller: controller,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _buildSummaryBox(
              label: "WIP",
              count: summary.wipUnits ?? 0,
              color: const Color(0xFFEA580C),
              statusCode: "WIP",
              controller: controller,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _buildSummaryBox(
              label: "Done",
              count: summary.doneUnits ?? 0,
              color: const Color(0xFF16A34A),
              statusCode: "WD",
              controller: controller,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _buildSummaryBox(
              label: "N/A",
              count: summary.naUnits ?? 0,
              color: const Color(0xFF64748B),
              statusCode: "NA",
              controller: controller,
            ),
          ),
        ],
      ),
    );
  }

  // Individual Summary Box
  Widget _buildSummaryBox({
    required String label,
    required int count,
    required Color color,
    required String statusCode,
    required ChecklistDetailsController controller,
  }) {
    return Obx(() {
      final isSelected = controller.selectedStatus.value == statusCode;

      return GestureDetector(
        onTap: () {
          controller.updateStatus(statusCode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha: 0.25),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.26),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TText(
                count.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : color,
                  fontFamily: "Inter",
                ),
              ),
              const SizedBox(height: 3),
              TText(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.95)
                      : const Color(0xFF334155),
                  fontFamily: "Inter",
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    });
  }

  // Dropdown wrapper widget
  Widget _buildDropdown({required String label, required Widget child}) {
    return Container(
      height: 44,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.apartment_rounded,
            color: ColorConstant.primary,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(child: child),
        ],
      ),
    );
  }

  // Split view with towers/floors on left and units on right
  Widget _buildSplitView(ChecklistDetailsController controller) {
    return Obx(() {
      final filteredTowers = controller.getFilteredTowers();
      return Row(
        children: [
          // Left Side - Towers and Floors
          Container(
            width: 138,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Color(0xFFE2E8F0), width: 1),
              ),
            ),
            child: filteredTowers.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TText(
                        'No towers available for selected status',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontFamily: "Inter",
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 20),
                    itemCount: filteredTowers.length,
                    itemBuilder: (context, towerIndex) {
                      final tower = filteredTowers[towerIndex];
                      return _buildTowerSection(tower, controller);
                    },
                  ),
          ),
          // Right Side - Units Display
          Expanded(
            child: Container(
              color: const Color(0xFFF5F7FB),
              child: _buildUnitsContent(controller),
            ),
          ),
        ],
      );
    });
  }

  // Units content area
  Widget _buildUnitsContent(ChecklistDetailsController controller) {
    return Obx(() {
      final selectedFloor = controller.selectedFloor.value;
      if (selectedFloor == null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.apartment_rounded,
                    size: 46,
                    color: ColorConstant.primary.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),
                const TText(
                  'Select a floor to view units',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                    fontFamily: "Inter",
                  ),
                ),
              ],
            ),
          ),
        );
      }

      final units = controller.getFilteredUnits(selectedFloor);
      if (units.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home_work_outlined,
                    size: 42,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 14),
                const TText(
                  'No units found',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                    fontFamily: "Inter",
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return _buildUnitsGrid(units, controller);
    });
  }

  // Units grid - 3 columns
  Widget _buildUnitsGrid(
      List<Unit> units, ChecklistDetailsController controller) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.68,
      ),
      itemCount: units.length,
      itemBuilder: (context, index) {
        final unit = units[index];
        return _buildUnitCard(unit, controller);
      },
    );
  }

  // Tower section with expandable floors
  Widget _buildTowerSection(
      Tower tower, ChecklistDetailsController controller) {
    return Obx(() {
      final isExpanded = controller.expandedTowerId.value == tower.towerId;
      return Column(
        children: [
          // Tower Header
          InkWell(
            onTap: () {
              controller.toggleTower(tower.towerId);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                color: isExpanded
                    ? ColorConstant.primary.withValues(alpha: 0.1)
                    : const Color(0xFFF8FAFC),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.domain_rounded,
                    size: 15,
                    color: isExpanded
                        ? ColorConstant.primary
                        : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TText(
                      tower.tower ?? 'Tower',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isExpanded
                            ? ColorConstant.primary
                            : const Color(0xFF1E293B),
                        fontFamily: "Inter",
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    color: isExpanded
                        ? ColorConstant.primary
                        : const Color(0xFF64748B),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          // Floors List (expandable)
          if (isExpanded)
            ...?tower.floors
                ?.map((floor) => _buildFloorItem(floor, tower, controller)),
        ],
      );
    });
  }

  // Individual floor item
  Widget _buildFloorItem(
      Floor floor, Tower tower, ChecklistDetailsController controller) {
    return Obx(() {
      final isSelected =
          controller.selectedFloor.value?.floorId == floor.floorId;
      final unitCount = floor.units?.length ?? 0;
      return InkWell(
        onTap: () {
          controller.selectFloor(floor, tower);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? ColorConstant.primary.withValues(alpha: 0.09)
                : Colors.white,
            border: Border(
              bottom: const BorderSide(color: Color(0xFFF1F5F9), width: 1),
              left: BorderSide(
                color: isSelected ? ColorConstant.primary : Colors.transparent,
                width: 3.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TText(
                  floor.floor ?? 'Floor',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? ColorConstant.primary
                        : const Color(0xFF334155),
                    fontFamily: "Inter",
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ColorConstant.primary
                      : ColorConstant.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TText(
                  '$unitCount',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: isSelected ? Colors.white : ColorConstant.primary,
                    fontWeight: FontWeight.w700,
                    fontFamily: "Inter",
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Unit card with proper layout
  Widget _buildUnitCard(Unit unit, ChecklistDetailsController controller) {
    final statusColor = controller.getStatusColor(unit.status);
    final statusText = _getStatusShortForm(unit.status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          // Navigate to unit details
          Get.to(() => CheckListScreen(
                projectId: controller.projectId.value,
                flatID: unit.unitId.toString(),
              ));
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: statusColor.withValues(alpha: 0.35),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Status Badge at top
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: TText(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      fontFamily: "Inter",
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Unit Number - Main focus
                TText(
                  unit.unitNo ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    fontFamily: "Inter",
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (unit.stageName != null && unit.stageName!.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TText(
                      unit.stageName!,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                        fontFamily: "Inter",
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to get status short form
  String _getStatusShortForm(String? status) {
    switch (status?.toUpperCase()) {
      case 'P':
        return 'P';
      case 'PENDING':
        return 'P';
      case 'WIP':
        return 'WIP';
      case 'WD':
        return 'WD';
      case 'DONE':
        return 'WD';
      case 'NA':
        return 'NA';
      default:
        return status?.toUpperCase() ?? 'NA';
    }
  }
}
