// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import '../../../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../security/securityHomeScreen/securityStaffList/models/staff_attendance_model.dart';

class MyAttendanceController extends GetxController {
  // Attendance specific variables
  final RxBool isLoadingAttendance = false.obs;
  final RxList<AttendanceRecord> attendanceList = <AttendanceRecord>[].obs;
  final Rx<DateTime> selectedMonth = DateTime.now().obs;
  final Rx<DateTime> focusedDay = DateTime.now().obs;

  int? projectId;
  int? userId;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadProjectAndUserId();
    await loadCurrentMonthAttendance();
  }

  Future<void> _loadProjectAndUserId() async {
    final projects = await LocalPreference.getAccessList();
    projectId = projects?.first.projectId ?? 0;
    userId = await LocalPreference.getUserID();
  }

  Future<void> loadCurrentMonthAttendance() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);
    await fetchMyAttendance(startOfMonth, endOfMonth);
  }

  Future<void> fetchMyAttendance(DateTime startDate, DateTime endDate) async {
    try {
      if (userId == null || projectId == null) {
        await _loadProjectAndUserId();
      }

      isLoadingAttendance.value = true;
      attendanceList.clear();

      final startStr =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
      final endStr =
          '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';

      final url =
          '${ApplicationUrl.baseUrl}/users/v2/attendance/?project_id=$projectId&user_id=$userId&start_date=$startStr&end_date=$endStr';

      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        attendanceList.value =
            data.map((item) => AttendanceRecord.fromJson(item)).toList();
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to load attendance',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error loading attendance: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoadingAttendance.value = false;
    }
  }

  void onMonthChanged(DateTime month) {
    selectedMonth.value = month;
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0);
    fetchMyAttendance(startOfMonth, endOfMonth);
  }

  Future<void> onDaySelected(DateTime selectedDay) async {
    final records = attendanceList.where((record) {
      final recordDate = record.date;
      return recordDate.year == selectedDay.year &&
          recordDate.month == selectedDay.month &&
          recordDate.day == selectedDay.day;
    }).toList();

    if (records.isNotEmpty) {
      showAttendanceDialog(records);
    } else {
      Fluttertoast.showToast(
        msg: 'No attendance record for this date',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  void showAttendanceDialog(List<AttendanceRecord> records) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.access_time, color: Color(0xFF0a4490)),
            const SizedBox(width: 8),
            Expanded(
              child: TText(
                'Attendance - ${records.first.dateString}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: records.length,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final record = records[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (records.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TText(
                        'Entry ${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  _buildTimeRow(
                    'Check In',
                    record.checkInTime,
                    Icons.login,
                    Colors.green,
                    record.isMatchIn,
                    record.faceDistanceIn,
                  ),
                  const SizedBox(height: 12),
                  _buildTimeRow(
                    'Check Out',
                    record.checkOutTime,
                    Icons.logout,
                    Colors.red,
                    record.isMatchOut,
                    record.faceDistanceOut,
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const TText('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRow(
    String label,
    String time,
    IconData icon,
    Color color,
    bool isMatch,
    double? faceDistance,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isMatch ? Colors.green : Colors.orange,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                TText(
                  time,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                if (faceDistance != null)
                  TText(
                    'Match: ${(faceDistance * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ),
          Icon(
            isMatch ? Icons.check_circle : Icons.warning,
            color: isMatch ? Colors.green : Colors.orange,
            size: 20,
          ),
        ],
      ),
    );
  }

  bool hasAttendanceOnDate(DateTime date) {
    return attendanceList.any((record) {
      final recordDate = record.date;
      return recordDate.year == date.year &&
          recordDate.month == date.month &&
          recordDate.day == date.day;
    });
  }

  int getPresentDaysCount() {
    return attendanceList.length;
  }

  Future<void> refreshAttendance() async {
    await loadCurrentMonthAttendance();
    Fluttertoast.showToast(
      msg: 'Attendance refreshed',
      toastLength: Toast.LENGTH_SHORT,
    );
  }
}
