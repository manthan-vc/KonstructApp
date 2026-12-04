import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:konstruct/constant/color_constant.dart';

import '../../../widget/custom_text_t.dart';
import '../controller/my_attendance_controller.dart';

class MyAttendanceScreen extends StatelessWidget {
  const MyAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MyAttendanceController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const TText(
          'My Attendance',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => controller.refreshAttendance(),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoadingAttendance.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return _buildCalendarView(controller);
      }),
    );
  }

  Widget _buildCalendarView(MyAttendanceController controller) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Obx(() => TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: controller.focusedDay.value,
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              leftChevronIcon: const Icon(
                Icons.chevron_left,
                color: ColorConstant.primary,
              ),
              rightChevronIcon: const Icon(
                Icons.chevron_right,
                color: ColorConstant.primary,
              ),
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha:0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: ColorConstant.primary,
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              outsideDaysVisible: false,
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                final hasAttendance = controller.hasAttendanceOnDate(day);
                return Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasAttendance
                        ? Colors.green.withValues(alpha:0.2)
                        : null,
                    border: hasAttendance
                        ? Border.all(color: Colors.green, width: 2)
                        : null,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TText(
                          '${day.day}',
                          style: TextStyle(
                            color: hasAttendance ? Colors.green[700] : Colors.black,
                            fontWeight: hasAttendance ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (hasAttendance)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
              todayBuilder: (context, day, focusedDay) {
                final hasAttendance = controller.hasAttendanceOnDate(day);
                return Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasAttendance
                        ? Colors.green.withValues(alpha:0.3)
                        : ColorConstant.primary.withValues(alpha:0.2),
                    border: Border.all(
                      color: hasAttendance ? Colors.green : ColorConstant.primary,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TText(
                          '${day.day}',
                          style: TextStyle(
                            color: hasAttendance ? Colors.green[700] : ColorConstant.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (hasAttendance)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            onDaySelected: (selectedDay, focusedDay) {
              controller.focusedDay.value = focusedDay;
              controller.onDaySelected(selectedDay);
            },
            onPageChanged: (focusedDay) {
              controller.focusedDay.value = focusedDay;
              controller.onMonthChanged(focusedDay);
            },
          )),
        ],
      ),
    );
  }
}
