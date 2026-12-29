// lib/src/explore/my_wirs/my_wirs_screen.dart

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/myWIR/WIRForm/wir_form_screen.dart';
import '../../../widget/custom_text_t.dart';
import 'my_wirs_controller.dart';
import 'wir_detail_screen.dart';
import 'wir_model.dart';

class MyWirsScreen extends StatelessWidget {
  const MyWirsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final MyWirsController controller = Get.put(MyWirsController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          'My WIRs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: controller.refreshWirs,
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
            stops: [0.0, 0.15, 0.3, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Search and Filter Section
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: ColorConstant.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              decoration: InputDecoration(
                                prefixIcon:
                                    Icon(Icons.search, color: Colors.grey[600]),
                                hintText: 'Search WIRs...',
                                hintStyle: TextStyle(color: Colors.grey[600]),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                  horizontal: 10,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: padding * 0.5),
                        Container(
                          decoration: BoxDecoration(
                            color: ColorConstant.white,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: Colors.grey.withOpacity(0.3)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextButton.icon(
                            onPressed: () {},
                            icon:
                                Icon(Icons.tune, color: ColorConstant.primary),
                            label: TText(
                              'Filter',
                              style: TextStyle(color: ColorConstant.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              // List Section
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (controller.errorMessage.value.isNotEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                size: 60, color: Colors.red.shade300),
                            const SizedBox(height: 16),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: TText(
                                controller.errorMessage.value,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.red,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: controller.refreshWirs,
                              child: const TText('Retry'),
                            ),
                          ],
                        ),
                      );
                    }
                    if (controller.wirs.isEmpty) {
                      return Center(
                        child: TText(
                          'No WIRs found',
                          style:
                              TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: controller.refreshWirs,
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        itemCount: controller.wirs.length,
                        itemBuilder: (context, index) {
                          return wirCard(
                              controller.wirs[index], controller, padding);
                        },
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
          Get.to(() => WIRScreen(), transition: Transition.cupertino);
        },
        backgroundColor: ColorConstant.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget wirCard(WirModel wir, MyWirsController controller, double padding) {
    return GestureDetector(
      onTap: () => Get.to(() => WirDetailScreen(wirId: wir.id)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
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
                    Icon(Icons.construction, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    TText(
                      wir.inspectionRequestNo.isNotEmpty
                          ? 'WIR No: ${wir.inspectionRequestNo}'
                          : 'WIR No: N/A',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                //   decoration: BoxDecoration(
                //     color: Color(int.parse(controller.getStatusColor(wir.status))),
                //     borderRadius: BorderRadius.circular(12),
                //   ),
                //   child: TText(
                //     wir.status,
                //     style: const TextStyle(
                //       fontSize: 10,
                //       color: ColorConstant.white,
                //       fontWeight: FontWeight.w600,
                //     ),
                //   ),
                // ),
              ],
            ),
            const SizedBox(height: 8),
            if (wir.descriptionOfWork.isNotEmpty)
              TText(
                wir.descriptionOfWork,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: TText(
                    wir.locationGridlines.isNotEmpty
                        ? wir.locationGridlines
                        : 'Not specified',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            TText(
              wir.currentAssigneeName,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TText(
              wir.decisionDisplay,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TText('Date',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                const SizedBox(width: 40),
                TText('Created By',
                    style: TextStyle(fontSize: 10, color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                TText(
                  controller.formatDate(wir.createdAt),
                  style:
                      const TextStyle(fontSize: 12, color: ColorConstant.black),
                ),
                const SizedBox(width: 20),
                TText(
                  wir.createdByName,
                  style:
                      const TextStyle(fontSize: 12, color: ColorConstant.black),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
