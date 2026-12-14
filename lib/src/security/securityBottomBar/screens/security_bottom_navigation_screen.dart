// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/security/securityBottomBar/controllers/security_bottom_navigation_controller.dart';

class SecurityBottomNavigationScreen extends StatelessWidget {
  SecurityBottomNavigationScreen({super.key});

  final securityBottomNavigationController =
      Get.put(SecurityBottomNavigationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return Center(
          child: securityBottomNavigationController.pages.elementAt(
            securityBottomNavigationController.selectedIndex.value,
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          currentIndex: securityBottomNavigationController.selectedIndex.value,
          onTap: securityBottomNavigationController.onTapIndex,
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
