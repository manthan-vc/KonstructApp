// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:konstruct/constant/color_constant.dart';
// import 'package:konstruct/src/checklist/controller/upload_download_controller.dart';
//
// class UploadDownloadScreen extends StatefulWidget {
//   const UploadDownloadScreen({super.key});
//
//   @override
//   State<UploadDownloadScreen> createState() => _UploadDownloadScreenState();
// }
//
// class _UploadDownloadScreenState extends State<UploadDownloadScreen> {
//   final UploadDownloadController controller =
//       Get.put(UploadDownloadController());
//
//   Widget _buildOfflineCountsCard() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: ColorConstant.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.grey[300]!),
//         boxShadow: [
//           BoxShadow(
//             color: ColorConstant.grey.withValues(alpha:0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const TText(
//             'Pending Checklist Initializations',
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: ColorConstant.black,
//             ),
//           ),
//           const SizedBox(height: 20),
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: ColorConstant.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: ColorConstant.blue, width: 2),
//             ),
//             child: Column(
//               children: [
//                 const TText(
//                   'Pending Checklist Inits',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: ColorConstant.grey,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Obx(() => TText(
//                       '${controller.pendingChecklistInits.value}',
//                       style: const TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: ColorConstant.black,
//                       ),
//                     )),
//               ],
//             ),
//           ),
//           const SizedBox(height: 12),
//           Align(
//             alignment: Alignment.centerRight,
//             child: Obx(() => ElevatedButton.icon(
//                   onPressed: controller.pendingChecklistInits.value > 0
//                       ? controller.syncPendingInitializations
//                       : null,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: ColorConstant.primary,
//                     disabledBackgroundColor: ColorConstant.grey.withValues(alpha:0.3),
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                   icon: const Icon(Icons.sync, color: Colors.white, size: 18),
//                   label: const TText(
//                     'Sync Pending',
//                     style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//                   ),
//                 )),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDownloadingCard() {
//     return Obx(() => Container(
//           margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: ColorConstant.white,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: Colors.grey[300]!),
//             boxShadow: [
//               BoxShadow(
//                 color: ColorConstant.grey.withValues(alpha:0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: ColorConstant.primary.withValues(alpha:0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.download,
//                   color: ColorConstant.primary,
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TText(
//                       controller.downloadText.value,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: ColorConstant.black,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     TText(
//                       '5/13 downloading',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: ColorConstant.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     TText(
//                       controller.downloadDate.value,
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: ColorConstant.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Column(
//                 children: [
//                   SizedBox(
//                     width: 40,
//                     height: 40,
//                     child: Stack(
//                       children: [
//                         CircularProgressIndicator(
//                           value: controller.downloadProgress.value,
//                           strokeWidth: 4,
//                           backgroundColor: ColorConstant.grey.withValues(alpha:0.3),
//                           valueColor: const AlwaysStoppedAnimation<Color>(
//                               ColorConstant.red),
//                         ),
//                         Center(
//                           child: TText(
//                             '${(controller.downloadProgress.value * 100).toInt()}%',
//                             style: const TextStyle(
//                               fontSize: 10,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         onPressed: controller.isDownloading.value
//                             ? controller.pauseDownload
//                             : controller.resumeDownload,
//                         icon: Icon(
//                           controller.isDownloading.value
//                               ? Icons.pause
//                               : Icons.play_arrow,
//                           color: ColorConstant.primary,
//                           size: 20,
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: controller.cancelDownload,
//                         icon: const Icon(
//                           Icons.stop,
//                           color: ColorConstant.red,
//                           size: 20,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ));
//   }
//
//   Widget _buildUploadedObservationsCard() {
//     return Obx(() => Container(
//           margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: ColorConstant.white,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: Colors.grey[300]!),
//             boxShadow: [
//               BoxShadow(
//                 color: ColorConstant.grey.withValues(alpha:0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: ColorConstant.green.withValues(alpha:0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.upload,
//                   color: ColorConstant.green,
//                   size: 24,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const TText(
//                       'Uploaded Observations',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: ColorConstant.black,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     TText(
//                       'Observations Completed: ${controller.uploadedObservations.value}',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: ColorConstant.grey,
//                       ),
//                     ),
//                     TText(
//                       'Failed: ${controller.failedObservations.value}',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: ColorConstant.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     TText(
//                       controller.uploadDate.value,
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: ColorConstant.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Column(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: controller.isUploadComplete.value
//                           ? ColorConstant.green.withValues(alpha:0.1)
//                           : ColorConstant.grey.withValues(alpha:0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       controller.isUploadComplete.value
//                           ? Icons.check
//                           : Icons.schedule,
//                       color: controller.isUploadComplete.value
//                           ? ColorConstant.green
//                           : ColorConstant.grey,
//                       size: 24,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   ElevatedButton(
//                     onPressed: controller.uploadData,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: ColorConstant.primary,
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 8),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     child: const TText(
//                       'Upload',
//                       style: TextStyle(
//                         color: ColorConstant.white,
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ));
//   }
//
//   Widget _buildDownloadItemsList() {
//     return Obx(() => Column(
//           children: controller.downloadItems.map((item) {
//             return Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: ColorConstant.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey[300]!),
//                 boxShadow: [
//                   BoxShadow(
//                     color: ColorConstant.grey.withValues(alpha:0.1),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: ColorConstant.primary.withValues(alpha:0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(
//                       Icons.folder,
//                       color: ColorConstant.primary,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         TText(
//                           item['name'],
//                           style: const TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         TText(
//                           '${item['current']}/${item['total']} items',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: ColorConstant.grey,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         LinearProgressIndicator(
//                           value: item['progress'] / 100,
//                           backgroundColor: ColorConstant.grey.withValues(alpha:0.3),
//                           valueColor: const AlwaysStoppedAnimation<Color>(
//                               ColorConstant.primary),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Column(
//                     children: [
//                       TText(
//                         '${item['progress'].toInt()}%',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       ElevatedButton(
//                         onPressed: () => controller.startDownload(item['name']),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: ColorConstant.primary,
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 6),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(15),
//                           ),
//                         ),
//                         child: const TText(
//                           'Download',
//                           style: TextStyle(
//                             color: ColorConstant.white,
//                             fontSize: 10,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ));
//   }
//
//   Widget _buildUploadItemsList() {
//     return Obx(() => Column(
//           children: controller.uploadItems.map((item) {
//             return Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: ColorConstant.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey[300]!),
//                 boxShadow: [
//                   BoxShadow(
//                     color: ColorConstant.grey.withValues(alpha:0.1),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(item['status']).withValues(alpha:0.1),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       _getStatusIcon(item['status']),
//                       color: _getStatusColor(item['status']),
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         TText(
//                           item['name'],
//                           style: const TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         TText(
//                           'Completed: ${item['count']}, Failed: ${item['failed']}',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: ColorConstant.grey,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         TText(
//                           item['date'],
//                           style: TextStyle(
//                             fontSize: 10,
//                             color: ColorConstant.grey,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(item['status']).withValues(alpha:0.1),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: TText(
//                       item['status'].toUpperCase(),
//                       style: TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.bold,
//                         color: _getStatusColor(item['status']),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ));
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'success':
//         return ColorConstant.green;
//       case 'partial':
//         return ColorConstant.orange;
//       case 'failed':
//         return ColorConstant.red;
//       default:
//         return ColorConstant.grey;
//     }
//   }
//
//   IconData _getStatusIcon(String status) {
//     switch (status.toLowerCase()) {
//       case 'success':
//         return Icons.check_circle;
//       case 'partial':
//         return Icons.warning;
//       case 'failed':
//         return Icons.error;
//       default:
//         return Icons.info;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: ColorConstant.white,
//         elevation: 0,
//         leading: IconButton(
//           onPressed: () => Get.back(),
//           icon: const Icon(Icons.arrow_back, color: ColorConstant.black),
//         ),
//         title: const TText(
//           'Upload/Download',
//           style: TextStyle(
//             color: ColorConstant.black,
//             fontWeight: FontWeight.bold,
//             fontSize: 18,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: Container(
//         color: Colors.grey[50],
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(vertical: 8),
//           child: Column(
//             children: [
//               _buildOfflineCountsCard(),
//               Obx(() => controller.showDemoSections.value
//                   ? _buildDownloadingCard()
//                   : const SizedBox.shrink()),
//               Obx(() => controller.showDemoSections.value
//                   ? _buildUploadedObservationsCard()
//                   : const SizedBox.shrink()),
//               const SizedBox(height: 16),
//               Obx(() => controller.showDemoSections.value
//                   ? const Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 16),
//                       child: TText(
//                         'Download Queue',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: ColorConstant.black,
//                         ),
//                       ),
//                     )
//                   : const SizedBox.shrink()),
//               Obx(() => controller.showDemoSections.value
//                   ? _buildDownloadItemsList()
//                   : const SizedBox.shrink()),
//               const SizedBox(height: 16),
//               Obx(() => controller.showDemoSections.value
//                   ? const Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 16),
//                       child: TText(
//                         'Upload History',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: ColorConstant.black,
//                         ),
//                       ),
//                     )
//                   : const SizedBox.shrink()),
//               Obx(() => controller.showDemoSections.value
//                   ? _buildUploadItemsList()
//                   : const SizedBox.shrink()),
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
