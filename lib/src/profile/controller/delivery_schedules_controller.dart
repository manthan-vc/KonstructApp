// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/explore/screen/EditImage/edit_image_screen.dart';
import '../model/delivery_schedule_model.dart';

class DeliverySchedulesController extends GetxController {
  var schedules = [].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var hasMoreData = true.obs;
  int? projectId;
  final int limit = 20;
  int offset = 0;
  int totalItems = 0;
  int? userId;
  final ScrollController scrollController = ScrollController();
  String? nextUrl;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
    _setupScrollListener();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  List get upcomingSchedules {
    final now = DateTime.now();
    return schedules.where((s) {
      try {
        final startDate = DateTime.parse(s.startDate);
        return startDate.isAfter(now);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  List get ongoingSchedules {
    final now = DateTime.now();
    return schedules.where((s) {
      try {
        final startDate = DateTime.parse(s.startDate);
        final endDate = DateTime.parse(s.endDate);
        return (startDate.isBefore(now) || startDate.isAtSameMomentAs(now)) &&
            (endDate.isAfter(now) || endDate.isAtSameMomentAs(now));
      } catch (e) {
        return false;
      }
    }).toList();
  }

  Future<void> _initializeData() async {
    try {
      userId = await LocalPreference.getUserID();
      if (userId == null) {
        Fluttertoast.showToast(
          msg: 'Auth Error',
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }
      await fetchSchedules();
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Initialization failed.',
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore.value &&
          hasMoreData.value) {
        loadMoreSchedules();
      }
    });
  }

  Future<void> fetchSchedules({bool refresh = false}) async {
    if (refresh) {
      offset = 0;
      schedules.clear();
      hasMoreData.value = true;
      nextUrl = null;
    }

    try {
      isLoading.value = true;
      userId ??= await LocalPreference.getUserID();
      if (userId == null) {
        Fluttertoast.showToast(
          msg: 'Auth Error',
          toastLength: Toast.LENGTH_LONG,
        );
        return;
      }

      final projects = await LocalPreference.getAccessList();
      projectId = projects?.first.projectId ?? 0;
      String url =
          '${ApplicationUrl.baseUrl}projects/v2/scheduling/my/?project_id=$projectId&limit=$limit&offset=$offset';
      final response = await getHttp(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final scheduleResponse = DeliveryScheduleResponse.fromJson(data);
        totalItems = scheduleResponse.total;
        final newSchedules = scheduleResponse.schedules;
        schedules.addAll(newSchedules);
        schedules.sort((a, b) {
          try {
            final dateA = DateTime.parse(a.createdAt);
            final dateB = DateTime.parse(b.createdAt);
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0;
          }
        });
        nextUrl = data['next'];
        offset += newSchedules.length;
        hasMoreData.value = nextUrl != null && nextUrl!.isNotEmpty;
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to Load',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Network Error',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreSchedules() async {
    if (isLoadingMore.value || !hasMoreData.value || nextUrl == null) {
      return;
    }

    try {
      isLoadingMore.value = true;
      final response = await getHttp(nextUrl!);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final scheduleResponse = DeliveryScheduleResponse.fromJson(data);
        final newSchedules = scheduleResponse.schedules;
        schedules.addAll(newSchedules);
        schedules.sort((a, b) {
          try {
            final dateA = DateTime.parse(a.createdAt);
            final dateB = DateTime.parse(b.createdAt);
            return dateB.compareTo(dateA);
          } catch (e) {
            return 0;
          }
        });
        nextUrl = data['next'];
        offset += newSchedules.length;
        hasMoreData.value = nextUrl != null && nextUrl!.isNotEmpty;
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> refreshData() async {
    await fetchSchedules(refresh: true);
  }

  Future<void> acceptSchedule(int scheduleId) async {
    // Implement API call to accept schedule
  }

  Future<void> rejectSchedule(int scheduleId) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      Get.to(() => EditImageScreen(
            imageFile: File(image.path),
            isSnagging: false,
          ));
    }
  }

  int calculateRemainingDays(String endDate) {
    try {
      final end = DateTime.parse(endDate);
      final now = DateTime.now();
      return end.difference(now).inDays;
    } catch (e) {
      return 0;
    }
  }

  String getRemainingDaysTText(int days) {
    if (days < 0) return '${days.abs()} days overdue';
    if (days == 0) return 'Due today';
    return '$days days left';
  }

  String formatDate(String date) {
    try {
      final dt = DateTime.parse(date);
      return '${dt.day} ${_getMonth(dt.month)} ${dt.year}';
    } catch (e) {
      return date;
    }
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}
