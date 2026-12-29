// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/MIRForm/mir_form_screen.dart';
import '../../../widget/custom_text_t.dart';
import 'mir_detail_screen.dart';
import 'mir_model.dart';
import 'my_mirs_controller.dart';

class MyMirsScreen extends StatelessWidget {
  const MyMirsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MyMirsController controller = Get.put(MyMirsController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          'My MIRs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => controller.refreshMirs(),
            icon: Icon(Icons.refresh, color: ColorConstant.white),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              ColorConstant.primary,
              ColorConstant.primary.withOpacity(0.7),
              ColorConstant.white.withOpacity(0.9),
              ColorConstant.white,
            ],
            stops: const [0.0, 0.15, 0.3, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // // Search and Filter Section
              // Container(
              //   width: double.infinity,
              //   padding: EdgeInsets.all(padding),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       SizedBox(height: 15),
              //       Row(
              //         children: [
              //           Expanded(
              //             child: Container(
              //               decoration: BoxDecoration(
              //                 color: ColorConstant.white,
              //                 borderRadius: BorderRadius.circular(12),
              //                 boxShadow: [
              //                   BoxShadow(
              //                     color: Colors.black.withOpacity(0.1),
              //                     blurRadius: 8,
              //                     offset: Offset(0, 2),
              //                   ),
              //                 ],
              //               ),
              //               child: TextField(
              //                 decoration: InputDecoration(
              //                   prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
              //                   hintText: 'Search MIRs',
              //                   hintStyle: TextStyle(color: Colors.grey[600]),
              //                   border: InputBorder.none,
              //                   contentPadding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
              //                 ),
              //               ),
              //             ),
              //           ),
              //           SizedBox(width: padding * 0.5),
              //           Container(
              //             decoration: BoxDecoration(
              //               color: ColorConstant.white,
              //               borderRadius: BorderRadius.circular(12),
              //               border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              //               boxShadow: [
              //                 BoxShadow(
              //                   color: Colors.black.withOpacity(0.1),
              //                   blurRadius: 8,
              //                   offset: Offset(0, 2),
              //                 ),
              //               ],
              //             ),
              //             child: TextButton.icon(
              //               onPressed: () {},
              //               icon: Icon(Icons.tune, color: ColorConstant.primary),
              //               label: TText(
              //                 "Filter",
              //                 style: TextStyle(color: ColorConstant.primary),
              //               ),
              //             ),
              //           ),
              //         ],
              //       ),
              //       SizedBox(height: 20),
              //     ],
              //   ),
              // ),

              // List Section
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Colors.transparent),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.errorMessage.value.isNotEmpty) {
                      final isNoInternet = controller.errorMessage.value
                          .toLowerCase()
                          .contains('internet');
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isNoInternet
                                      ? Icons.wifi_off_rounded
                                      : Icons.error_outline_rounded,
                                  size: 48,
                                  color: Colors.red.shade400,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TText(
                                isNoInternet
                                    ? "No Internet Connection"
                                    : "Unable to load MIRs",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              TText(
                                controller.errorMessage.value,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: () => controller.refreshMirs(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorConstant.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                ),
                                label: const TText(
                                  'Retry',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (controller.mirs.isEmpty) {
                      return Center(
                        child: TText(
                          'No MIRs found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () => controller.refreshMirs(),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (scrollInfo) {
                          if (scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 200) {
                            controller.loadMoreMirs();
                          }
                          return false;
                        },
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: padding),
                          itemCount: controller.mirs.length +
                              (controller.isLoadingMore.value ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == controller.mirs.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                ),
                              );
                            }
                            return _mirCard(controller.mirs[index], controller);
                          },
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(
            () => MaterialInspectionReportScreen(),
            transition: Transition.cupertino,
          );
        },
        backgroundColor: ColorConstant.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _mirCard(MirModel mir, MyMirsController controller) {
    return GestureDetector(
      onTap: () => Get.to(() => MirDetailScreen(mirId: mir.id)),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.blue,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    TText(
                      (mir.mirNumber.isNotEmpty)
                          ? 'MIR No : ${mir.mirNumber}'
                          : 'MIR No : N/A',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(
                      int.parse(controller.getStatusColor(mir.status)),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TText(
                    mir.status,
                    style: TextStyle(
                      fontSize: 10,
                      color: ColorConstant.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            if (mir.materialName.isNotEmpty)
              TText(
                mir.materialName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                Expanded(
                  child: TText(
                    mir.location.isNotEmpty ? mir.location : 'Not specified',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TText(
                  'Date',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
                SizedBox(width: 40),
                TText(
                  'Created By',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TText(
                  controller.formatDate(mir.createdAt),
                  style: TextStyle(fontSize: 12, color: ColorConstant.black),
                ),
                SizedBox(width: 20),
                TText(
                  mir.createdByName,
                  style: TextStyle(fontSize: 12, color: ColorConstant.black),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
