// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../widget/custom_text_t.dart';
import '../controllers/security_staff_controller.dart';
import '../models/security_staff_model.dart';

class StaffAttendanceScreen extends StatelessWidget {
  const StaffAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SecurityStaffController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const TText(
          'Staff Attendance',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildStaffDropdown(controller),
          Expanded(
            child: Obx(() {
              if (controller.selectedStaff.value == null) {
                return _buildEmptyState();
              }
              if (controller.isLoadingAttendance.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return _buildCalendarView(controller);
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffDropdown(SecurityStaffController controller) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
          ),
        ],
      ),
      child: Obx(() => DropdownButtonHideUnderline(
            child: DropdownButton<SecurityStaff>(
              isExpanded: true,
              hint: const TText('Select Staff Member'),
              value: controller.selectedStaff.value,
              icon: const Icon(Icons.arrow_drop_down,
                  color: ColorConstant.primary),
              items: controller.staffList.map((staff) {
                return DropdownMenuItem<SecurityStaff>(
                  value: staff,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            ColorConstant.primary.withValues(alpha: 0.1),
                        backgroundImage: controller
                                .getPhotoUrl(staff.photo)
                                .isNotEmpty
                            ? NetworkImage(controller.getPhotoUrl(staff.photo))
                            : null,
                        child: controller.getPhotoUrl(staff.photo).isEmpty
                            ? TText(
                                staff.firstName.isNotEmpty
                                    ? staff.firstName[0].toUpperCase()
                                    : 'S',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: ColorConstant.primary,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TText(
                          staff.fullName,
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: controller.onStaffSelected,
            ),
          )),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          TText(
            'Select a staff member to view attendance',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarView(SecurityStaffController controller) {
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
                    color: ColorConstant.primary.withValues(alpha: 0.3),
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
                            ? Colors.green.withValues(alpha: 0.2)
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
                                color: hasAttendance
                                    ? Colors.green[700]
                                    : Colors.black,
                                fontWeight: hasAttendance
                                    ? FontWeight.bold
                                    : FontWeight.normal,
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
                            ? Colors.green.withValues(alpha: 0.3)
                            : ColorConstant.primary.withValues(alpha: 0.2),
                        border: Border.all(
                          color: hasAttendance
                              ? Colors.green
                              : ColorConstant.primary,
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
                                color: hasAttendance
                                    ? Colors.green[700]
                                    : ColorConstant.primary,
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
