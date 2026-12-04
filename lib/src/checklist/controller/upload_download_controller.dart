// import 'package:get/get.dart';
// import 'package:konstruct/constant/color_constant.dart';
// import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
//
// class UploadDownloadController extends GetxController {
//   // Demo data for offline counts
//   var pendingSnagsCount = 0.obs;
//   var pendingObservationsCount = 0.obs;
//   // New: pending checklist initializations queue count
//   var pendingChecklistInits = 0.obs;
//
//   // Download progress
//   var isDownloading = false.obs;
//   var downloadProgress = 0.0.obs;
//   var downloadText = ''.obs;
//   var downloadDate = ''.obs;
//
//   // Upload status
//   var uploadedObservations = 0.obs;
//   var failedObservations = 0.obs;
//   var uploadDate = ''.obs;
//   var isUploadComplete = false.obs;
//   // Toggle to show/hide old static/demo UI sections
//   var showDemoSections = false.obs;
//
//   // Demo data
//   var downloadItems = <Map<String, dynamic>>[
//     {
//       'name': 'Godrej Emerald Dummy/A/1st/3 BHK/101',
//       'progress': 38.0,
//       'total': 13,
//       'current': 5,
//       'date': '06-08-2025 07:07:14'
//     },
//     {
//       'name': 'Godrej Emerald Dummy/B/2nd/3 BHK/201',
//       'progress': 65.0,
//       'total': 15,
//       'current': 10,
//       'date': '06-08-2025 08:15:22'
//     },
//     {
//       'name': 'Godrej Emerald Dummy/C/3rd/3 BHK/301',
//       'progress': 0.0,
//       'total': 12,
//       'current': 0,
//       'date': '06-08-2025 09:30:45'
//     }
//   ].obs;
//
//   var uploadItems = <Map<String, dynamic>>[
//     {
//       'name': 'Observations Completed',
//       'count': 1,
//       'failed': 0,
//       'date': '17-07-2025 05:56:28',
//       'status': 'success'
//     },
//     {
//       'name': 'Snag Reports',
//       'count': 3,
//       'failed': 1,
//       'date': '17-07-2025 06:12:15',
//       'status': 'partial'
//     },
//     {
//       'name': 'Checklist Data',
//       'count': 5,
//       'failed': 0,
//       'date': '17-07-2025 06:45:30',
//       'status': 'success'
//     }
//   ].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadDemoData();
//     _loadPendingChecklistCount();
//   }
//
//   void loadDemoData() {
//     // Set demo values
//     pendingSnagsCount.value = 0;
//     pendingObservationsCount.value = 0;
//
//     // Start demo download
//     startDemoDownload();
//
//     // Set upload data
//     uploadedObservations.value = 1;
//     failedObservations.value = 0;
//     uploadDate.value = '17-07-2025 05:56:28';
//     isUploadComplete.value = true;
//   }
//
//   Future<void> _loadPendingChecklistCount() async {
//     try {
//       final clc = Get.isRegistered<CheckListController>()
//           ? Get.find<CheckListController>()
//           : Get.put(CheckListController());
//       final count = await clc.getTotalPendingInitializations();
//       pendingChecklistInits.value = count;
//     } catch (_) {
//       pendingChecklistInits.value = 0;
//     }
//   }
//
//   Future<void> refreshPendingChecklistCount() async {
//     await _loadPendingChecklistCount();
//   }
//
//   // Sync all pending checklist initializations when online
//   Future<void> syncPendingInitializations() async {
//     final clc = Get.isRegistered<CheckListController>()
//         ? Get.find<CheckListController>()
//         : Get.put(CheckListController());
//     final online = await clc.isOnline();
//     if (!online) {
//       Get.snackbar(
//         'Offline',
//         'Please connect to the internet to sync.',
//         backgroundColor: ColorConstant.orange,
//         colorText: ColorConstant.white,
//         snackPosition: SnackPosition.TOP,
//       );
//       return;
//     }
//
//     Get.snackbar(
//       'Syncing',
//       'Starting pending checklists sync...',
//       backgroundColor: ColorConstant.blue,
//       isDownloading.value = true;
//       downloadText.value = downloadItems[0]['name'];
//       downloadProgress.value = downloadItems[0]['progress'] / 100;
//       downloadDate.value = downloadItems[0]['date'];
//
//       // Simulate download progress
//       simulateDownloadProgress();
//     }
//   }
//
//   void simulateDownloadProgress() {
//     Future.delayed(const Duration(seconds: 3), () {
//       if (downloadProgress.value < 1.0) {
//         downloadProgress.value += 0.1;
//         simulateDownloadProgress();
//       } else {
//         isDownloading.value = false;
//         downloadProgress.value = 0.0;
//       }
//     });
//   }
//
//   void startDownload(String itemName) {
//     isDownloading.value = true;
//     downloadText.value = itemName;
//     downloadProgress.value = 0.0;
//     downloadDate.value = DateTime.now().toString().substring(0, 19);
//
//     simulateDownloadProgress();
//   }
//
//   void pauseDownload() {
//     isDownloading.value = false;
//   }
//
//   void resumeDownload() {
//     isDownloading.value = true;
//     simulateDownloadProgress();
//   }
//
//   void cancelDownload() {
//     isDownloading.value = false;
//     downloadProgress.value = 0.0;
//   }
//
//   Future<void> uploadData() async {
//     // Simulate upload process
//     await Future.delayed(const Duration(seconds: 2));
//
//     uploadedObservations.value = 5;
//     failedObservations.value = 1;
//     uploadDate.value = DateTime.now().toString().substring(0, 19);
//     isUploadComplete.value = true;
//
//     Get.snackbar(
//       'Upload Complete',
//       'Data uploaded successfully!',
//       backgroundColor: ColorConstant.green,
//       colorText: ColorConstant.white,
//       snackPosition: SnackPosition.TOP,
//     );
//   }
//
//   void refreshData() {
//     loadDemoData();
//     _loadPendingChecklistCount();
//     Get.snackbar(
//       'Refreshed',
//       'Data refreshed successfully!',
//       backgroundColor: ColorConstant.blue,
//       colorText: ColorConstant.white,
//       snackPosition: SnackPosition.TOP,
//     );
//   }
// }
