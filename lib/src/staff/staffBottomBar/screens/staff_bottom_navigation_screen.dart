// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../constant/color_constant.dart';
import '../controllers/staff_bottom_navigation_controller.dart';

class StaffBottomNavigationScreen extends StatelessWidget {
  StaffBottomNavigationScreen({super.key});

  final staffBottomNavigationController =
      Get.put(StaffBottomNavigationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return Center(
          child: staffBottomNavigationController.pages.elementAt(
            staffBottomNavigationController.selectedIndex.value,
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          currentIndex: staffBottomNavigationController.selectedIndex.value,
          onTap: staffBottomNavigationController.onTapIndex,
          selectedItemColor: ColorConstant.primary,
          unselectedItemColor: ColorConstant.grey,
          backgroundColor: ColorConstant.white,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        );
      }),
    );
  }
}
