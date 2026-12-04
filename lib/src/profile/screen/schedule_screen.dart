import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../widget/custom_text_t.dart';
import '../controller/schedule_controller.dart';
import '../model/profile_model.dart';
import 'schedule_card.dart';

class MySchedulesScreen extends StatelessWidget {
  MySchedulesScreen({super.key});

  final controller = Get.find<ScheduleController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: const TText("My Schedules"),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: projectDropdown(controller),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.scheduleList.isEmpty) {
                return const Center(child: TText("No schedules found"));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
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
      return DropdownButtonFormField<Accesses>(
        value: controller.selectedProject.value,
        hint: const TText("Select Project"),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        items: controller.projectList.map((project) {
          return DropdownMenuItem(
            value: project,
            child: TText(project.projectName ?? ""),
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
