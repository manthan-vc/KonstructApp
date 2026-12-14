// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../widget/custom_text_t.dart';
import '../controller/schedule_controller.dart';
import '../model/profile_model.dart';
import 'schedule_card.dart';

class MySchedulesScreen extends StatelessWidget {
  MySchedulesScreen({super.key});

  final controller = Get.isRegistered<ScheduleController>()
      ? Get.find<ScheduleController>()
      : Get.put(ScheduleController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
        ),
        title: const TText(
          "My Schedules",
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: -0.2,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFE2E8F0)),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 2, bottom: 6),
                  child: TText(
                    'PROJECT',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                projectDropdown(controller),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                  ),
                );
              }
              if (controller.scheduleList.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color:
                                ColorConstant.primary.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.event_note_outlined,
                            size: 42,
                            color: ColorConstant.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const TText(
                          "No schedules found",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const TText(
                          "There are no pending schedules for the selected project.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                itemCount: controller.scheduleList.length,
                itemBuilder: (_, index) {
                  final item = controller.scheduleList[index];
                  return ScheduleCard(
                    title: item.projectId.toString(),
                    stage: item.stageId.toString(),
                    startDate: item.startDate.toString(),
                    endDate: item.endDate.toString(),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget projectDropdown(ScheduleController controller) {
    return Obx(() {
      final seenIds = <int?>{};
      final uniqueProjects = <Accesses>[];
      for (final p in controller.projectList) {
        if (seenIds.add(p.projectId)) {
          uniqueProjects.add(p);
        }
      }

      final selectedId = controller.selectedProject.value?.projectId;
      final matchedProject = selectedId == null
          ? null
          : uniqueProjects.firstWhereOrNull((p) => p.projectId == selectedId);

      return DropdownButtonFormField<Accesses>(
        value: matchedProject,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFF475569),
          size: 20,
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF0F172A),
        ),
        hint: const TText(
          "Select Project",
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          prefixIcon: const Icon(
            Icons.apartment_rounded,
            color: ColorConstant.primary,
            size: 19,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: ColorConstant.primary, width: 1.4),
          ),
        ),
        items: uniqueProjects.map((project) {
          return DropdownMenuItem(
            value: project,
            child: TText(
              project.projectName ?? "",
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.onProjectSelected(value);
          }
        },
      );
    });
  }
}
