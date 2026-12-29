// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/attendance/screen/attendance_screen.dart';
import 'package:konstruct/src/attendance/screen/my_attendance_screen.dart';
import 'package:konstruct/src/login/screen/login_screen.dart';
import 'package:konstruct/src/profile/controller/profile_controller.dart';
import 'package:konstruct/src/profile/screen/delivery_schedules_screen.dart';
import 'package:konstruct/src/profile/screen/schedule_screen.dart';
import 'package:konstruct/widget/camera/custom_camera.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../constant/application_url.dart';
import '../../../constant/color_constant.dart';
import '../../../language/language_selection_screen.dart';
import '../../../widget/custom_text_t.dart';
import '../../project/model/tower_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final profileController = Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    profileController.fetchLoginDetails();
  }

  Future<void> _handleProfilePhotoClick() async {
    try {
      final result = await Get.to<XFile>(
        () => const CameraScreen(isFrontCamera: true),
        transition: Transition.cupertino,
      );

      if (result != null) {
        final photoFile = File(result.path);
        await profileController.enrollFace(photoFile);
      }
    } catch (e) {
      debugPrint('Error handling profile photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF5F7FB),
        foregroundColor: const Color(0xFF0F172A),
        titleSpacing: 18,
        title: const TText(
          "Profile",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: _showLogoutDialog,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.logout_rounded,
                          color: Color(0xFFDC2626), size: 17),
                      SizedBox(width: 6),
                      TText(
                        'Logout',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          children: [
            _buildProfileCard(),
            const SizedBox(height: 20),
            _buildInfoSection(),
            const SizedBox(height: 20),
            _buildProjectsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2845D6),
            ColorConstant.primary,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: ColorConstant.primary.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Profile Icon on Left - Clickable
          GestureDetector(
            onTap: _handleProfilePhotoClick,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.75),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Obx(() {
                    // Check if user has uploaded a new photo
                    if (profileController.selectedProfilePhoto.value != null) {
                      return CircleAvatar(
                        radius: 40,
                        backgroundImage: FileImage(
                          profileController.selectedProfilePhoto.value!,
                        ),
                      );
                    }

                    // Check if profile image exists from API
                    if (profileController.profileImage.value.isNotEmpty) {
                      return CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(
                          '${ApplicationUrl.baseUrl}${profileController.profileImage.value}',
                        ),
                        onBackgroundImageError: (exception, stackTrace) {
                          debugPrint('Error loading profile image: $exception');
                        },
                      );
                    }

                    // Default fallback icon
                    return CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                    );
                  }),
                ),
                Obx(() {
                  if (profileController.isUploadingFace.value) {
                    return Positioned.fill(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.black.withValues(alpha: 0.5),
                        child: const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ColorConstant.primary,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 14,
                      color: ColorConstant.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          // User Details on Right
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => TText(
                      profileController.userName.value.isNotEmpty
                          ? profileController.userName.value
                          : 'Loading...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                const SizedBox(height: 8),
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TText(
                              profileController.email.value.isNotEmpty
                                  ? profileController.email.value
                                  : 'Loading...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 6),
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 14,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: TText(
                              profileController.mobile.value.isNotEmpty
                                  ? profileController.mobile.value
                                  : 'Loading...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 16,
                  decoration: BoxDecoration(
                    color: ColorConstant.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const TText(
                  'Account & Workspace',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          _buildDeliveryScheduleOption(),
          const SizedBox(height: 10),
          _buildAttendanceOption(),
          const SizedBox(height: 10),
          _buildMyAttendanceOption(),
          const SizedBox(height: 10),
          _buildLanguageOption(),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required VoidCallback onTap,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
  }) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    TText(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF64748B),
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption() {
    return _buildOptionTile(
      onTap: () => Get.to(() => LanguageSelectionScreen(),
          transition: Transition.cupertino),
      icon: Icons.language_rounded,
      accentColor: const Color(0xFF7C3AED),
      title: 'Language',
      subtitle: 'Manage Language',
    );
  }

  Widget _buildDeliveryScheduleOption() {
    return _buildOptionTile(
      // onTap: () => Get.to(() => DeliverySchedulesScreen(),
      onTap: () =>
          Get.to(() => MySchedulesScreen(), transition: Transition.cupertino),
      icon: Icons.schedule_rounded,
      accentColor: ColorConstant.primary,
      title: 'Delivery Schedule',
      subtitle: 'Manage delivery schedules and timelines',
    );
  }

  Widget _buildAttendanceOption() {
    return _buildOptionTile(
      onTap: () =>
          Get.to(() => AttendanceScreen(), transition: Transition.cupertino),
      icon: Icons.calendar_today_rounded,
      accentColor: const Color(0xFF059669),
      title: 'Attendance',
      subtitle: 'Mark Your Attendance',
    );
  }

  Widget _buildMyAttendanceOption() {
    return _buildOptionTile(
      onTap: () =>
          Get.to(() => MyAttendanceScreen(), transition: Transition.cupertino),
      icon: Icons.person_outline_rounded,
      accentColor: const Color(0xFF0284C7),
      title: 'My Attendance',
      subtitle: 'View attendance',
    );
  }

  Widget _buildProjectsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EAF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 16,
                  decoration: BoxDecoration(
                    color: ColorConstant.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const TText(
                  'Project Access',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            if (profileController.accessProject.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: profileController.accessProject.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, index) =>
                  _buildProjectItem(profileController.accessProject[index]),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.folder_off_outlined,
                size: 36, color: Colors.grey[500]),
          ),
          const SizedBox(height: 14),
          TText(
            'No Projects Available',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 6),
          TText(
            'You don\'t have access to any projects yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectItem(dynamic access) {
    final role = _getFirstRole(access.roles);
    final roleColor = _getRoleColor(role);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.apartment_rounded,
              color: ColorConstant.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  'Project ${access.projectId}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: roleColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      TText(
                        profileController.userRole.value,
                        style: TextStyle(
                          color: roleColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getFirstRole(List? roles) {
    return roles?.isNotEmpty == true ? roles!.first : 'Unknown';
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'manager':
        return Colors.orange;
      case 'developer':
        return ColorConstant.secondary;
      case 'viewer':
        return Colors.green;
      case 'intializer':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red, size: 24),
            const SizedBox(width: 8),
            const TText('Confirm Logout'),
          ],
        ),
        content: const TText('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const TText('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                final assigned = await Hive.openBox('assignedChecklistsBox');
                final available = await Hive.openBox('availableChecklistsBox');
                final roomTypes = await Hive.openBox('roomTypesBox');
                final towerTypes = await Hive.openBox<TowerModel>('towersBox');
                final floorTypes = await Hive.openBox<List>('towerFloorsBox');

                await Future.wait([
                  assigned.clear(),
                  available.clear(),
                  roomTypes.clear(),
                  towerTypes.clear(),
                  floorTypes.clear(),
                ]);
              } catch (_) {}
              await LocalPreference.clearPreferences();
              Get.offAll(() => LoginScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const TText('Logout'),
          ),
        ],
      ),
    );
  }
}
