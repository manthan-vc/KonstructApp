// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import '../../../attendance/screen/attendance_screen.dart';
import '../../../attendance/screen/my_attendance_screen.dart';
import '../../../notification/screen/notification_screen.dart';
import '../controllers/staff_home_controller.dart';

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key});

  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  final staffHomeController = Get.put(StaffHomeController());

  @override
  void initState() {
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      // final status = await Permission.location.request();
      // log("Location permission status: $status");
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: Obx(
          () => TText(
            "Hello ${staffHomeController.name}",
            style: const TextStyle(
              color: Colors.white,
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.toNamed('/qr-scanner');
            },
            icon: const Icon(Icons.qr_code_scanner),
            color: ColorConstant.white,
          ),
          IconButton(
            onPressed: () {
              Get.to(() => const NotificationScreen());
            },
            icon: const Icon(Icons.notifications_none),
            color: ColorConstant.white,
          ),
          const SizedBox(width: 15.0),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Extended Gradient Background Container
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ColorConstant.primary, ColorConstant.white],
                  stops: const [0.0, 0.6],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    // Grid of options
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8, // Adjusted for better card sizing
                      children: [
                        _buildOptionCard(
                          context,
                          title: 'Attendance',
                          icon: Icons.people,
                          color: Colors.blue,
                          description: 'Mark Your Attendance',
                          onTap: () {
                            Get.to(() => AttendanceScreen(),
                                transition: Transition.cupertino);
                          },
                        ),
                        _buildOptionCard(
                          context,
                          title: 'My Attendance',
                          icon: Icons.calendar_today_outlined,
                          color: Colors.blue,
                          description: 'Mark Your Attendance',
                          onTap: () {
                            Get.to(() => MyAttendanceScreen(),
                                transition: Transition.cupertino);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildOptionCard(
  BuildContext context, {
  required String title,
  required IconData icon,
  required Color color,
  required String description,
  required VoidCallback onTap,
}) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
          border: Border.all(
            color: Colors.grey.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: Icon(
                  icon,
                  size: 40,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              TText(
                title,
                style: const TextStyle(
                  fontSize: 16, // Adjusted for better text sizing
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              TText(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
