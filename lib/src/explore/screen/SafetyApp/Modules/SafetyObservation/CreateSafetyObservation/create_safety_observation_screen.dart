// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'create_safety_observation_controller.dart';

class CreateSafetyObservationScreen extends StatelessWidget {
  const CreateSafetyObservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateSafetyObservationController controller =
        Get.put(CreateSafetyObservationController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          "Safety Observation",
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
                  TText(
                    "Fill out the required details below",
                    style: TextStyle(
                      color: ColorConstant.white.withValues(alpha: 0.8),
                      fontFamily: "Inter",
                      fontSize: 14,
                      // fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  TText(
                    "",
                    style: TextStyle(
                      color: ColorConstant.white.withValues(alpha: 0.8),
                      fontFamily: "Inter",
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
            // Form Content
            Expanded(
              child: Container(
                color: ColorConstant.white,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(padding),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Photos/Video Section
                        _buildSectionCard(
                          title: "Photos/Video*",
                          child: _buildPhotoVideoSection(controller),
                        ),
                        SizedBox(height: 16),

                        // Type Section
                        _buildSectionCard(
                          title: "Type",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.type,
                            items: controller.typeOptions,
                            hintText: "Select Type",
                            onChanged: controller.setType,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Category Section
                        _buildSectionCard(
                          title: "Category",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.category,
                            items: controller.categoryOptions,
                            hintText: "Select Category",
                            onChanged: controller.setCategory,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Enter Details Section
                        _buildSectionCard(
                          title: "Enter Details",
                          child: _buildTextField(
                            controller: controller.detailsController,
                            hintText: "Enter Details",
                            maxLines: 4,
                            maxLength: 300,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Recommendation Section
                        _buildSectionCard(
                          title: "Recommendation",
                          child: _buildTextField(
                            controller: controller.recommendationController,
                            hintText: "Enter Recommendation",
                            maxLines: 4,
                            maxLength: 300,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Location of Breach Section
                        _buildSectionCard(
                          title: "Location of Breach*",
                          child: _buildTextField(
                            controller: controller.locationController,
                            hintText: "Location of Breach",
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Location is required';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(height: 16),

                        // Risk Level Section
                        _buildSectionCard(
                          title: "Risk level*",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.riskLevel,
                            items: controller.riskLevelOptions,
                            hintText: "Select Risk level",
                            onChanged: controller.setRiskLevel,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Turn Around Time Section
                        _buildSectionCard(
                          title: "Turn Around Time*",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.turnAroundTime,
                            items: controller.turnAroundTimeOptions,
                            hintText: "Select Turn Around Time",
                            onChanged: controller.setTurnAroundTime,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Source of Observation Section
                        _buildSectionCard(
                          title: "Source of Observation",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.sourceObservation,
                            items: controller.sourceObservationOptions,
                            hintText: "Select Source of Observation",
                            onChanged: controller.setSourceObservation,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Main Area of Observation Section
                        _buildSectionCard(
                          title: "Main Area of Observation",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.mainAreaObservation,
                            items: controller.mainAreaObservationOptions,
                            hintText: "Select Main Area",
                            onChanged: controller.setMainAreaObservation,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Sub Area of Observation Section
                        _buildSectionCard(
                          title: "Sub Area of Observation",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.subAreaObservation,
                            items: controller.subAreaObservationOptions,
                            hintText: "Select Sub Area",
                            onChanged: controller.setSubAreaObservation,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Select Assignee Section
                        _buildSectionCard(
                          title: "Select Assignee*",
                          child: _buildPersonSection(
                            controller: controller,
                            addButtonText: "ADD ASSIGNEE",
                            onAdd: controller.addAssignee,
                            items: controller.assignees,
                            onRemove: controller.removeAssignee,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Select Informed People Section
                        _buildSectionCard(
                          title: "Select Informed People",
                          child: _buildPersonSection(
                            controller: controller,
                            addButtonText: "ADD INFORMED PEOPLE",
                            onAdd: controller.addInformedPeople,
                            items: controller.informedPeople,
                            onRemove: controller.removeInformedPeople,
                          ),
                        ),
                        SizedBox(height: 16),

                        // Select Involved Person Section
                        _buildSectionCard(
                          title: "Select Involved Person",
                          child: _buildPersonSection(
                            controller: controller,
                            addButtonText: "ADD INVOLVED PERSON",
                            onAdd: controller.addInvolvedPerson,
                            items: controller.involvedPersons,
                            onRemove: controller.removeInvolvedPerson,
                          ),
                        ),
                        SizedBox(height: 32),

                        // Submit Button
                        Obx(() => SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.submitSafetyObservation,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorConstant.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: controller.isLoading.value
                                    ? CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                ColorConstant.white),
                                      )
                                    : TText(
                                        "Submit Observation",
                                        style: TextStyle(
                                          color: ColorConstant.white,
                                          fontFamily: "Inter",
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            )),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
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
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ColorConstant.black,
            ),
          ),
          SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildPhotoVideoSection(CreateSafetyObservationController controller) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              height: 80,
              width: 80,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: InkWell(
                onTap: controller.addPhotosVideos,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt, color: Colors.grey[600], size: 24),
                    SizedBox(height: 4),
                    TText(
                      "Maximum 5 files (Photos) 1 Video",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 8,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 12),
            Obx(() => controller.mediaFiles.isNotEmpty
                ? Expanded(
                    child: TText(
                      "${controller.mediaFiles.length} file(s) selected",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 12,
                        color: ColorConstant.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : SizedBox.shrink()),
          ],
        ),
        // Display selected media files
        Obx(() => controller.mediaFiles.isNotEmpty
            ? Column(
                children: [
                  SizedBox(height: 12),
                  ...controller.mediaFiles.asMap().entries.map((entry) {
                    int index = entry.key;
                    String file = entry.value;
                    return Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            file.contains('photo')
                                ? Icons.image
                                : Icons.videocam,
                            color: ColorConstant.primary,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TText(
                              file,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => controller.removeMediaFile(index),
                            child: Icon(
                              Icons.close,
                              color: Colors.red,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              )
            : SizedBox.shrink()),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: Colors.grey[600],
          fontFamily: "Inter",
          fontSize: 14,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: ColorConstant.primary),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        counterStyle: TextStyle(
          fontFamily: "Inter",
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required CreateSafetyObservationController controller,
    required RxString value,
    required List<String> items,
    required String hintText,
    required Function(String?) onChanged,
  }) {
    return Obx(() => DropdownButtonFormField<String>(
          value: value.value.isEmpty ? null : value.value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: TText(
                item,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.grey[600],
              fontFamily: "Inter",
              fontSize: 14,
            ),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: ColorConstant.primary),
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ));
  }

  Widget _buildPersonSection({
    required CreateSafetyObservationController controller,
    required String addButtonText,
    required VoidCallback onAdd,
    required RxList<String> items,
    required Function(int) onRemove,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onAdd,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: ColorConstant.primary.withValues(alpha: 0.3)),
            ),
            child: Center(
              child: TText(
                addButtonText,
                style: TextStyle(
                  color: ColorConstant.primary,
                  fontFamily: "Inter",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
        // Display added items
        Obx(() => items.isNotEmpty
            ? Column(
                children: [
                  SizedBox(height: 12),
                  ...items.asMap().entries.map((entry) {
                    int index = entry.key;
                    String person = entry.value;
                    return Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person,
                            color: ColorConstant.primary,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: TText(
                              person,
                              style: TextStyle(
                                fontFamily: "Inter",
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => onRemove(index),
                            child: Icon(
                              Icons.close,
                              color: Colors.red,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              )
            : SizedBox.shrink()),
      ],
    );
  }
}
