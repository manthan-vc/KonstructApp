// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/project/screen/units_screen.dart';
import 'package:konstruct/src/qr_scanner/screen/qr_info_screen.dart';
import 'package:konstruct/src/qr_scanner/screen/qr_scanner_screen.dart';
import 'package:konstruct/src/splashScreen/screen/splash_screen.dart';

// import 'package:konstruct/src/attendance/screen/attendance_screen.dart';
// import 'package:konstruct/src/attendance/screen/my_attendance_screen.dart';
// import 'package:konstruct/src/checklist/screen/add_checklist_screen.dart';
// import 'package:konstruct/src/checklist/screen/upload_download_screen.dart';
// import 'package:konstruct/src/checklist/screen/delivery_schedules_screen.dart';

class Routes {
  static const String splash = '/';
  static const String qrScanner = '/qr-scanner';
  static const String qrInfo = '/qr-info';
  static const String unitScreen = '/unit-screen';
  // static const String attendance = '/attendance';
  // static const String myAttendance = '/my-attendance';
  // static const String addChecklist = '/add-checklist';
  // static const String uploadDownload = '/upload-download';
  // static const String deliverySchedules = '/delivery-schedules';

  static final List<GetPage<dynamic>> pages = [
    GetPage(name: splash, page: () => SplashScreen()),
    GetPage(name: qrScanner, page: () => const QRScannerScreen()),
    GetPage(name: qrInfo, page: () => const QRInfoScreen()),
    // GetPage(name: unitScreen, page: () => UnitsScreen(),)
    // GetPage(name: attendance, page: () => const AttendanceScreen()),
    // GetPage(name: myAttendance, page: () => const MyAttendanceScreen()),
    // GetPage(name: addChecklist, page: () => AddChecklistScreen()),
    // GetPage(name: uploadDownload, page: () => UploadDownloadScreen()),
    // GetPage(name: deliverySchedules, page: () => DeliverySchedulesScreen()),
  ];
}
