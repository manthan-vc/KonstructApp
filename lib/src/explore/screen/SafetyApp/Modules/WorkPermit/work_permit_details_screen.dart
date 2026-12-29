// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../widget/custom_text_t.dart';
import 'work_permit_controller.dart';
import 'work_permit_model.dart';

class WorkPermitDetailsScreen extends StatelessWidget {
  final WorkPermitModel permit;

  const WorkPermitDetailsScreen({super.key, required this.permit});

  @override
  Widget build(BuildContext context) {
    final WorkPermitController controller = Get.find<WorkPermitController>();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Work Permit Details",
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
                  // Permit Title and Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: TText(
                          '${permit.typeString} #${permit.id}',
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ColorConstant.white,
                          ),
                        ),
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: ColorConstant.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TText(
                          permit.statusString,
                          style: TextStyle(
                            fontFamily: "Inter",
                            fontSize: 12,
                            color: controller.getStatusColor(permit.status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),

                  // Basic Info Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.calendar_today,
                          title: "Date",
                          value:
                              "${permit.date.day}/${permit.date.month}/${permit.date.year}",
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.access_time,
                          title: "Duration",
                          value: "${permit.duration} hrs",
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),

            // Details Content
            Expanded(
              child: Container(
                color: ColorConstant.white,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Work Details Section
                      _buildSectionCard(
                        title: "Work Details",
                        children: [
                          _buildDetailRow("Contractor", permit.contractor),
                          _buildDetailRow("Location", permit.location),
                          _buildDetailRow("Description", permit.description),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Hazards Section
                      _buildSectionCard(
                        title: "Identified Hazards",
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.2)),
                            ),
                            child: TText(
                              permit.hazards,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 14,
                                color: Colors.red[700],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Safety Measures Section
                      _buildSectionCard(
                        title: "Safety Measures",
                        children: [
                          ...permit.safetyMeasures
                              .map(
                                (measure) => Padding(
                                  padding: EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: EdgeInsets.only(top: 6),
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: TText(
                                          measure,
                                          style: TextStyle(
                                            fontFamily: "Inter",
                                            fontSize: 14,
                                            color: ColorConstant.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ],
                      ),

                      SizedBox(height: 16),

                      // Approval Details Section
                      _buildSectionCard(
                        title: "Approval Details",
                        children: [
                          _buildDetailRow("Created By", permit.createdBy),
                          _buildDetailRow("Created Date",
                              "${permit.createdDate.day}/${permit.createdDate.month}/${permit.createdDate.year}"),
                          _buildDetailRow(
                              "Approved By", permit.approvedBy ?? "Pending"),
                          if (permit.approvalDate != null)
                            _buildDetailRow("Approval Date",
                                "${permit.approvalDate!.day}/${permit.approvalDate!.month}/${permit.approvalDate!.year}"),
                        ],
                      ),

                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Action Buttons
      // Action Buttons - Updated bottomNavigationBar section
      bottomNavigationBar: permit.status == WorkPermitStatus.pending
          ? Container(
              padding: EdgeInsets.all(padding),
              decoration: BoxDecoration(
                color: ColorConstant.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => controller.rejectWorkPermit(permit.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.close, size: 18),
                            SizedBox(width: 8),
                            TText(
                              "Reject",
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            controller.approveWorkPermit(permit.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check, size: 18),
                            SizedBox(width: 8),
                            TText(
                              "Approve",
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConstant.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: ColorConstant.primary),
          SizedBox(height: 4),
          TText(
            title,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2),
          TText(
            value,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 12,
              color: ColorConstant.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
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
          TText(
            title,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: TText(
              label,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TText(
            ": ",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: TText(
              value,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                color: ColorConstant.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
