// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'create_training_event_controller.dart';

class CreateTrainingEventScreen extends StatelessWidget {
  const CreateTrainingEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateTrainingEventController controller =
        Get.put(CreateTrainingEventController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      appBar: AppBar(
        iconTheme: IconThemeData(color: ColorConstant.white),
        backgroundColor: ColorConstant.primary,
        title: TText(
          "Create Training/Event",
          style: const TextStyle(
            color: Colors.white,
            fontFamily: "Inter",
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ColorConstant.white),
          onPressed: () => Get.back(),
        ),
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
                    "Fill out the required details below to schedule a new training event",
                    style: TextStyle(
                      color: ColorConstant.white.withValues(alpha: 0.8),
                      fontFamily: "Inter",
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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
            // Form content
            Expanded(
              child: Container(
                color: ColorConstant.white,
                child: Form(
                  key: controller.formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Event/Training Type Dropdown
                        _buildSectionTitle("Event / Training type",
                            isRequired: true),
                        SizedBox(height: 8),
                        Obx(() => _buildDropdownField(
                              hint: "Select Event/Training type",
                              value: controller.selectedEventType.value.isEmpty
                                  ? null
                                  : controller.selectedEventType.value,
                              items: controller.eventTypes,
                              onTap: () => _showEventTypeBottomSheet(
                                  context, controller),
                            )),
                        SizedBox(height: 20),

                        // Event/Training Name
                        _buildSectionTitle("Event / Training Name",
                            isRequired: true),
                        SizedBox(height: 8),
                        Obx(() => _buildTextFormField(
                              controller: controller.eventNameController,
                              hint: "Enter Event/Training Name",
                              maxLength: 1000,
                              currentLength:
                                  controller.eventNameCharCount.value,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Event/Training name is required';
                                }
                                return null;
                              },
                            )),
                        SizedBox(height: 20),

                        // Description
                        _buildSectionTitle("Enter Description"),
                        SizedBox(height: 8),
                        Obx(() => _buildTextFormField(
                              controller: controller.descriptionController,
                              hint: "Event/Training Description",
                              maxLength: 1000,
                              currentLength:
                                  controller.descriptionCharCount.value,
                              maxLines: 4,
                            )),
                        SizedBox(height: 20),

                        // Venue
                        _buildSectionTitle("Venue", isRequired: true),
                        SizedBox(height: 8),
                        Obx(() => _buildTextFormField(
                              controller: controller.venueController,
                              hint: "Enter Venue",
                              maxLength: 1000,
                              currentLength: controller.venueCharCount.value,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Venue is required';
                                }
                                return null;
                              },
                            )),
                        SizedBox(height: 20),

                        // Date and Time Row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle("Date", isRequired: true),
                                  SizedBox(height: 8),
                                  _buildDateTimeField(
                                    controller: controller.dateController,
                                    hint: "Select Date",
                                    icon: Icons.calendar_today,
                                    onTap: () => controller.selectDate(context),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSectionTitle("Time", isRequired: true),
                                  SizedBox(height: 8),
                                  _buildDateTimeField(
                                    controller: controller.timeController,
                                    hint: "Select Time",
                                    icon: Icons.access_time,
                                    onTap: () => controller.selectTime(context),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        // Max Participants
                        _buildSectionTitle("Max Participants"),
                        SizedBox(height: 8),
                        _buildTextFormField(
                          controller: controller.maxParticipantsController,
                          hint: "Enter Max Participants",
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 20),

                        // Instructor/Trainer
                        _buildSectionTitle("Instructor/Trainer"),
                        SizedBox(height: 8),
                        _buildTextFormField(
                          controller: controller.instructorController,
                          hint: "Enter Instructor/Trainer Name",
                        ),
                        SizedBox(height: 40),

                        // Create Event Button
                        Obx(() => Container(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.createEvent,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorConstant.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                                child: controller.isLoading.value
                                    ? SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : TText(
                                        "Create Event",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontFamily: "Inter",
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            )),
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

  Widget _buildSectionTitle(String title, {bool isRequired = false}) {
    return Row(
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
        if (isRequired)
          TText(
            "*",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String hint,
    required String? value,
    required List<String> items,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TText(
              value ?? hint,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                color: value == null ? Colors.grey[600] : ColorConstant.black,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String hint,
    int? maxLength,
    int? currentLength,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.grey[600],
                fontFamily: "Inter",
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              color: ColorConstant.black,
            ),
          ),
        ),
        if (maxLength != null)
          Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(top: 4, right: 8),
            child: TText(
              "${currentLength ?? 0}/$maxLength",
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDateTimeField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 18),
            SizedBox(width: 8),
            Expanded(
              child: TText(
                controller.text.isEmpty ? hint : controller.text,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: controller.text.isEmpty
                      ? Colors.grey[600]
                      : ColorConstant.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEventTypeBottomSheet(
      BuildContext context, CreateTrainingEventController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorConstant.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),
              TText(
                "Select Event/Training type",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: ColorConstant.black,
                ),
              ),
              SizedBox(height: 16),
              ...controller.eventTypes.map((type) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: TText(
                      "> $type",
                      style: TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14,
                        color: ColorConstant.black,
                      ),
                    ),
                    onTap: () => controller.selectEventType(type),
                  )),
              SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
