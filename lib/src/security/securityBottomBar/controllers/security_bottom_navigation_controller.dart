// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/home/screen/home_screen.dart';
import 'package:konstruct/src/profile/screen/profile_screen.dart';
import 'package:konstruct/src/security/securityHomeScreen/screens/security_home_screen.dart';
import 'package:konstruct/src/security/securityProfileScreen/screens/security_profile_screen.dart';

class SecurityBottomNavigationController extends GetxController {
  final List<Widget> pages = [
    SecurityHomeScreen(),
    SecurityProfileScreen(),
  ];

  var selectedIndex = 0.obs;

  void onTapIndex(int index) {
    selectedIndex.value = index;
  }
}
