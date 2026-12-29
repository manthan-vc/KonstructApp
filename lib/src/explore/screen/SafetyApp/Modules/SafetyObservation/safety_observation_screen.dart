// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/SafetyObservation/CreateSafetyObservation/create_safety_observation_screen.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'safety_observation_controller.dart';
import 'safety_observation_model.dart';

class SafetyObservationScreen extends StatelessWidget {
  const SafetyObservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SafetyObservationController controller =
        Get.put(SafetyObservationController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: TText(
            "Safety Observation",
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
                    // Filter TabBar (styled to look like chips)
                    Container(
                      height: 40,
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: TabBar(
                        onTap: (index) {
                          String filterName =
                              ["All", "Assignor", "Assignee"][index];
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
                          Tab(text: "Assignor"),
                          Tab(text: "Assignee"),
                        ],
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
              // List of safety observations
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
                          'No safety observations found',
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
                        itemCount: controller.filteredObservations.length,
                        itemBuilder: (context, index) {
                          final observation =
                              controller.filteredObservations[index];
                          return _buildObservationCard(observation, controller);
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
          onPressed: () {
            Get.to(() => CreateSafetyObservationScreen(),
                transition: Transition.cupertino);
          },
          child: Icon(Icons.add),
          backgroundColor: ColorConstant.primary,
        ),
      ),
    );
  }

  Widget _buildObservationCard(SafetyObservationModel observation,
      SafetyObservationController controller) {
    return GestureDetector(
      onTap: () => controller.onObservationSelected(observation),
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
              children: [
                Icon(Icons.warning, size: 20, color: Colors.orange[600]),
                SizedBox(width: 8),
                Expanded(
                  child: TText(
                    observation.id,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                // Status and Priority badges
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: controller
                            .getStatusColor(observation.status)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: TText(
                        observation.status,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 10,
                          color: controller.getStatusColor(observation.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    TText(
                      "Level 1",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8),
            TText(
              observation.title,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ColorConstant.black,
              ),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 14, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    TText(
                      observation.date,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    TText(
                      observation.time,
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: controller
                        .getPriorityColor(observation.priority)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TText(
                    observation.priority,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 10,
                      color: controller.getPriorityColor(observation.priority),
                      fontWeight: FontWeight.w600,
                    ),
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
