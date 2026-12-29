// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'safety_observation_controller.dart';
import 'safety_observation_model.dart';

class SafetyObservationDetailsScreen extends StatelessWidget {
  final SafetyObservationModel observation;

  const SafetyObservationDetailsScreen({
    super.key,
    required this.observation,
  });

  @override
  Widget build(BuildContext context) {
    final SafetyObservationController controller =
        Get.find<SafetyObservationController>();
    final padding = MediaQuery.of(context).size.width * 0.04;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Observation Details",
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
                height: screenHeight * 0.3,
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
                      // Warning Icon and ID Row
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.warning,
                              color: Colors.orange[600],
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: TText(
                              observation.id,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 16,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TText(
                            "Level 1",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      // Observation Title
                      TText(
                        observation.title,
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12),
                      // Status and Priority Badges Row
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: controller
                                  .getStatusColor(observation.status)
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: TText(
                              observation.status,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: controller
                                  .getPriorityColor(observation.priority)
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: TText(
                              "${observation.priority} Priority",
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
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
                    // Observation Details Card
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
                            "Observation Details",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.calendar_today,
                            title: "Date Observed",
                            value: observation.date,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.access_time,
                            title: "Time Observed",
                            value: observation.time,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.location_on,
                            title: "Location",
                            value: "Site Area - Block A",
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Description Card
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
                            "Description",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 12),
                          TText(
                            "Safety concern observed during routine inspection. Workers not following proper safety protocols. Immediate attention required to prevent potential incidents.",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 14,
                              color: Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Assignment Information Card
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
                            "Assignment Details",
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
                            title: "Assigned By",
                            value: "Safety Officer",
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.person_outline,
                            title: "Assigned To",
                            value: "Site Supervisor",
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.schedule,
                            title: "Due Date",
                            value: "25/08/2025",
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Risk Assessment Card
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
                            "Risk Assessment",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.flag,
                            title: "Risk Level",
                            value: observation.priority,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.category,
                            title: "Category",
                            value: "Safety Violation",
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.trending_up,
                            title: "Potential Impact",
                            value: "Injury Risk",
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Action Buttons
                    // Column(
                    //   children: [
                    //     // Primary Action Button
                    //     Container(
                    //       width: double.infinity,
                    //       height: 50,
                    //       decoration: BoxDecoration(
                    //         gradient: LinearGradient(
                    //           colors: [ColorConstant.primary, ColorConstant.primary.withValues(alpha:0.8)],
                    //         ),
                    //         borderRadius: BorderRadius.circular(12),
                    //       ),
                    //       child: ElevatedButton.icon(
                    //         onPressed: () {
                    //           Get.snackbar(
                    //             'Status Updated',
                    //             'Updating observation status for ${observation.id}',
                    //             backgroundColor: ColorConstant.primary,
                    //             colorText: Colors.white,
                    //           );
                    //         },
                    //         style: ElevatedButton.styleFrom(
                    //           backgroundColor: Colors.transparent,
                    //           shadowColor: Colors.transparent,
                    //           shape: RoundedRectangleBorder(
                    //             borderRadius: BorderRadius.circular(12),
                    //           ),
                    //         ),
                    //         icon: Icon(
                    //           Icons.update,
                    //           color: Colors.white,
                    //           size: 20,
                    //         ),
                    //         label: TText(
                    //           "Update Status",
                    //           style: TextStyle(
                    //             fontFamily: "Inter",
                    //             fontSize: 16,
                    //             fontWeight: FontWeight.w600,
                    //             color: Colors.white,
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //
                    //     SizedBox(height: 12),
                    //
                    //     // Secondary Action Buttons Row
                    //     Row(
                    //       children: [
                    //         Expanded(
                    //           child: Container(
                    //             height: 50,
                    //             decoration: BoxDecoration(
                    //               color: ColorConstant.white,
                    //               borderRadius: BorderRadius.circular(12),
                    //               border: Border.all(color: ColorConstant.primary),
                    //             ),
                    //             child: TextButton.icon(
                    //               onPressed: () {
                    //                 Get.snackbar(
                    //                   'Add Action',
                    //                   'Adding corrective action for ${observation.id}',
                    //                   backgroundColor: ColorConstant.primary,
                    //                   colorText: Colors.white,
                    //                 );
                    //               },
                    //               icon: Icon(
                    //                 Icons.add_task,
                    //                 color: ColorConstant.primary,
                    //                 size: 18,
                    //               ),
                    //               label: TText(
                    //                 "Add Action",
                    //                 style: TextStyle(
                    //                   fontFamily: "Inter",
                    //                   fontSize: 14,
                    //                   fontWeight: FontWeight.w600,
                    //                   color: ColorConstant.primary,
                    //                 ),
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //         SizedBox(width: 12),
                    //         Expanded(
                    //           child: Container(
                    //             height: 50,
                    //             decoration: BoxDecoration(
                    //               color: ColorConstant.white,
                    //               borderRadius: BorderRadius.circular(12),
                    //               border: Border.all(color: ColorConstant.primary),
                    //             ),
                    //             child: TextButton.icon(
                    //               onPressed: () {
                    //                 Get.snackbar(
                    //                   'Share Observation',
                    //                   'Sharing observation ${observation.id}',
                    //                   backgroundColor: ColorConstant.primary,
                    //                   colorText: Colors.white,
                    //                 );
                    //               },
                    //               icon: Icon(
                    //                 Icons.share,
                    //                 color: ColorConstant.primary,
                    //                 size: 18,
                    //               ),
                    //               label: TText(
                    //                 "Share",
                    //                 style: TextStyle(
                    //                   fontFamily: "Inter",
                    //                   fontSize: 14,
                    //                   fontWeight: FontWeight.w600,
                    //                   color: ColorConstant.primary,
                    //                 ),
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //       ],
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
