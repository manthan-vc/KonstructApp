// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import '../../MIRForm/projects_model.dart';
import 'monitoring_detail_controller.dart';
import 'monitoring_milestone_screen.dart';

class MonitoringDetailScreen extends StatelessWidget {
  final String projectName;
  final List<Building> buildings;

  const MonitoringDetailScreen({
    super.key,
    required this.projectName,
    required this.buildings,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      MonitoringDetailController(
        projectName: projectName,
        buildings: buildings,
      ),
      tag: projectName,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        elevation: 0,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: TText(
            projectName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        actions: [
          if (buildings.isNotEmpty)
            Obx(() => _BuildingDropdown(
                  buildings: buildings,
                  selected: controller.selectedBuilding.value,
                  onChanged: controller.onBuildingChanged,
                )),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorConstant.primary,
              ColorConstant.primary.withOpacity(0.7),
              ColorConstant.white.withOpacity(0.9),
              ColorConstant.white,
            ],
            stops: const [0.0, 0.15, 0.3, 0.5],
          ),
        ),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: ColorConstant.primary),
            );
          }
          if (controller.levels.isEmpty) {
            return const Center(
              child: TText(
                'No floors found',
                style: TextStyle(color: Color(0xFF888888), fontSize: 15),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            itemCount: controller.levels.length,
            itemBuilder: (context, index) {
              return Obx(() => _FloorTile(
                    level: controller.levels[index],
                    index: index,
                    isExpanded: controller.expandedIndex.value == index,
                    stats: controller.statsForLevel(
                        controller.levels[index].id ?? index + 1),
                    onTap: () => controller.toggleExpanded(index),
                    projectName: projectName,
                  ));
            },
          );
        }),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Building dropdown
// ---------------------------------------------------------------------------

class _BuildingDropdown extends StatelessWidget {
  final List<Building> buildings;
  final Building? selected;
  final ValueChanged<Building> onChanged;

  const _BuildingDropdown({
    required this.buildings,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white54),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white24,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Building>(
          value: selected,
          isDense: true,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 18, color: Colors.white),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          items: buildings.map((b) {
            return DropdownMenuItem<Building>(
              value: b,
              child: TText(b.name,
                  style: const TextStyle(color: Color(0xFF333333))),
            );
          }).toList(),
          onChanged: (b) {
            if (b != null) onChanged(b);
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Floor tile — collapsed + expanded states
// ---------------------------------------------------------------------------

class _FloorTile extends StatelessWidget {
  final dynamic level;
  final int index;
  final bool isExpanded;
  final FloorStats stats;
  final VoidCallback onTap;
  final String projectName;

  const _FloorTile({
    required this.level,
    required this.index,
    required this.isExpanded,
    required this.stats,
    required this.onTap,
    required this.projectName,
  });

  int get _flatsCount => (level.flats as List?)?.length ?? 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(12),
          border: isExpanded
              ? Border.all(color: const Color(0xFFCCCCCC), width: 1)
              : null,
          boxShadow: isExpanded
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : [],
        ),
        child: isExpanded ? _expandedContent() : _collapsedContent(),
      ),
    );
  }

  // Collapsed: single row with name + MS badge
  Widget _collapsedContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TText(
            level.name ?? '--',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF333333),
            ),
          ),
          _MsBadge(count: _flatsCount),
        ],
      ),
    );
  }

  // Expanded: header + stats row
  Widget _expandedContent() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TText(
                level.name ?? '--',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              TextButton(
                onPressed: () {
                  Get.to(
                    () => MonitoringMilestoneScreen(
                      projectName: projectName,
                      floorName: level.name ?? '--',
                    ),
                    transition: Transition.cupertino,
                  );
                },
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const TText(
                  'Explore',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF555555),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          TText(
            'MS : ${_flatsCount.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 12),
          // Stats row
          Row(
            children: [
              Expanded(
                child: _YellowStatBox(
                  label: 'Delay',
                  child: TText(
                    '${stats.delayDays.toString().padLeft(2, '0')} D',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _YellowStatBox(
                  label: 'Pending',
                  child: _CircularPercent(percent: stats.pendingPercent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _YellowStatBox(
                  label: 'Next MillStone',
                  child: TText(
                    stats.nextMilestone,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable widgets
// ---------------------------------------------------------------------------

class _MsBadge extends StatelessWidget {
  final int count;
  const _MsBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: TText(
        'MS : ${count.toString().padLeft(2, '0')}',
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF555555),
        ),
      ),
    );
  }
}

class _YellowStatBox extends StatelessWidget {
  final String label;
  final Widget child;

  const _YellowStatBox({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        // color: const Color(0xFFE8A020),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFE8A020)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: 6),
          TText(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF333333),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CircularPercent extends StatelessWidget {
  final double percent;
  const _CircularPercent({required this.percent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 5,
              backgroundColor: const Color(0xFFD4920A),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF1A1A1A)),
            ),
          ),
          TText(
            '${(percent * 100).toInt()}%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }
}
