// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'permit_details_controller.dart';

class PermitDetailsScreen extends StatelessWidget {
  const PermitDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PermitDetailsController>();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Category Dropdown
          _buildLabel("Category", isRequired: true),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Select Category",
                value: controller.selectedCategory.value.isEmpty
                    ? null
                    : controller.selectedCategory.value,
                items: controller.categoryOptions,
                onChanged: (value) => controller.setCategory(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Description of Work
          _buildLabel("Description of Work"),
          const SizedBox(height: 8),
          Obx(() => _buildTextArea(
                hint: "Describe scope, location, tools, precautions",
                maxLength: 500,
                controller: controller.descriptionController,
                errorText: controller.descriptionError.value.isEmpty
                    ? null
                    : controller.descriptionError.value,
              )),
          const SizedBox(height: 20),

          // Contractor Firm
          _buildLabel("Contractor Firm"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Select Contractor",
                value: controller.selectedContractor.value.isEmpty
                    ? null
                    : controller.selectedContractor.value,
                items: controller.contractorOptions,
                onChanged: (value) => controller.setContractor(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Number of Worker
          _buildLabel("Number of Worker"),
          const SizedBox(height: 8),
          Obx(() => _buildTextField(
                hint: "Enter number of Worker",
                controller: controller.workerCountController,
                keyboardType: TextInputType.number,
                errorText: controller.workerCountError.value.isEmpty
                    ? null
                    : controller.workerCountError.value,
              )),
          const SizedBox(height: 20),

          // Attach Tool for Training
          _buildLabel("Attach Tool for Training"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Attach Tool for Training",
                value: controller.selectedTrainingTool.value.isEmpty
                    ? null
                    : controller.selectedTrainingTool.value,
                items: controller.trainingToolOptions,
                onChanged: (value) => controller.setTrainingTool(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Name of Work Permit
          _buildLabel("Name of Work Permit"),
          const SizedBox(height: 8),
          Obx(() => _buildTextField(
                hint: "Enter permit name",
                controller: controller.permitNameController,
                errorText: controller.permitNameError.value.isEmpty
                    ? null
                    : controller.permitNameError.value,
              )),
          const SizedBox(height: 20),

          // Select Main Area of Permission
          _buildLabel("Select Main Area of Permission"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Select Main Area of Permission",
                value: controller.selectedMainArea.value.isEmpty
                    ? null
                    : controller.selectedMainArea.value,
                items: controller.mainAreaOptions,
                onChanged: (value) => controller.setMainArea(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Select Sub Area of Permission
          _buildLabel("Select Sub Area of Permission"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Select Sub Area of Permission",
                value: controller.selectedSubArea.value.isEmpty
                    ? null
                    : controller.selectedSubArea.value,
                items: controller.subAreaOptions,
                onChanged: (value) => controller.setSubArea(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Duration of Work
          _buildLabel("Duration of Work"),
          const SizedBox(height: 8),
          Obx(() => _buildTextField(
                hint: "Duration of Work",
                controller: controller.durationController,
                errorText: controller.durationError.value.isEmpty
                    ? null
                    : controller.durationError.value,
              )),
          const SizedBox(height: 8),
          TText(
            "Maximum permitted duration for a Work Permit is 24 hours as per system configuration",
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontFamily: "Inter",
            ),
          ),
          const SizedBox(height: 20),

          // Document Required
          _buildLabel("Document Required"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Document Required",
                value: controller.selectedDocument.value.isEmpty
                    ? null
                    : controller.selectedDocument.value,
                items: controller.documentOptions,
                onChanged: (value) => controller.setDocument(value ?? ""),
              )),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.black,
          fontFamily: "Inter",
        ),
        children: [
          if (isRequired)
            const TextSpan(
              text: "*",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    String? errorText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontFamily: "Inter",
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontFamily: "Inter",
          fontSize: 14,
        ),
        errorText: errorText,
        filled: true,
        fillColor: ColorConstant.primary.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: ColorConstant.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  Widget _buildTextArea({
    required String hint,
    required int maxLength,
    required TextEditingController controller,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      maxLines: 4,
      maxLength: maxLength,
      style: const TextStyle(
        fontFamily: "Inter",
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontFamily: "Inter",
          fontSize: 14,
        ),
        errorText: errorText,
        filled: true,
        fillColor: ColorConstant.primary.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: ColorConstant.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        counterStyle: TextStyle(
          color: Colors.grey[600],
          fontSize: 12,
          fontFamily: "Inter",
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
    String? value,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey[500],
          fontFamily: "Inter",
          fontSize: 14,
        ),
        filled: true,
        fillColor: ColorConstant.primary.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: ColorConstant.primary,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      style: const TextStyle(
        color: Colors.black,
        fontFamily: "Inter",
        fontSize: 14,
      ),
      icon: Icon(
        Icons.keyboard_arrow_down,
        color: Colors.grey[600],
      ),
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: TText(item),
        );
      }).toList(),
    );
  }
}
