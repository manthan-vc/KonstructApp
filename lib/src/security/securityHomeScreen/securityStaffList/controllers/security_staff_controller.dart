// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/widget/camera/custom_camera.dart';
import '../../../../../sessions/local_preference.dart';
import '../../../../../widget/custom_text_t.dart';
import '../models/security_staff_model.dart';
import '../models/staff_attendance_model.dart';

class SecurityStaffController extends GetxController {
  final RxList<SecurityStaff> staffList = <SecurityStaff>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt totalCount = 0.obs;
  final RxMap<int, bool> checkingInMap = <int, bool>{}.obs;
  final RxMap<int, bool> checkedInStatusMap = <int, bool>{}.obs;

  // Attendance specific variables
  final RxBool isLoadingAttendance = false.obs;
  final RxList<AttendanceRecord> attendanceList = <AttendanceRecord>[].obs;
  final Rx<DateTime> selectedMonth = DateTime.now().obs;
  final Rxn<SecurityStaff> selectedStaff = Rxn<SecurityStaff>();
  final Rx<DateTime> focusedDay = DateTime.now().obs;

  int? projectId;

  @override
  void onInit() {
    super.onInit();
    fetchStaffList();
  }

  Future<void> fetchStaffList() async {
    try {
      isLoading.value = true;
      final projects = await LocalPreference.getAccessList();
      projectId = projects?.first.projectId ?? 0;

      final url =
          '${ApplicationUrl.baseUrl}/users/v2/staff/?project_id=$projectId';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final staffResponse = SecurityStaffResponse.fromJson(data);
        staffList.value = staffResponse.results;
        totalCount.value = staffResponse.count;

        for (var staff in staffList) {
          checkedInStatusMap[staff.id] = false;
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to load staff list',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Network Error: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchStaffAttendance(
      int userId, DateTime startDate, DateTime endDate) async {
    try {
      isLoadingAttendance.value = true;
      attendanceList.clear();

      final startStr =
          '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}';
      final endStr =
          '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}';

      final url =
          '${ApplicationUrl.baseUrl}/users/v2/attendance/?project_id=$projectId&user_id=$userId&start_date=$startStr&end_date=$endStr';
      print('API URL: $url');

      final response = await getHttp(url);
      print('API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        attendanceList.value =
            data.map((item) => AttendanceRecord.fromJson(item)).toList();
      } else {
        Fluttertoast.showToast(
            msg: 'Failed to load attendance', toastLength: Toast.LENGTH_LONG);
      }
    } catch (e) {
      Fluttertoast.showToast(
          msg: 'Error loading attendance: $e', toastLength: Toast.LENGTH_LONG);
    } finally {
      isLoadingAttendance.value = false;
    }
  }

  void onStaffSelected(SecurityStaff? staff) {
    selectedStaff.value = staff;
    if (staff != null) {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      fetchStaffAttendance(staff.id, startOfMonth, endOfMonth);
    }
  }

  void onMonthChanged(DateTime month) {
    selectedMonth.value = month;
    if (selectedStaff.value != null) {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth = DateTime(month.year, month.month + 1, 0);
      fetchStaffAttendance(selectedStaff.value!.id, startOfMonth, endOfMonth);
    }
  }

  Future<void> onDaySelected(DateTime selectedDay) async {
    if (selectedStaff.value == null) return;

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
                        // 'Entry ${index + 1}',
                        'Entry',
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

  List<DateTime> getAttendanceDates() {
    return attendanceList.map((record) => record.date).toList();
  }

  bool hasAttendanceOnDate(DateTime date) {
    return attendanceList.any((record) {
      final recordDate = record.date;
      return recordDate.year == date.year &&
          recordDate.month == date.month &&
          recordDate.day == date.day;
    });
  }

  Future<void> refreshData() async {
    await fetchStaffList();
  }

  String getPhotoUrl(String photoPath) {
    if (photoPath.isEmpty) return '';
    if (photoPath.startsWith('http')) return photoPath;
    return '${ApplicationUrl.baseUrl}$photoPath';
  }

  Future<File?> compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 50,
        minWidth: 800,
        minHeight: 800,
        format: CompressFormat.jpeg,
      );

      if (compressedFile == null) return file;

      final compressedSize = await File(compressedFile.path).length();
      if (compressedSize > 1024 * 1024) {
        final aggressivePath = path.join(
          tempDir.path,
          'aggressive_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        final aggressiveFile = await FlutterImageCompress.compressAndGetFile(
          file.absolute.path,
          aggressivePath,
          quality: 30,
          minWidth: 600,
          minHeight: 600,
          format: CompressFormat.jpeg,
        );
        if (aggressiveFile != null) {
          return File(aggressiveFile.path);
        }
      }
      return File(compressedFile.path);
    } catch (e) {
      return file;
    }
  }
  // Make sure package is imported!

  Future markAttendance(SecurityStaff staff) async {
    try {
      checkingInMap[staff.id] = true;
      if (projectId == null || projectId == 0) {
        Fluttertoast.showToast(
          msg: 'Project ID not found',
          toastLength: Toast.LENGTH_LONG,
        );
        checkingInMap[staff.id] = false;
        return;
      }

      final result = await Get.to(() => CameraScreen(isFrontCamera: true));
      if (result == null) {
        Fluttertoast.showToast(
          msg: 'Photo is required for attendance',
          toastLength: Toast.LENGTH_SHORT,
        );
        checkingInMap[staff.id] = false;
        return;
      }

      File photoFile = File(result.path);
      final compressedFile = await compressImage(photoFile);
      if (compressedFile != null) {
        photoFile = compressedFile;
      }

      // Get current location
      Position position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        print('Location: ${position.latitude}, ${position.longitude}');
      } catch (e) {
        Fluttertoast.showToast(
          msg: 'Could not get location: $e',
          toastLength: Toast.LENGTH_SHORT,
        );
        checkingInMap[staff.id] = false;
        return;
      }

      final url = '${ApplicationUrl.baseUrl}/users/v2/attendance/mark/';
      final requestData = {
        'user_id': staff.id.toString(),
        'project_id': projectId.toString(),
        // Add latitude/longitude
        'lat': position.latitude.toString(),
        'lon': position.longitude.toString(),
      };

      final response = await postHttpTokenAttchement(
        url,
        requestData,
        [photoFile],
        ['photo'],
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        bool currentStatus = checkedInStatusMap[staff.id] ?? false;
        checkedInStatusMap[staff.id] = !currentStatus;
        Fluttertoast.showToast(
          msg: currentStatus
              ? 'Check-out successful for ${staff.fullName}'
              : 'Check-in successful for ${staff.fullName}',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.green,
        );
      } else {
        try {
          final errorData = json.decode(response.body);
          Fluttertoast.showToast(
            msg: 'Operation failed: ${errorData.toString()}',
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red,
          );
        } catch (parseError) {
          Fluttertoast.showToast(
            msg: 'Operation failed: Status ${response.statusCode}',
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error during attendance: $e',
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.red,
      );
    } finally {
      checkingInMap[staff.id] = false;
    }
  }
}
