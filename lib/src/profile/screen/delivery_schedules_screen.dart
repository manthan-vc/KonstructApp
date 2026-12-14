// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/checklist/screen/check_list_screen.dart';
import 'package:konstruct/src/profile/controller/delivery_schedules_controller.dart';
import 'package:konstruct/src/profile/model/delivery_schedule_model.dart';
import '../../../widget/custom_text_t.dart';

class DeliverySchedulesScreen extends StatelessWidget {
  const DeliverySchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DeliverySchedulesController());
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const TText(
          'Delivery Schedules',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: controller.refreshData,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.schedules.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
            ),
          );
        }

        final List<Map<String, dynamic>> flatScheduleItems = [];
        for (final schedule in controller.schedules) {
          if (schedule.mappings.isNotEmpty) {
            for (final mapping in schedule.mappings) {
              if (mapping.mapping.targets.isNotEmpty) {
                for (final target in mapping.mapping.targets) {
                  flatScheduleItems.add({
                    'schedule': schedule,
                    'mapping': mapping,
                    'target': target,
                  });
                }
              } else {
                flatScheduleItems.add({
                  'schedule': schedule,
                  'mapping': mapping,
                  'target': null,
                });
              }
            }
          } else {
            flatScheduleItems.add({
              'schedule': schedule,
              'mapping': null,
              'target': null,
            });
          }
        }

        if (flatScheduleItems.isEmpty && !controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.schedule,
                    size: 48,
                    color: ColorConstant.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const TText(
                  'No schedules found.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ColorConstant.primary,
                ColorConstant.white,
              ],
              stops: [0.0, 0.3],
            ),
          ),
          child: RefreshIndicator(
            onRefresh: controller.refreshData,
            color: ColorConstant.primary,
            child: ListView.builder(
              controller: controller.scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: flatScheduleItems.length +
                  (controller.hasMoreData.value ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == flatScheduleItems.length) {
                  return Obx(() => controller.isLoadingMore.value
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation(ColorConstant.primary),
                          ),
                        )
                      : const SizedBox.shrink());
                }
                final item = flatScheduleItems[index];
                final schedule = item['schedule'] as Schedule;
                final mapping = item['mapping'] as Mapping?;
                final target = item['target'] as Target?;
                return buildScheduleCard(controller, schedule, mapping, target);
              },
            ),
          ),
        );
      }),
    );
  }

  Widget buildScheduleCard(
    DeliverySchedulesController controller,
    Schedule schedule,
    Mapping? mapping,
    Target? target,
  ) {
    final remainingDays = controller.calculateRemainingDays(schedule.endDate);
    final batchName = mapping?.mapping.meta.batch;
    String titleText = batchName ?? 'No batch assigned';
    if (target != null) {
      titleText = '$titleText > ${target.flatNo}/${target.flatType}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TText(
                    schedule.purposeName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: ColorConstant.primary,
                    ),
                  ),
                ),
                if (schedule.assignees.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.people,
                          size: 12,
                          color: ColorConstant.primary,
                        ),
                        const SizedBox(width: 4),
                        TText(
                          '${schedule.assignees.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: ColorConstant.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TText(
              titleText,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: ColorConstant.black,
              ),
            ),
            const SizedBox(height: 8),
            infoRow(Icons.business,
                '${schedule.phaseName} - ${schedule.stageName}'),
            const SizedBox(height: 6),
            infoRow(Icons.calendar_today,
                '${controller.formatDate(schedule.startDate)} - ${controller.formatDate(schedule.endDate)}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.timer,
                  size: 14,
                  color: remainingDays < 7
                      ? ColorConstant.red
                      : ColorConstant.grey,
                ),
                const SizedBox(width: 6),
                TText(
                  controller.getRemainingDaysTText(remainingDays),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: remainingDays < 7
                        ? ColorConstant.red
                        : ColorConstant.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (schedule.status == 'PENDING')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => controller.rejectSchedule(schedule.id),
                    child: const TText('Reject',
                        style: TextStyle(color: ColorConstant.red)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      if (target != null) {
                        Get.to(() => CheckListScreen(
                              projectId: schedule.project.toString(),
                              flatID: target.flatId.toString(),
                            ));
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const TText('Accept'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: ColorConstant.grey),
        const SizedBox(width: 6),
        Expanded(
          child: TText(
            text,
            style: const TextStyle(fontSize: 12, color: ColorConstant.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
