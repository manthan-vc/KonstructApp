// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'monitoring_milestone_screen.dart';
import 'monitoring_task_controller.dart';

class MonitoringTaskScreen extends StatelessWidget {
  final String projectName;
  final MilestoneItem milestone;
  final List<MilestoneItem> allMilestones;

  const MonitoringTaskScreen({
    super.key,
    required this.projectName,
    required this.milestone,
    required this.allMilestones,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      MonitoringTaskController(
        milestoneCode: milestone.code,
        milestoneName: milestone.name,
        taskCount: milestone.taskCount,
      ),
      tag: '${projectName}_${milestone.code}',
    );

    final selectedMs = milestone.code.obs;

    return Scaffold(
      backgroundColor: Colors.white,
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
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          Obx(() => _MsDropdown(
                milestones: allMilestones,
                selected: selectedMs.value,
                onChanged: (val) {
                  selectedMs.value = val;
                  final ms = allMilestones.firstWhere((m) => m.code == val);
                  Get.off(
                    () => MonitoringTaskScreen(
                      projectName: projectName,
                      milestone: ms,
                      allMilestones: allMilestones,
                    ),
                    transition: Transition.fadeIn,
                  );
                },
              )),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Milestone header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF5F6FA),
              border: Border(
                bottom: BorderSide(color: Color(0xFFEEEEEE)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${milestone.code}  ',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        TextSpan(
                          text: milestone.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFDDDDDD)),
                  ),
                  child: Obx(() => TText(
                        'Task : ${controller.tasks.length.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF555555),
                        ),
                      )),
                ),
              ],
            ),
          ),

          // Task list
          Expanded(
            child: Obx(() {
              if (controller.tasks.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              return ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: controller.tasks.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                itemBuilder: (context, index) {
                  return Obx(() => _TaskItem(
                        task: controller.tasks[index],
                        onToggle: () => controller.toggleTask(index),
                        onAttach: () => controller.pickAttachment(index),
                      ));
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MS Dropdown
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
// Individual Task Item
// ---------------------------------------------------------------------------

class _TaskItem extends StatelessWidget {
  final TaskState task;
  final VoidCallback onToggle;
  final VoidCallback onAttach;

  const _TaskItem({
    required this.task,
    required this.onToggle,
    required this.onAttach,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description + completion badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.isCompleted)
                const Padding(
                  padding: EdgeInsets.only(right: 8, top: 2),
                  child:
                      Icon(Icons.check_circle, color: Colors.green, size: 18),
                ),
              Expanded(
                child: TText(
                  task.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: task.isCompleted
                        ? const Color(0xFF888888)
                        : const Color(0xFF222222),
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Action row: START/STOP | Timer | Attachment
          Row(
            children: [
              // START / STOP button
              GestureDetector(
                onTap: task.isCompleted ? null : onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? const Color(0xFF4CAF50)
                        : task.isRunning
                            ? const Color(0xFFE53935)
                            : const Color(0xFFE8A020),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: TText(
                    task.isCompleted
                        ? 'DONE'
                        : task.isRunning
                            ? 'STOP'
                            : 'START',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Timer display
              Expanded(
                child: TText(
                  task.formattedTime,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: task.isRunning
                        ? const Color(0xFF1A1A1A)
                        : const Color(0xFFAAAAAA),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),

              // Attachment button / thumbnail
              GestureDetector(
                onTap: onAttach,
                child: task.attachmentPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(
                          File(task.attachmentPath!),
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          size: 22,
                          color: Color(0xFFAAAAAA),
                        ),
                      ),
              ),
            ],
          ),

          // Attachment thumbnail (larger preview below row if attached)
          if (task.attachmentPath != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(task.attachmentPath!),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
