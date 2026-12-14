// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/SafetyApp/Modules/WorkPermit/CreatePermit/craete_permit_screen.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'work_permit_controller.dart';
import 'work_permit_model.dart';

class WorkPermitScreen extends StatelessWidget {
  const WorkPermitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WorkPermitController controller = Get.put(WorkPermitController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: const TText(
            "Work Permits",
            style: TextStyle(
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
                              ["All", "Maker", "Checker", "Auditor"][index];
                          controller.filterWorkPermits(filterName);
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
                          Tab(text: "Checker"),
                          Tab(text: "Auditor"),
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
                              onChanged: controller.searchWorkPermits,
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
              // Work Permits List
              Expanded(
                child: Container(
                  color: ColorConstant.white,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (controller.filteredWorkPermits.isEmpty) {
                      return Center(
                        child: TText(
                          'No work permits found',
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
                        itemCount: controller.filteredWorkPermits.length,
                        itemBuilder: (context, index) {
                          final permit = controller.filteredWorkPermits[index];
                          return _workPermitCard(permit, controller);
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
            Get.to(() => CreatePermitScreen(),
                transition: Transition.cupertino);
          },
          backgroundColor: ColorConstant.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _workPermitCard(
      WorkPermitModel permit, WorkPermitController controller) {
    return GestureDetector(
      onTap: () => controller.viewWorkPermit(permit),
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
                    '${permit.typeString} #${permit.id}',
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
                        .getStatusColor(permit.status)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TText(
                    permit.statusString,
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 10,
                      color: controller.getStatusColor(permit.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            if (controller.selectedFilter.value == 'Maker' ||
                controller.selectedFilter.value == 'All')
              TText(
                "Created by: ${permit.createdBy}",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            if (controller.selectedFilter.value == 'Checker' ||
                controller.selectedFilter.value == 'Auditor')
              TText(
                "Approved by: ${permit.approvedBy ?? 'Pending'}",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            SizedBox(height: 8),
            TText(
              'Contractor: ${permit.contractor}',
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                SizedBox(width: 4),
                TText(
                  '${permit.date.day}/${permit.date.month}/${permit.date.year}',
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
                  permit.location,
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
                  '${permit.duration} hr',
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
