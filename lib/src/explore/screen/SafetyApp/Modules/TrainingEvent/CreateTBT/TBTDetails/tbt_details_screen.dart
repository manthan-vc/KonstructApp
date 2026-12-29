// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'tbt_details_controller.dart';

class TbtDetailsScreen extends StatelessWidget {
  const TbtDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = Get.find<TbtDetailsController>();
    final TbtDetailsController controller = Get.put(TbtDetailsController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Search Activity
          _buildLabel("Search Activity", isRequired: true),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Search Activity",
                value: controller.selectedSearchActivity.value.isEmpty
                    ? null
                    : controller.selectedSearchActivity.value,
                items: controller.searchActivities,
                onChanged: (value) =>
                    controller.selectSearchActivity(value ?? ""),
              )),
          const SizedBox(height: 20),

          // Attach Work Permit
          _buildLabel("Attach Work Permit"),
          const SizedBox(height: 8),
          Obx(() => _buildDropdownField(
                hint: "Select work permit",
                value: controller.selectedWorkPermit.value.isEmpty
                    ? null
                    : controller.selectedWorkPermit.value,
                items: controller.workPermits,
                onChanged: (value) => controller.selectWorkPermit(value ?? ""),
              )),
          const SizedBox(height: 8),
          TText(
            "Linking a work permit will auto-fill the training name.",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
              fontFamily: "Inter",
            ),
          ),
          const SizedBox(height: 20),

          // Name of Toolbox Training
          _buildLabel("Name of Toolbox Training"),
          const SizedBox(height: 8),
          Obx(() => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TText(
                  controller.autoAssignedTrainingName.value.isEmpty
                      ? "Auto - assigned from work permit"
                      : controller.autoAssignedTrainingName.value,
                  style: TextStyle(
                    color: controller.autoAssignedTrainingName.value.isEmpty
                        ? Colors.grey[600]
                        : Colors.black,
                    fontFamily: "Inter",
                    fontSize: 14,
                  ),
                ),
              )),
          const SizedBox(height: 20),

          // Details of Training
          _buildLabel("Details of Training"),
          const SizedBox(height: 8),
          _buildTextArea(
            hint: "Details of training",
            controller: controller.trainingDetailsController,
            maxLength: 3000,
          ),
          const SizedBox(height: 30),

          // Select Reviewer Section
          _buildSectionHeader("Select Reviewer", isRequired: true),
          const SizedBox(height: 16),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => controller.addReviewer(),
              icon: const Icon(
                Icons.add,
                color: ColorConstant.primary,
                size: 20,
              ),
              label: const TText(
                "ADD REVIEWER",
                style: TextStyle(
                  color: ColorConstant.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  fontFamily: "Inter",
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: ColorConstant.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ),

          // Display selected reviewers
          Obx(() => controller.selectedReviewers.isNotEmpty
              ? Column(
                  children: [
                    const SizedBox(height: 16),
                    ...controller.selectedReviewers.map(
                      (reviewer) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TText(
                                reviewer,
                                style: const TextStyle(
                                  fontFamily: "Inter",
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  controller.removeReviewer(reviewer),
                              icon: const Icon(Icons.close, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox()),
          const SizedBox(height: 30),

          // Induction Given
          _buildSectionHeader("Induction Given"),
          const SizedBox(height: 16),
          Obx(() => _buildDropdownField(
                hint: "Induction Given",
                value: controller.selectedInductionGiven.value.isEmpty
                    ? null
                    : controller.selectedInductionGiven.value,
                items: controller.inductionOptions,
                onChanged: (value) =>
                    controller.selectInductionGiven(value ?? ""),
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

  Widget _buildSectionHeader(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 18,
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

  Widget _buildTextArea({
    required String hint,
    required TextEditingController controller,
    String? errorText,
    int? maxLength,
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
          borderSide: const BorderSide(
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
          borderSide: const BorderSide(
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
