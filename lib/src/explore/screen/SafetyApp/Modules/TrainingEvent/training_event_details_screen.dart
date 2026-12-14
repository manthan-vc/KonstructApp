// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'training_event_controller.dart';
import 'training_event_model.dart';

class TrainingEventDetailsScreen extends StatelessWidget {
  final TrainingEventModel event;

  const TrainingEventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    final TrainingEventController controller =
        Get.find<TrainingEventController>();
    final padding = MediaQuery.of(context).size.width * 0.04;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Training Details",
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
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with gradient background
              Container(
                width: double.infinity,
                height: screenHeight * 0.25,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [ColorConstant.primary, ColorConstant.white],
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Event Title
                      TText(
                        event.title,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      // Status Badge
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: controller
                              .getStatusColor(event.status)
                              .withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TText(
                          event.status,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      // Event ID
                      TText(
                        "ID: ${event.id}",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Details Section
              Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date, Time, Location Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.1)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            spreadRadius: 1,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            icon: Icons.calendar_today,
                            title: "Date",
                            value: event.date,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.access_time,
                            title: "Time",
                            value: event.time,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.location_on,
                            title: "Location",
                            value: event.location,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // People Information Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.1)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            spreadRadius: 1,
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TText(
                            "People",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.person,
                            title: "Maker",
                            value: event.maker,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.person_outline,
                            title: "Reviewer",
                            value: event.reviewer,
                          ),
                        ],
                      ),
                    ),

                    // SizedBox(height: 20),
                    //
                    // // Action Buttons
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: Container(
                    //         height: 50,
                    //         decoration: BoxDecoration(
                    //           gradient: LinearGradient(
                    //             colors: [ColorConstant.primary, ColorConstant.primary.withValues(alpha:0.8)],
                    //           ),
                    //           borderRadius: BorderRadius.circular(12),
                    //         ),
                    //         child: ElevatedButton(
                    //           onPressed: () {
                    //             // Handle edit action
                    //             Get.snackbar(
                    //               'Edit Event',
                    //               'Editing ${event.title}',
                    //               backgroundColor: ColorConstant.primary,
                    //               colorText: Colors.white,
                    //             );
                    //           },
                    //           style: ElevatedButton.styleFrom(
                    //             backgroundColor: Colors.transparent,
                    //             shadowColor: Colors.transparent,
                    //             shape: RoundedRectangleBorder(
                    //               borderRadius: BorderRadius.circular(12),
                    //             ),
                    //           ),
                    //           child: TText(
                    //             "Edit Event",
                    //             style: TextStyle(
                    //               fontFamily: "Inter",
                    //               fontSize: 16,
                    //               fontWeight: FontWeight.w600,
                    //               color: Colors.white,
                    //             ),
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //     SizedBox(width: 12),
                    //     Container(
                    //       height: 50,
                    //       width: 50,
                    //       decoration: BoxDecoration(
                    //         color: ColorConstant.white,
                    //         borderRadius: BorderRadius.circular(12),
                    //         border: Border.all(color: ColorConstant.primary),
                    //       ),
                    //       child: IconButton(
                    //         onPressed: () {
                    //           // Handle share action
                    //           Get.snackbar(
                    //             'Share Event',
                    //             'Sharing ${event.title}',
                    //             backgroundColor: ColorConstant.primary,
                    //             colorText: Colors.white,
                    //           );
                    //         },
                    //         icon: Icon(
                    //           Icons.share,
                    //           color: ColorConstant.primary,
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),

                    SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: ColorConstant.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: ColorConstant.primary,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TText(
                title,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              TText(
                value,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: ColorConstant.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
