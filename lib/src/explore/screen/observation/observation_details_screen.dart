// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../widget/custom_text_t.dart';
import 'observation_controller.dart';
import 'observation_model.dart';

class ObservationDetailsScreen extends StatelessWidget {
  final ObservationModel observation;

  const ObservationDetailsScreen({super.key, required this.observation});

  @override
  Widget build(BuildContext context) {
    final ObservationController controller = Get.find();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Observation Details",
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
            icon: Icon(Icons.edit, color: ColorConstant.white),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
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
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ColorConstant.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withValues(alpha: 0.1),
                            spreadRadius: 1,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.search_rounded,
                                  color: ColorConstant.primary, size: 24),
                              SizedBox(width: 8),
                              TText(
                                '#${observation.id}',
                                style: TextStyle(
                                  fontFamily: "Inter",
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ColorConstant.primary,
                                ),
                              ),
                              Spacer(),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: controller
                                      .getStatusColor(observation.status),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: TText(
                                  observation.statusString,
                                  style: TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 11,
                                    color: ColorConstant.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: controller
                                      .getPriorityColor(observation.priority),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: TText(
                                  observation.priorityString,
                                  style: TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 11,
                                    color: ColorConstant.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          TText(
                            observation.title,
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: ColorConstant.black,
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.location_on,
                                  size: 16, color: Colors.grey[600]),
                              SizedBox(width: 4),
                              Expanded(
                                child: TText(
                                  observation.location,
                                  style: TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoItem(
                                  'Date',
                                  '${observation.date.day}/${observation.date.month}/${observation.date.year}',
                                ),
                              ),
                              Expanded(
                                child: _buildInfoItem(
                                    'Type', observation.typeString),
                              ),
                              Expanded(
                                child: _buildInfoItem('Assigned To',
                                    observation.assignedTo ?? 'NA'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
              Container(
                color: ColorConstant.white,
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionCard(
                      'Details',
                      [
                        _buildDetailRow('Activity', observation.activity),
                        _buildDetailRow(
                            'Group of Assets', observation.groupOfAssets),
                        _buildDetailRow('Category', observation.category),
                        _buildDetailRow('Assets/Sub Category',
                            observation.assetSubCategory),
                        _buildDetailRow(
                            'Contractor', observation.contractor ?? 'NA'),
                        _buildDetailRow(
                            'Site Engineer', observation.siteEngineer ?? 'NA'),
                        _buildDetailRow('Tag', observation.tag),
                        _buildDetailRow('Compliance Required',
                            observation.complianceRequired ? 'Yes' : 'No'),
                      ],
                    ),
                    SizedBox(height: 16),
                    _buildSectionCard(
                      'Photos',
                      [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TText(
                            'No Images Available',
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    _buildSectionCard(
                      'Comments',
                      [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: TextField(
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    hintText: 'Leave a comment...',
                                    hintStyle: TextStyle(
                                      fontFamily: "Inter",
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(12),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(right: 8, top: 8),
                                child: InkWell(
                                  onTap: () {
                                    // Handle post comment action
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: ColorConstant.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.send,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TText(
          label,
          style: TextStyle(
            fontFamily: "Inter",
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4),
        TText(
          value,
          style: TextStyle(
            fontFamily: "Inter",
            fontSize: 12,
            color: ColorConstant.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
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
            width: 130,
            child: TText(
              label,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TText(
            ": ",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: TText(
              value,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 13,
                color: ColorConstant.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
