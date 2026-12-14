// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/pushNotification/firebase_api.dart';
import 'package:konstruct/src/notification/controller/notification_controller.dart';
import 'package:konstruct/src/notification/model/notification_item_model.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationController controller = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: ColorConstant.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Obx(() {
          final unread = controller.unreadCount;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Notifications",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: "Inter",
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (unread > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "$unread new",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          );
        }),
        actions: [
          IconButton(
            tooltip: "Diagnostics / Test",
            icon: const Icon(Icons.bug_report_outlined,
                color: Colors.white, size: 22),
            onPressed: _showDiagnosticSheet,
          ),
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh_rounded,
                color: Colors.white, size: 22),
            onPressed: () => controller.fetchNotifications(isRefresh: true),
          ),
          Obx(() {
            if (controller.unreadCount > 0) {
              return IconButton(
                tooltip: "Mark all as read",
                icon: const Icon(Icons.done_all_rounded,
                    color: Colors.white, size: 22),
                onPressed: () => controller.markAllAsRead(),
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(width: 6),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildShimmerLoading();
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.notificationList.isEmpty) {
          return _buildErrorState();
        }

        if (controller.notificationList.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          color: ColorConstant.primary,
          onRefresh: () => controller.fetchNotifications(isRefresh: true),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            itemCount: controller.notificationList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = controller.notificationList[index];
              return _buildNotificationCard(item);
            },
          ),
        );
      }),
    );
  }

  Widget _buildNotificationCard(NotificationItemModel item) {
    final meta = _getNotificationTypeMeta(item.notificationType);
    final formattedTime = _formatTimestamp(item.createdAt);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        controller.markAsRead(item.id);
        _showNotificationDetail(item);
      },
      child: Container(
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.isRead
                ? const Color(0xFFE2E8F0)
                : ColorConstant.primary.withValues(alpha: 0.35),
            width: item.isRead ? 1 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon badge
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: meta.bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                meta.icon,
                color: meta.iconColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Tag
                      if (item.notificationType.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: meta.tagBgColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.notificationType.replaceAll('_', ' '),
                            style: TextStyle(
                              color: meta.iconColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const Spacer(),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: ColorConstant.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Title
                  if (item.title.isNotEmpty)
                    Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14,
                        fontWeight:
                            item.isRead ? FontWeight.w600 : FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),

                  if (item.title.isNotEmpty) const SizedBox(height: 4),

                  // Message
                  if (item.message.isNotEmpty)
                    Text(
                      item.message,
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                        height: 1.35,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 8),

                  // Timestamp
                  if (formattedTime.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: Color(0xFF94A3B8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontFamily: "Inter",
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationDetail(NotificationItemModel item) {
    final meta = _getNotificationTypeMeta(item.notificationType);
    final formattedTime = _formatTimestamp(item.createdAt);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Header
              Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: meta.bgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(meta.icon, color: meta.iconColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.notificationType.isNotEmpty)
                          Text(
                            item.notificationType.replaceAll('_', ' '),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: meta.iconColor,
                            ),
                          ),
                        Text(
                          item.title.isNotEmpty
                              ? item.title
                              : "Notification Details",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),

              // Message Body
              Text(
                item.message.isNotEmpty
                    ? item.message
                    : "No further details available.",
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF334155),
                  height: 1.5,
                ),
              ),

              if (formattedTime.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      formattedTime,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),
              () {
                final Map<String, dynamic> routingData = {
                  if (item.data != null) ...item.data!,
                  'notification_type': item.notificationType,
                  'title': item.title,
                  'body': item.message,
                };
                final bool hasRouteTarget = routingData['module'] != null ||
                    routingData['id'] != null ||
                    routingData['form_id'] != null ||
                    routingData['formId'] != null ||
                    routingData['manual_checklist_id'] != null ||
                    routingData['permit_id'] != null ||
                    routingData['observation_id'] != null ||
                    routingData['ncr_id'] != null ||
                    routingData['checklist_id'] != null ||
                    item.notificationType.isNotEmpty;

                if (hasRouteTarget) {
                  return Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorConstant.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            FirebaseApi.handleNotificationRouting(routingData);
                          },
                          child: const Text(
                            "View Details",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            "Close",
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      "Close",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              }(),
            ],
          ),
        );
      },
    );
  }

  void _showDiagnosticSheet() async {
    final String? fcmToken = await FirebaseApi().getFcmToken();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.notifications_active_rounded,
                      color: ColorConstant.primary, size: 24),
                  SizedBox(width: 10),
                  Text(
                    "Notification Diagnostics",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                "Verify notification banner & sound on this device, and copy your device FCM token to test with backend or Firebase Console.",
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),

              // Button 1: Test Notification
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstant.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                ),
                icon: const Icon(Icons.notifications_outlined, size: 18),
                label: const Text(
                  "1. Test Notification Banner",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                onPressed: () async {
                  await FirebaseApi().showTestNotification();
                  Get.snackbar(
                    "Notification Sent!",
                    "Check your phone's notification bar / top banner.",
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 3),
                  );
                },
              ),
              const SizedBox(height: 10),

              // Button 2: Test Deep Link Banner
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                ),
                icon: const Icon(Icons.launch_rounded, size: 18),
                label: const Text(
                  "2. Send Test Permit Notification (Tap to Open)",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                onPressed: () async {
                  await FirebaseApi()
                      .showTestPermitNotification(permitId: 1047);
                  Get.snackbar(
                    "Deep Link Notification Sent!",
                    "Pull down notification drawer & tap it to test deep link to Permit #1047.",
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 4),
                  );
                },
              ),
              const SizedBox(height: 10),

              // Button 3: Direct routing
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorConstant.primary,
                  side: const BorderSide(color: ColorConstant.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text(
                  "3. Test Deep Link Screen Directly (Permit #1047)",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  FirebaseApi.handleNotificationRouting({
                    'module': 'permit',
                    'id': '1047',
                  });
                },
              ),
              const SizedBox(height: 10),

              // Button 4: Test QC Form routing
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEA580C),
                  side: const BorderSide(color: Color(0xFFEA580C)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 44),
                ),
                icon: const Icon(Icons.assignment_outlined, size: 18),
                label: const Text(
                  "4. Trigger QC Form Test Notification (#1)",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  await FirebaseApi().showTestQcFormNotification(formId: '1');
                  Get.snackbar(
                    "Test Sent",
                    "QC Form test notification triggered. Check notification bar!",
                    snackPosition: SnackPosition.TOP,
                    duration: const Duration(seconds: 2),
                  );
                },
              ),
              const SizedBox(height: 14),

              // FCM Token card
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          "Device FCM Token",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const Spacer(),
                        if (fcmToken != null && fcmToken.isNotEmpty)
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: fcmToken));
                              Get.snackbar(
                                "Copied!",
                                "FCM Token copied to clipboard",
                                snackPosition: SnackPosition.BOTTOM,
                                duration: const Duration(seconds: 2),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              child: Row(
                                children: [
                                  Icon(Icons.copy_rounded,
                                      size: 14, color: ColorConstant.primary),
                                  SizedBox(width: 4),
                                  Text(
                                    "Copy",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: ColorConstant.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      fcmToken ??
                          "Token not generated yet. Ensure Google Play Services are active.",
                      style: const TextStyle(
                        fontFamily: "monospace",
                        fontSize: 11,
                        color: Color(0xFF475569),
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "• If button 1 shows a notification: Your phone channels, permissions, and local display are 100% working.\n• To test remote push: Copy this token and send a test message via Firebase Console or ask backend to send to this token.",
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF64748B),
                  height: 1.45,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 84,
              width: 84,
              decoration: BoxDecoration(
                color: ColorConstant.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                size: 40,
                color: ColorConstant.primary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "No Notifications",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "You're all caught up! When you receive alerts, checklists, or permit updates, they'll show up here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: ColorConstant.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              onPressed: () => controller.fetchNotifications(isRefresh: true),
              icon: const Icon(Icons.refresh_rounded,
                  size: 16, color: ColorConstant.primary),
              label: const Text(
                "Refresh",
                style: TextStyle(
                  color: ColorConstant.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 38,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Something Went Wrong",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.primary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () => controller.fetchNotifications(),
              icon: const Icon(Icons.refresh_rounded,
                  size: 18, color: Colors.white),
              label: const Text(
                "Try Again",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, __) => Container(
          height: 88,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  _NotificationTypeMeta _getNotificationTypeMeta(String type) {
    final upper = type.toUpperCase();
    if (upper.contains("PERMIT")) {
      return _NotificationTypeMeta(
        icon: Icons.assignment_turned_in_rounded,
        iconColor: const Color(0xFFD97706),
        bgColor: const Color(0xFFFEF3C7),
        tagBgColor: const Color(0xFFFDE68A),
      );
    } else if (upper.contains("FORM") || upper.contains("QC")) {
      return _NotificationTypeMeta(
        icon: Icons.assignment_outlined,
        iconColor: const Color(0xFFEA580C),
        bgColor: const Color(0xFFFFEDD5),
        tagBgColor: const Color(0xFFFED7AA),
      );
    } else if (upper.contains("CHECKLIST")) {
      return _NotificationTypeMeta(
        icon: Icons.checklist_rounded,
        iconColor: ColorConstant.primary,
        bgColor: const Color(0xFFE0E7FF),
        tagBgColor: const Color(0xFFC7D2FE),
      );
    } else if (upper.contains("SAFETY") ||
        upper.contains("REJECT") ||
        upper.contains("URGENT") ||
        upper.contains("ALERT")) {
      return _NotificationTypeMeta(
        icon: Icons.warning_amber_rounded,
        iconColor: const Color(0xFFDC2626),
        bgColor: const Color(0xFFFEE2E2),
        tagBgColor: const Color(0xFFFECACA),
      );
    } else if (upper.contains("APPROV") || upper.contains("SUCCESS")) {
      return _NotificationTypeMeta(
        icon: Icons.check_circle_outline_rounded,
        iconColor: const Color(0xFF16A34A),
        bgColor: const Color(0xFFDCFCE7),
        tagBgColor: const Color(0xFFBBF7D0),
      );
    }
    return _NotificationTypeMeta(
      icon: Icons.notifications_rounded,
      iconColor: const Color(0xFF475569),
      bgColor: const Color(0xFFF1F5F9),
      tagBgColor: const Color(0xFFE2E8F0),
    );
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null || timestamp.isEmpty) return "";
    try {
      final dateTime = DateTime.parse(timestamp).toLocal();
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inSeconds < 60) {
        return "Just now";
      } else if (difference.inMinutes < 60) {
        return "${difference.inMinutes}m ago";
      } else if (difference.inHours < 24) {
        return "${difference.inHours}h ago";
      } else if (difference.inDays == 1) {
        return "Yesterday, ${DateFormat('h:mm a').format(dateTime)}";
      } else if (difference.inDays < 7) {
        return "${difference.inDays}d ago";
      } else {
        return DateFormat('dd MMM yyyy, h:mm a').format(dateTime);
      }
    } catch (_) {
      return timestamp;
    }
  }
}

class _NotificationTypeMeta {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color tagBgColor;

  _NotificationTypeMeta({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.tagBgColor,
  });
}
