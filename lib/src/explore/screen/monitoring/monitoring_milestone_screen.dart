// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'monitoring_task_screen.dart';

class MilestoneItem {
  final String code;
  final String name;
  final int taskCount;

  const MilestoneItem({
    required this.code,
    required this.name,
    required this.taskCount,
  });
}

class MonitoringMilestoneScreen extends StatefulWidget {
  final String projectName;
  final String floorName;

  const MonitoringMilestoneScreen({
    super.key,
    required this.projectName,
    required this.floorName,
  });

  @override
  State<MonitoringMilestoneScreen> createState() =>
      _MonitoringMilestoneScreenState();
}

class _MonitoringMilestoneScreenState extends State<MonitoringMilestoneScreen> {
  // Static milestones — replace values with API data later
  static const List<MilestoneItem> _milestones = [
    MilestoneItem(code: 'MS:01', name: 'Line out of building', taskCount: 15),
    MilestoneItem(code: 'MS:02', name: 'Footing', taskCount: 8),
    MilestoneItem(
        code: 'MS:03', name: 'Slab or beam reinforcement', taskCount: 10),
    MilestoneItem(
        code: 'MS:04',
        name: 'Beam and shuttering and concreting',
        taskCount: 12),
    MilestoneItem(code: 'MS:05', name: 'Column casting', taskCount: 9),
    MilestoneItem(code: 'MS:06', name: 'Brick work', taskCount: 14),
    MilestoneItem(code: 'MS:07', name: 'Plumbing rough-in', taskCount: 7),
    MilestoneItem(code: 'MS:08', name: 'Electrical rough-in', taskCount: 11),
    MilestoneItem(code: 'MS:09', name: 'Plastering', taskCount: 6),
    MilestoneItem(code: 'MS:10', name: 'Flooring & tiling', taskCount: 13),
  ];

  late String _selectedMs;

  @override
  void initState() {
    super.initState();
    _selectedMs = _milestones.first.code;
  }

  @override
  Widget build(BuildContext context) {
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
            widget.projectName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          _MsDropdown(
            milestones: _milestones,
            selected: _selectedMs,
            onChanged: (val) => setState(() => _selectedMs = val),
          ),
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
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          itemCount: _milestones.length,
          itemBuilder: (context, index) => _MilestoneTile(
            item: _milestones[index],
            projectName: widget.projectName,
            allMilestones: _milestones,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MS Dropdown in AppBar
// ---------------------------------------------------------------------------

class _MsDropdown extends StatelessWidget {
  final List<MilestoneItem> milestones;
  final String selected;
  final ValueChanged<String> onChanged;

  const _MsDropdown({
    required this.milestones,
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
        child: DropdownButton<String>(
          value: selected,
          isDense: true,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 18, color: Colors.white),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          items: milestones.map((m) {
            return DropdownMenuItem<String>(
              value: m.code,
              child: TText(
                m.code,
                style: const TextStyle(
                  color: Color(0xFF333333),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Milestone list tile
// ---------------------------------------------------------------------------

class _MilestoneTile extends StatelessWidget {
  final MilestoneItem item;
  final String projectName;
  final List<MilestoneItem> allMilestones;

  const _MilestoneTile({
    required this.item,
    required this.projectName,
    required this.allMilestones,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(
        () => MonitoringTaskScreen(
          projectName: projectName,
          milestone: item,
          allMilestones: allMilestones,
        ),
        transition: Transition.cupertino,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            TText(
              item.code,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF555555),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TText(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF333333),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: TText(
                'Task : ${item.taskCount.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF555555),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
