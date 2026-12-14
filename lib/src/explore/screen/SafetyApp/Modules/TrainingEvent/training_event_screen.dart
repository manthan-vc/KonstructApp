// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'CreateTBT/create_toolbox_training_screen.dart';
import 'CreateTrainingEvents/create_training_event_screen.dart';
import 'training_event_controller.dart';
import 'training_event_model.dart';

class TrainingEventScreen extends StatelessWidget {
  const TrainingEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TrainingEventController controller =
        Get.put(TrainingEventController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: TText(
            "Trainings and Events",
            style: const TextStyle(
              color: Colors.white,
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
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
              // Header with gradient background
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
                    // Main Tab Bar
                    Container(
                      height: 40,
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TabBar(
                        onTap: (index) {
                          String tabName =
                              ["TBT Training", "Training & Events"][index];
                          controller.updateSelectedTab(tabName);
                        },
                        indicator: BoxDecoration(
                          color: ColorConstant.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: "Inter",
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFamily: "Inter",
                        ),
                        tabs: [
                          Tab(text: "TBT Training"),
                          Tab(text: "Training & Events"),
                        ],
                      ),
                    ),
                    SizedBox(height: 15),
                    // Filter TabBar - Now using proper TabBar
                    DefaultTabController(
                      length: 3,
                      child: Container(
                        height: 40,
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: ColorConstant.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: TabBar(
                          onTap: (index) {
                            String filterName =
                                ["All", "Maker", "Reviewer"][index];
                            controller.updateFilter(filterName);
                          },
                          indicator: BoxDecoration(
                            color: ColorConstant.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelColor: ColorConstant.white,
                          unselectedLabelColor: Colors.grey[700],
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Inter",
                          ),
                          unselectedLabelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Inter",
                          ),
                          tabs: [
                            Tab(text: "All"),
                            Tab(text: "Maker"),
                            Tab(text: "Reviewer"),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    // Search and Filter row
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
                              onChanged: controller.updateSearchQuery,
                              decoration: InputDecoration(
                                prefixIcon:
                                    Icon(Icons.search, color: Colors.grey[600]),
                                hintText: 'Search',
                                hintStyle: TextStyle(
                                  color: Colors.grey[600],
                                  fontFamily: "Inter",
                                ),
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
                                fontFamily: "Inter",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
              // List of events
              Expanded(
                child: Container(
                  color: ColorConstant.white,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (controller.filteredEvents.isEmpty) {
                      return Center(
                        child: TText(
                          'No trainings or events found',
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        controller.refreshData();
                      },
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: padding),
                        itemCount: controller.filteredEvents.length,
                        itemBuilder: (context, index) {
                          final event = controller.filteredEvents[index];
                          return _buildEventCard(event, controller);
                        },
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        // FloatingActionButton - Proper Obx usage
        floatingActionButton: Obx(() {
          // Explicitly access the observable to trigger updates
          final tabValue = controller.selectedTab.value;
          return FloatingActionButton(
            onPressed: () {
              if (tabValue == "TBT Training") {
                // Navigate to Create Toolbox Training Screen
                Get.to(() => const CreateToolboxTrainingScreen(),
                    transition: Transition.cupertino);
              } else {
                // Navigate to Create Training Event Screen
                Get.to(() => const CreateTrainingEventScreen(),
                    transition: Transition.cupertino);
              }
            },
            child: Icon(Icons.add, color: Colors.white),
            backgroundColor: ColorConstant.primary,
          );
        }),
      ),
    );
  }

  Widget _buildEventCard(
      TrainingEventModel event, TrainingEventController controller) {
    return GestureDetector(
      onTap: () => controller.onEventSelected(event),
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
                Expanded(
                  child: TText(
                    event.title,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ColorConstant.black,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: controller
                        .getStatusColor(event.status)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TText(
                    event.status,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 10,
                      color: controller.getStatusColor(event.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Obx(() {
              if (controller.selectedFilter.value == 'Maker' ||
                  controller.selectedFilter.value == 'All') {
                return TText(
                  "Maker : ${event.maker}",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                );
              }
              if (controller.selectedFilter.value == 'Reviewer') {
                return TText(
                  "Reviewer : ${event.reviewer}",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                );
              }
              return SizedBox.shrink();
            }),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                TText(
                  event.date,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(width: 16),
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                TText(
                  event.time,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(width: 16),
                Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                TText(
                  event.location,
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 12,
                    color: Colors.grey[600],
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
