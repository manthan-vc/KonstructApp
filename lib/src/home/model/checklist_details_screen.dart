import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        title: const TText(
          "Checklist Details",
          style: TextStyle(
            color: ColorConstant.white,
            fontFamily: "Inter",
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ColorConstant.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Top Filters Section
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [ColorConstant.primary, Colors.white],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  // Project and Role Dropdowns Row
                  Row(
                    children: [
                      // Project Dropdown
                      Expanded(
                        child: _buildDropdown(
                          label: "Project",
                          child: Obx(() => DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: controller.selectedProject.value?.projectId.toString(),
                              hint: const TText(
                                "Select Project",
                                style: TextStyle(color: Colors.white70),
                              ),
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                              dropdownColor: ColorConstant.primary,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: "Inter",
                              ),
                              items: controller.accessList.map((project) {
                                return DropdownMenuItem(
                                  value: project.projectId.toString(),
                                  child: TText(
                                    project.projectName ?? "",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  final project = controller.accessList.firstWhere(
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
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12.0,
                            horizontal: 15.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(32.0),
                            border: Border.all(color: Colors.white),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Obx(() => TText(
                                  controller.role.value.isNotEmpty
                                      ? controller.role.value.toUpperCase()
                                      : "Role",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontFamily: "Inter",
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                )),
                              ),
                              const Icon(Icons.person, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Summary Boxes Section
          Obx(() {
            if (controller.checklistDetails.value?.summary == null) {
              return const SizedBox.shrink();
            }
            return _buildSummaryBoxes(controller);
          }),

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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      TText(
                        controller.errorMessage.value,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.refreshData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstant.primary,
                        ),
                        child: const TText('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (controller.checklistDetails.value == null ||
                  controller.checklistDetails.value!.tree == null ||
                  controller.checklistDetails.value!.tree!.isEmpty) {
                return const Center(
                  child: TText('No data available'),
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
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _buildSummaryBox(
              label: "Total",
              count: summary.totalUnits ?? 0,
              color: const Color(0xFF607D8B),
              statusCode: "",
              controller: controller,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryBox(
              label: "Pending",
              count: summary.pendingUnits ?? 0,
              color: const Color(0xFF2196F3),
              statusCode: "P",
              controller: controller,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryBox(
              label: "WIP",
              count: summary.wipUnits ?? 0,
              color: const Color(0xFFFFA726),
              statusCode: "WIP",
              controller: controller,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryBox(
              label: "Done",
              count: summary.doneUnits ?? 0,
              color: const Color(0xFF66BB6A),
              statusCode: "WD",
              controller: controller,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildSummaryBox(
              label: "N/A",
              count: summary.naUnits ?? 0,
              color: const Color(0xFF9E9E9E),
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
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color,
              width: isSelected ? 2.5 : 1.5,
            ),
            boxShadow: isSelected
                ? [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ]
                : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TText(
                count.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : color,
                  fontFamily: "Inter",
                ),
              ),
              const SizedBox(height: 4),
              TText(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.black87,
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
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 15.0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(32.0),
        border: Border.all(color: Colors.white),
      ),
      child: child,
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
            width: 130,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Colors.grey[300]!, width: 1),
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
              color: Colors.grey[50],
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.apartment,
                size: 80,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              TText(
                'Select a floor to view units',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontFamily: "Inter",
                ),
              ),
            ],
          ),
        );
      }

      final units = controller.getFilteredUnits(selectedFloor);
      if (units.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work_outlined,
                size: 80,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              TText(
                'No units found',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  fontFamily: "Inter",
                ),
              ),
            ],
          ),
        );
      }

      return _buildUnitsGrid(units, controller);
    });
  }

  // Units grid - 3 columns
  Widget _buildUnitsGrid(List<Unit> units, ChecklistDetailsController controller) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.65,
      ),
      itemCount: units.length,
      itemBuilder: (context, index) {
        final unit = units[index];
        return _buildUnitCard(unit, controller);
      },
    );
  }

  // Tower section with expandable floors
  Widget _buildTowerSection(Tower tower, ChecklistDetailsController controller) {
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: ColorConstant.primary.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TText(
                      tower.tower ?? 'Tower',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.primary,
                        fontFamily: "Inter",
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                    color: ColorConstant.primary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
          // Floors List (expandable)
          if (isExpanded)
            ...?tower.floors?.map((floor) => _buildFloorItem(floor, tower, controller)),
        ],
      );
    });
  }

  // Individual floor item
  Widget _buildFloorItem(Floor floor, Tower tower, ChecklistDetailsController controller) {
    return Obx(() {
      final isSelected = controller.selectedFloor.value?.floorId == floor.floorId;
      final unitCount = floor.units?.length ?? 0;
      return InkWell(
        onTap: () {
          controller.selectFloor(floor, tower);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? ColorConstant.primary.withOpacity(0.15) : Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey[200]!, width: 1),
              left: BorderSide(
                color: isSelected ? ColorConstant.primary : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TText(
                  floor.floor ?? 'Floor',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? ColorConstant.primary : Colors.black87,
                    fontFamily: "Inter",
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: ColorConstant.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TText(
                  '$unitCount',
                  style: const TextStyle(
                    fontSize: 11,
                    color: ColorConstant.primary,
                    fontWeight: FontWeight.bold,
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

    return GestureDetector(
      onTap: () {
        // Navigate to unit details
        Get.to(() => CheckListScreen(
          projectId: controller.projectId.value,
          flatID: unit.unitId.toString(),
        ));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.12),
              spreadRadius: 0.5,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Status Badge at top
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: TText(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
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
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontFamily: "Inter",
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (unit.stageName != null && unit.stageName!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TText(
                    unit.stageName!,
                    style: TextStyle(
                      fontSize: 6,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[700],
                      fontFamily: "Inter",
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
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
