// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'observation_controller.dart';
import 'observation_model.dart';

class ObservationScreen extends StatelessWidget {
  const ObservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ObservationController controller = Get.find<ObservationController>();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: Obx(() => TText(
                controller.selectedLocation.value,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: "Inter",
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              )),
          actions: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.more_vert, color: ColorConstant.white),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ColorConstant.primary, ColorConstant.white],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Container(
                    //   height: 40,
                    //   padding: EdgeInsets.all(4),
                    //   decoration: BoxDecoration(
                    //     color: ColorConstant.white,
                    //     borderRadius: BorderRadius.circular(25),
                    //   ),
                    //   child: TabBar(
                    //     onTap: (index) {
                    //       String filterName = ["All", "Pending", "Reopened", "Verified"][index];
                    //       controller.filterObservations(filterName);
                    //     },
                    //     indicator: BoxDecoration(
                    //       color: ColorConstant.primary,
                    //       borderRadius: BorderRadius.circular(20),
                    //     ),
                    //     indicatorSize: TabBarIndicatorSize.tab,
                    //     dividerColor: Colors.transparent,
                    //     labelColor: ColorConstant.white,
                    //     unselectedLabelColor: Colors.grey[700],
                    //     labelStyle: TextStyle(
                    //       fontSize: 12,
                    //       fontWeight: FontWeight.w500,
                    //       fontFamily: "Inter",
                    //     ),
                    //     tabs: [
                    //       Tab(text: "All"),
                    //       Tab(text: "Pending"),
                    //       Tab(text: "Reopened"),
                    //       Tab(text: "Verified"),
                    //     ],
                    //   ),
                    // ),
                    SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: ColorConstant.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextField(
                              controller: controller.searchController,
                              onChanged: controller.searchObservations,
                              decoration: InputDecoration(
                                prefixIcon:
                                    Icon(Icons.search, color: Colors.grey[600]),
                                hintText: 'Search',
                                hintStyle: TextStyle(
                                    color: Colors.grey[600],
                                    fontFamily: "Inter"),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 15, horizontal: 10),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: padding * 0.5),
                        Container(
                          decoration: BoxDecoration(
                            color: ColorConstant.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.3)),
                          ),
                          child: TextButton.icon(
                            onPressed: () {},
                            icon:
                                Icon(Icons.tune, color: ColorConstant.primary),
                            label: TText(
                              "Filter",
                              style: TextStyle(
                                  color: ColorConstant.primary,
                                  fontFamily: "Inter"),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  color: ColorConstant.white,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (controller.filteredObservations.isEmpty) {
                      return Center(
                        child: TText(
                          'No observations found',
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () async => controller.refreshData(),
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        itemCount: controller.filteredObservations.length,
                        itemBuilder: (context, index) {
                          return _observationCard(
                            controller.filteredObservations[index],
                            controller,
                          );
                        },
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          backgroundColor: ColorConstant.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _observationCard(
      ObservationModel obs, ObservationController controller) {
    return GestureDetector(
      onTap: () => controller.viewObservation(obs),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorConstant.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.05),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 1),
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
                    Icon(Icons.search_rounded, color: Colors.purple, size: 20),
                    SizedBox(width: 8),
                    TText(
                      '#${obs.id}',
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: controller.getStatusColor(obs.status),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TText(
                        obs.statusString,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 10,
                          color: ColorConstant.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: controller.getPriorityColor(obs.priority),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TText(
                        obs.priorityString,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 10,
                          color: ColorConstant.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            TText(
              obs.title,
              style: TextStyle(
                fontFamily: "Inter",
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
                    obs.location,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                TText(
                  obs.activity,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                TText(
                  'Date',
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(width: 60),
                TText(
                  'Type',
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(width: 80),
                TText(
                  'Assigned To',
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 10,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Row(
              children: [
                TText(
                  '${obs.date.day}/${obs.date.month}/${obs.date.year}',
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: ColorConstant.black,
                  ),
                ),
                SizedBox(width: 20),
                TText(
                  obs.typeString,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                TText(
                  obs.assignedTo ?? 'NA',
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: ColorConstant.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
