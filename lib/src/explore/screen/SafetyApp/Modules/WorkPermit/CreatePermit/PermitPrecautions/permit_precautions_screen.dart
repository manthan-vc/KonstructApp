// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'permit_precautions_controller.dart';

class PermitPrecautionsScreen extends StatelessWidget {
  const PermitPrecautionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PermitPrecautionsController controller = Get.find();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Hazards Identification Section
            _buildHazardsSection(controller),
            const SizedBox(height: 20),

            // Precautions in Place Section
            _buildPrecautionsSection(controller),
            const SizedBox(height: 20),

            // Capture Precaution in Place
            _buildCaptureSection(controller),
            const SizedBox(height: 20),

            // PPEs Issued Section
            _buildPPEsSection(controller),
            const SizedBox(height: 20),

            // Tools and Equipment Section
            _buildToolsSection(controller),
            const SizedBox(height: 20),

            // Assign Checker(s) Section
            _buildCheckersSection(controller),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildHazardsSection(PermitPrecautionsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading:
            Icon(Icons.warning_amber_outlined, color: ColorConstant.primary),
        title: const TText(
          'Hazards Identification',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Select All Option
                Obx(() => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const TText(
                        'Select All',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      value: controller.hazardsSelected.length ==
                          controller.hazardOptions.length,
                      onChanged: (value) => controller.toggleAllHazards(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),

                // Individual Hazard Options
                ...controller.hazardOptions.map((hazard) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          hazard,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.hazardsSelected.contains(hazard),
                        onChanged: (value) => controller.toggleHazard(hazard),
                        activeColor: ColorConstant.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                      ));
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrecautionsSection(PermitPrecautionsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.verified_outlined, color: ColorConstant.primary),
        title: const TText(
          'Precautions in Place',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Select All Option
                Obx(() => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const TText(
                        'Select All',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      value: controller.precautionsSelected.length ==
                          controller.precautionOptions.length,
                      onChanged: (value) => controller.toggleAllPrecautions(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),

                // Individual Precaution Options
                ...controller.precautionOptions.map((precaution) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          precaution,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value:
                            controller.precautionsSelected.contains(precaution),
                        onChanged: (value) =>
                            controller.togglePrecaution(precaution),
                        activeColor: ColorConstant.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                      ));
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureSection(PermitPrecautionsController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.camera_alt_outlined, color: ColorConstant.primary),
          const SizedBox(width: 12),
          const Expanded(
            child: TText(
              'Capture Precaution in Place',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Obx(() => ElevatedButton.icon(
                onPressed: () => controller.showImagePickerOptions(),
                icon: const Icon(Icons.camera_alt, size: 16),
                label: TText(
                  controller.capturedImage.value != null
                      ? "Captured"
                      : "Capture",
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: controller.capturedImage.value != null
                      ? Colors.green
                      : ColorConstant.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildPPEsSection(PermitPrecautionsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.shield_outlined, color: ColorConstant.primary),
        title: const TText(
          'PPEs issued and to be used by the workforce:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Select All Option
                Obx(() => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const TText(
                        'Select All',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      value: controller.ppesSelected.length ==
                          controller.ppeOptions.length,
                      onChanged: (value) => controller.toggleAllPPEs(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),

                // Individual PPE Options
                ...controller.ppeOptions.map((ppe) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          ppe,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.ppesSelected.contains(ppe),
                        onChanged: (value) => controller.togglePPE(ppe),
                        activeColor: ColorConstant.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                      ));
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolsSection(PermitPrecautionsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.build_outlined, color: ColorConstant.primary),
        title: const TText(
          'Tools and Equipment Provided',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Select All Option
                Obx(() => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const TText(
                        'Select All',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      value: controller.toolsSelected.length ==
                          controller.toolOptions.length,
                      onChanged: (value) => controller.toggleAllTools(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),

                // Individual Tool Options
                ...controller.toolOptions.map((tool) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          tool,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.toolsSelected.contains(tool),
                        onChanged: (value) => controller.toggleTool(tool),
                        activeColor: ColorConstant.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                      ));
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckersSection(PermitPrecautionsController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.person_outline, color: ColorConstant.primary),
        title: const TText(
          'Assign Checker(s)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Individual Checker Options
                ...controller.checkerOptions.map((checker) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          checker,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.checkersSelected.contains(checker),
                        onChanged: (value) => controller.toggleChecker(checker),
                        activeColor: ColorConstant.primary,
                        controlAffinity: ListTileControlAffinity.leading,
                      ));
                }).toList(),

                const SizedBox(height: 16),

                // Set sequence toggle
                Row(
                  children: [
                    const TText(
                      'Set the checker(s) in sequence?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Obx(() => Switch(
                          value: controller.setInSequence.value,
                          onChanged: (value) =>
                              controller.toggleSequence(value),
                          activeColor: ColorConstant.primary,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
