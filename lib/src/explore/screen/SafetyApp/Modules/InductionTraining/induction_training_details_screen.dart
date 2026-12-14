// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'induction_training_controller.dart';
import 'induction_training_model.dart';

class InductionTrainingDetailsScreen extends StatelessWidget {
  final InductionTrainingModel trainee;

  const InductionTrainingDetailsScreen({
    super.key,
    required this.trainee,
  });

  @override
  Widget build(BuildContext context) {
    final InductionTrainingController controller =
        Get.find<InductionTrainingController>();
    final padding = MediaQuery.of(context).size.width * 0.04;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Induction Details",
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
                      // Profile section with avatar and basic info
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.2),
                            backgroundImage: trainee.profileImage != null
                                ? AssetImage(trainee.profileImage!)
                                : null,
                            child: trainee.profileImage == null
                                ? Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 40,
                                  )
                                : null,
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Trainee Name
                                TText(
                                  trainee.name,
                                  style: TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                // Role Badge
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: controller
                                        .getRoleColor(trainee.role)
                                        .withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: TText(
                                    trainee.role,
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
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      // Trainee ID
                      TText(
                        "ID: ${trainee.id}",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 16,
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
                    // Schedule Information Card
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
                            "Schedule Information",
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
                            title: "Date",
                            value: trainee.date,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.access_time,
                            title: "Scheduled Time",
                            value: trainee.formattedTime,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.school,
                            title: "Training Type",
                            value: "Safety Induction",
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Status Information Card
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
                            "Training Status",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.info_outline,
                            title: "Current Status",
                            value: trainee.status,
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.location_on,
                            title: "Training Venue",
                            value: "Conference Room A",
                          ),
                          SizedBox(height: 16),
                          _buildDetailRow(
                            icon: Icons.person,
                            title: "Trainer",
                            value: "Safety Officer",
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    // Training Modules Card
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
                            "Training Modules",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 12),
                          ...[
                            'Safety Protocols',
                            'Emergency Procedures',
                            'PPE Guidelines',
                            'Site Rules & Regulations'
                          ].map(
                            (module) => Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: ColorConstant.primary,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  TText(
                                    module,
                                    style: TextStyle(
                                      fontFamily: "Inter",
                                      fontSize: 14,
                                      color: Colors.grey[700],
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                    //             'Training Started',
                    //             'Starting induction training for ${trainee.name}',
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
                    //           Icons.play_arrow,
                    //           color: Colors.white,
                    //           size: 20,
                    //         ),
                    //         label: TText(
                    //           "Start Training",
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
                    //                   'Reschedule',
                    //                   'Rescheduling training for ${trainee.name}',
                    //                   backgroundColor: ColorConstant.primary,
                    //                   colorText: Colors.white,
                    //                 );
                    //               },
                    //               icon: Icon(
                    //                 Icons.schedule,
                    //                 color: ColorConstant.primary,
                    //                 size: 18,
                    //               ),
                    //               label: TText(
                    //                 "Reschedule",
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
                    //                   'Contact',
                    //                   'Contacting ${trainee.name}',
                    //                   backgroundColor: ColorConstant.primary,
                    //                   colorText: Colors.white,
                    //                 );
                    //               },
                    //               icon: Icon(
                    //                 Icons.phone,
                    //                 color: ColorConstant.primary,
                    //                 size: 18,
                    //               ),
                    //               label: TText(
                    //                 "Contact",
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
