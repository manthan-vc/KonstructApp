// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../staffHomeScreen/screens/staff_home_screen.dart';
import '../../staffProfile/screens/staff_profile_screen.dart';

class StaffBottomNavigationController extends GetxController {
  final List pages = [
    StaffHomeScreen(),
    StaffProfileScreen(),
  ];

  var selectedIndex = 0.obs;

  void onTapIndex(int index) {
    selectedIndex.value = index;
  }
}
