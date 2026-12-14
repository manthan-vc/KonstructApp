// Dart imports:
import 'dart:convert';
import 'dart:developer';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/src/notification/model/notification_item_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';

class NotificationController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<NotificationItemModel> notificationList =
      <NotificationItemModel>[].obs;

  int get unreadCount => notificationList.where((item) => !item.isRead).length;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications({bool isRefresh = false}) async {
    if (isRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = '';

    try {
      final response = await getHttp(ApplicationUrl.notifications);
      log("Notifications Status: ${response.statusCode}");
      log("Notifications Response: ${response.body}");

      if (response.statusCode == 200) {
        final dynamic parsed = jsonDecode(response.body);
        List<NotificationItemModel> items = [];

        if (parsed is List) {
          items = parsed
              .map((e) =>
                  NotificationItemModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (parsed is Map<String, dynamic>) {
          dynamic rawList = parsed['results'] ??
              parsed['data'] ??
              parsed['notifications'] ??
              parsed['items'];

          if (rawList is List) {
            items = rawList
                .map((e) =>
                    NotificationItemModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        }

        notificationList.assignAll(items);
      } else if (response.statusCode == 401) {
        errorMessage.value = "Session expired. Please log in again.";
        showToastDialog(msg: "Session expired. Please log in again.");
      } else {
        errorMessage.value =
            "Failed to load notifications (${response.statusCode})";
        showToastDialog(msg: "Failed to load notifications");
      }
    } catch (e) {
      log("Notification Fetch Error: $e");
      errorMessage.value = "An error occurred while fetching notifications.";
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  void markAsRead(dynamic id) {
    if (id == null) return;
    final index = notificationList.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updated = notificationList[index].copyWith(isRead: true);
      notificationList[index] = updated;
    }
  }

  void markAllAsRead() {
    final updatedList =
        notificationList.map((item) => item.copyWith(isRead: true)).toList();
    notificationList.assignAll(updatedList);
  }
}
