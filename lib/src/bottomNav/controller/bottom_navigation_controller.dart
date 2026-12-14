// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/explore_screen.dart';
import 'package:konstruct/src/home/screen/home_screen.dart';
import 'package:konstruct/src/profile/screen/profile_screen.dart';
import 'package:konstruct/src/project/screen/project_screen.dart';

class BottomNavigationController extends GetxController {
  final List<Widget> pages = [
    HomeScreen(),
    ProjectScreen(),
    ExploreScreen(),
    ProfileScreen()
  ];

  var selectedIndex = 0.obs;

  void onTapIndex(index) {
    selectedIndex.value = index;
  }
}
