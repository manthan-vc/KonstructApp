import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/bottomNav/controller/bottom_navigation_controller.dart';

import '../../../widget/custom_text_t.dart';

class BottomNavigationScreen extends StatelessWidget {
  BottomNavigationScreen({super.key});

  final bottomNavigationController = Get.put(BottomNavigationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return Center(
          child: bottomNavigationController.pages
              .elementAt(bottomNavigationController.selectedIndex.value),
        );
      }),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          currentIndex: bottomNavigationController.selectedIndex.value,
          onTap: bottomNavigationController.onTapIndex,
          selectedItemColor: ColorConstant.primary,
          unselectedItemColor: ColorConstant.grey,
          backgroundColor: ColorConstant.white,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: [
            BottomNavigationBarItem(
              label: '',
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.home),
                  SizedBox(height: 4),
                  TText("Home"),
                ],
              ),
              activeIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.home),
                  SizedBox(height: 4),
                  TText("Home"),
                ],
              ),
            ),
            BottomNavigationBarItem(
              label: '',
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.business),
                  SizedBox(height: 4),
                  TText("Project"),
                ],
              ),
              activeIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.business),
                  SizedBox(height: 4),
                  TText("Project"),
                ],
              ),
            ),
            BottomNavigationBarItem(
              label: '',
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.explore),
                  SizedBox(height: 4),
                  TText("Explore"),
                ],
              ),
              activeIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.explore),
                  SizedBox(height: 4),
                  TText("Explore"),
                ],
              ),
            ),
            BottomNavigationBarItem(
              label: '',
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.person),
                  SizedBox(height: 4),
                  TText("Profile"),
                ],
              ),
              activeIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.person),
                  SizedBox(height: 4),
                  TText("Profile"),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
