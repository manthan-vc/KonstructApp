// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'induction_training_controller.dart';
import 'induction_training_model.dart';

class InductionTrainingScreen extends StatelessWidget {
  const InductionTrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final InductionTrainingController controller =
        Get.put(InductionTrainingController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: ColorConstant.white,
        appBar: AppBar(
          iconTheme: IconThemeData(color: ColorConstant.white),
          backgroundColor: ColorConstant.primary,
          title: TText(
            "Induction Training",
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
                              ["All", "Inductees", "Bulk Induction"][index];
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
                          Tab(text: "Inductees"),
                          Tab(text: "Bulk Induction"),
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
              // List of trainees
              Expanded(
                child: Container(
                  color: ColorConstant.white,
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (controller.filteredTrainees.isEmpty) {
                      return Center(
                        child: TText(
                          'No trainees found',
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
                        itemCount: controller.filteredTrainees.length,
                        itemBuilder: (context, index) {
                          final trainee = controller.filteredTrainees[index];
                          return _buildTraineeCard(trainee, controller);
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
    );
  }

  Widget _buildTraineeCard(
      InductionTrainingModel trainee, InductionTrainingController controller) {
    return GestureDetector(
      onTap: () => controller.onTraineeSelected(trainee),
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
        child: Row(
          children: [
            // Profile Avatar
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.grey[300],
              backgroundImage: trainee.profileImage != null
                  ? AssetImage(trainee.profileImage!)
                  : null,
              child: trainee.profileImage == null
                  ? Icon(Icons.person, color: Colors.grey[600])
                  : null,
            ),
            SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and Time row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: TText(
                          trainee.name,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ColorConstant.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: controller
                              .getRoleColor(trainee.role)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: TText(
                          trainee.role,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 12,
                            color: controller.getRoleColor(trainee.role),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  // Time, Date and ID row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TText(
                        "${trainee.formattedTime} ${trainee.date}",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      TText(
                        trainee.id,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
