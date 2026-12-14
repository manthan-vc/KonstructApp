// Dart imports:
import 'dart:io';
import 'dart:ui';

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
import '../../../../constant/application_url.dart';
import '../../../../constant/color_constant.dart';
import '../../../../widget/camera/custom_camera.dart';
import '../../../../widget/custom_text_t.dart';
import '../controllers/security_profile_controller.dart';

class SecurityProfileScreen extends StatefulWidget {
  const SecurityProfileScreen({super.key});

  @override
  State<SecurityProfileScreen> createState() => _SecurityProfileScreenState();
}

class _SecurityProfileScreenState extends State<SecurityProfileScreen> {
  final securityProfileController = Get.put(SecurityProfileController());

  @override
  void initState() {
    super.initState();
    securityProfileController.fetchLoginDetails();
  }

  Future<void> _handleProfilePhotoClick() async {
    try {
      final result = await Get.to<XFile>(
        () => const CameraScreen(isFrontCamera: true),
        transition: Transition.cupertino,
      );

      if (result != null) {
        final photoFile = File(result.path);
        await securityProfileController.enrollFace(photoFile);
      }
    } catch (e) {
      debugPrint('Error handling profile photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        foregroundColor: Colors.white,
        title: TText("Profile"),
        actions: [
          IconButton(
            onPressed: _showLogoutDialog,
            icon: Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ColorConstant.primary, ColorConstant.white],
            stops: [0.0, 0.6],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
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
      ),
    );
  }

  Widget _buildInfoSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAttendanceOption(),
            const SizedBox(height: 12),
            _buildMyAttendanceOption(),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceOption() {
    return InkWell(
      onTap: () =>
          Get.to(() => AttendanceScreen(), transition: Transition.cupertino),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  Icon(Icons.calendar_today, color: Colors.blue[600], size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TText(
                    'Attendance',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 2),
                  TText(
                    'Mark Your Attendance',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.blue[600], size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMyAttendanceOption() {
    return InkWell(
      onTap: () =>
          Get.to(() => MyAttendanceScreen(), transition: Transition.cupertino),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.person, color: Colors.blue[600], size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TText(
                    'My Attendance',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 2),
                  TText(
                    'View  attendance',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.blue[600], size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              // Profile Icon on Left - Now Clickable
              GestureDetector(
                onTap: _handleProfilePhotoClick,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                          width: 3,
                        ),
                      ),
                      child: Obx(() {
                        // Check if user has uploaded a new photo
                        if (securityProfileController
                                .selectedProfilePhoto.value !=
                            null) {
                          return CircleAvatar(
                            radius: 45,
                            backgroundImage: FileImage(
                              securityProfileController
                                  .selectedProfilePhoto.value!,
                            ),
                          );
                        }

                        // Check if profile image exists from API
                        if (securityProfileController
                            .profileImage.value.isNotEmpty) {
                          return CircleAvatar(
                            radius: 45,
                            backgroundImage: NetworkImage(
                              '${ApplicationUrl.baseUrl}${securityProfileController.profileImage.value}',
                            ),
                            onBackgroundImageError: (exception, stackTrace) {
                              debugPrint(
                                  'Error loading profile image: $exception');
                            },
                          );
                        }

                        // Default fallback icon
                        return CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.white.withValues(alpha: 0.3),
                          child: const Icon(
                            Icons.person,
                            size: 45,
                            color: Colors.white,
                          ),
                        );
                      }),
                    ),
                    Obx(() {
                      if (securityProfileController.isUploadingFace.value) {
                        return Positioned.fill(
                          child: CircleAvatar(
                            radius: 45,
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.5),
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
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          size: 16,
                          color: ColorConstant.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // User Details on Right
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => TText(
                          securityProfileController.userName.value.isNotEmpty
                              ? securityProfileController.userName.value
                              : 'Loading...',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )),
                    const SizedBox(height: 6),
                    Obx(() => Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TText(
                                securityProfileController.email.value.isNotEmpty
                                    ? securityProfileController.email.value
                                    : 'Loading...',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        )),
                    const SizedBox(height: 4),
                    Obx(() => Row(
                          children: [
                            Icon(
                              Icons.phone_outlined,
                              size: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 6),
                            TText(
                              securityProfileController.mobile.value.isNotEmpty
                                  ? securityProfileController.mobile.value
                                  : 'Loading...',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.folder, color: Colors.blue[600], size: 24),
                const SizedBox(width: 12),
                TText(
                  'Project Access',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Obx(() {
              if (securityProfileController.accessProject.isEmpty) {
                return _buildEmptyState();
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: securityProfileController.accessProject.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) => _buildProjectItem(
                    securityProfileController.accessProject[index]),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.folder_off, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          TText(
            'No Projects Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          TText(
            'You don\'t have access to any projects yet.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.work, color: Colors.blue[600], size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  'Project ${access.projectId}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: roleColor.withValues(alpha: 0.3)),
                  ),
                  child: TText(
                    role,
                    style: TextStyle(
                      color: roleColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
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
        return Colors.blue;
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
              // Clear specific Hive boxes for checklist caches
              try {
                final assigned = await Hive.openBox('assignedChecklistsBox');
                final available = await Hive.openBox('availableChecklistsBox');
                final roomTypes = await Hive.openBox('roomTypesBox');
                await Future.wait([
                  assigned.clear(),
                  available.clear(),
                  roomTypes.clear(),
                ]);
              } catch (_) {}
              // Clear app preferences and navigate to login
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
