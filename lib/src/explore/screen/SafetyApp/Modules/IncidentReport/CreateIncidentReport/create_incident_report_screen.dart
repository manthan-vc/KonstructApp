// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'create_incident_report_controller.dart';

class CreateIncidentReportScreen extends StatelessWidget {
  const CreateIncidentReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateIncidentReportController controller =
        Get.put(CreateIncidentReportController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: const TText(
          "Incident Report",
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
                        // Photos Section
                        _buildSectionCard(
                          title: "Photos*",
                          child: _buildPhotoSection(controller),
                        ),
                        SizedBox(height: 16),
                        // Date and Time Section
                        _buildSectionCard(
                          title: "Date and Time of Incident",
                          child: _buildDateTimeField(controller),
                        ),
                        SizedBox(height: 16),
                        // Work Activity
                        _buildSectionCard(
                          title: "Work Activity",
                          child: _buildTextField(
                            controller: controller.workActivityController,
                            hintText: "Work Activity",
                            maxLines: 3,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Brief Description
                        _buildSectionCard(
                          title: "Brief Description of Incident Report",
                          child: _buildTextField(
                            controller: controller.descriptionController,
                            hintText: "Brief Description of Incident Report",
                            maxLines: 4,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Date and Corrective Action
                        _buildSectionCard(
                          title: "Date and Corrective Action",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.correctiveAction,
                            items: controller.correctiveActionOptions,
                            hintText: "Select Corrective Action",
                            onChanged: controller.setCorrectiveAction,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Contractors Firms Involved
                        _buildSectionCard(
                          title: "Contractors Firms Involved",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.contractorFirm,
                            items: controller.contractorFirmOptions,
                            hintText: "Select Contractor Firm Name",
                            onChanged: controller.setContractorFirm,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Site Engineers Name
                        _buildSectionCard(
                          title: "Site Engineers Name",
                          child: _buildAddButton(
                            text: "Add Site Engineer",
                            onPressed: controller.addSiteEngineer,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Safety Incharge
                        _buildSectionCard(
                          title: "Safety Incharge",
                          child: _buildAddButton(
                            text: "Add Safety Incharge",
                            onPressed: controller.addSafetyIncharge,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Equipment Involved
                        _buildSectionCard(
                          title: "Equipment(s) Involved",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.equipment,
                            items: controller.equipmentOptions,
                            hintText: "Select Equipment Involved",
                            onChanged: controller.setEquipment,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Nature of Injury
                        _buildSectionCard(
                          title: "Nature of Injury",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.injuryNature,
                            items: controller.injuryNatureOptions,
                            hintText: "Select Nature of Injury",
                            onChanged: controller.setInjuryNature,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Types of Accident
                        _buildSectionCard(
                          title: "Types of Accident*",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.accidentType,
                            items: controller.accidentTypeOptions,
                            hintText: "Select Type of Accident",
                            onChanged: controller.setAccidentType,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Location of Incident
                        _buildSectionCard(
                          title: "Location of Incident*",
                          child: _buildTextField(
                            controller: controller.locationController,
                            hintText: "Location as Incident",
                            validator: (value) {
                              if (value?.isEmpty ?? true) {
                                return 'Location is required';
                              }
                              return null;
                            },
                          ),
                        ),
                        SizedBox(height: 16),
                        // Severity
                        _buildSectionCard(
                          title: "Severity*",
                          child: _buildDropdownField(
                            controller: controller,
                            value: controller.severity,
                            items: controller.severityOptions,
                            hintText: "Select Severity",
                            onChanged: controller.setSeverity,
                          ),
                        ),
                        SizedBox(height: 16),
                        // Select Injured People
                        _buildSectionCard(
                          title: "Select Injured People",
                          child: _buildAddButton(
                            text: "Add People",
                            onPressed: controller.addInjuredPeople,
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
                                    : controller.submitIncidentReport,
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
                                        "Submit Report",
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

  Widget _buildPhotoSection(CreateIncidentReportController controller) {
    return Row(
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
            onTap: controller.addPhotos,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, color: Colors.grey[600], size: 24),
                SizedBox(height: 4),
                TText(
                  "Maximum 10 photos",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 7,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 12),
        Obx(() => controller.photos.isNotEmpty
            ? Expanded(
                child: TText(
                  "${controller.photos.length} photo(s) selected",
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
    );
  }

  Widget _buildDateTimeField(CreateIncidentReportController controller) {
    return InkWell(
      onTap: controller.selectDateTime,
      child: Obx(() => Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                TText(
                  controller.selectedDateTime.value != null
                      ? "${controller.selectedDateTime.value!.day}/${controller.selectedDateTime.value!.month}/${controller.selectedDateTime.value!.year} ${controller.selectedDateTime.value!.hour}:${controller.selectedDateTime.value!.minute.toString().padLeft(2, '0')}"
                      : "Select date and time of incident",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 14,
                    color: controller.selectedDateTime.value != null
                        ? ColorConstant.black
                        : Colors.grey[600],
                  ),
                ),
                Spacer(),
                Icon(Icons.calendar_today, color: Colors.grey[600], size: 18),
              ],
            ),
          )),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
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
      ),
    );
  }

  Widget _buildDropdownField({
    required CreateIncidentReportController controller,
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

  Widget _buildAddButton(
      {required String text, required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: ColorConstant.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: ColorConstant.primary.withValues(alpha: 0.3)),
        ),
        child: Center(
          child: TText(
            text,
            style: TextStyle(
              color: ColorConstant.primary,
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
