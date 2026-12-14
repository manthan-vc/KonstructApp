// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../widget/custom_text_t.dart';
import '../controllers/security_staff_controller.dart';

class SecurityStaffScreen extends StatelessWidget {
  const SecurityStaffScreen({super.key});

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
        title: const TText('Security Staff',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => controller.refreshData(),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.staffList.isEmpty) {
          return const Center(
              child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(ColorConstant.primary)));
        }

        if (controller.staffList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.people,
                      size: 48, color: ColorConstant.primary),
                ),
                const SizedBox(height: 16),
                const TText('No staff found',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ColorConstant.primary, ColorConstant.white],
              stops: const [0.0, 0.25],
            ),
          ),
          child: RefreshIndicator(
            onRefresh: controller.refreshData,
            color: ColorConstant.primary,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.staffList.length,
              itemBuilder: (context, index) {
                final staff = controller.staffList[index];
                return _buildStaffCard(controller, staff);
              },
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStaffCard(SecurityStaffController controller, staff) {
    final photoUrl = controller.getPhotoUrl(staff.photo);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 28,
              backgroundColor: ColorConstant.primary.withValues(alpha: 0.1),
              backgroundImage:
                  photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
              child: photoUrl.isEmpty
                  ? TText(
                      staff.firstName.isNotEmpty
                          ? staff.firstName[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.primary),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            // Staff details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TText(
                    staff.fullName.isNotEmpty ? staff.fullName : staff.username,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  _infoRow(Icons.phone, staff.phoneNumber),
                  if (staff.email.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _infoRow(Icons.email, staff.email),
                  ],
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: TText(
                      staff.roles.isNotEmpty ? staff.roles.first : 'STAFF',
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: ColorConstant.primary),
                    ),
                  ),
                ],
              ),
            ),
            // Check In/Out button
            Obx(() {
              final isCheckingIn = controller.checkingInMap[staff.id] ?? false;
              final isCheckedIn =
                  controller.checkedInStatusMap[staff.id] ?? false;

              return ElevatedButton(
                onPressed: isCheckingIn
                    ? null
                    : () => controller.markAttendance(staff),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCheckedIn ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: isCheckingIn
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : TText(isCheckedIn ? 'Check Out' : 'Check In'),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: ColorConstant.grey),
        const SizedBox(width: 6),
        Expanded(
          child: TText(text,
              style: const TextStyle(fontSize: 11, color: ColorConstant.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
