// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'precaustions_controller.dart';

class PrecautionScreen extends StatelessWidget {
  const PrecautionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PrecautionController controller = Get.find();
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSafetyEquipmentSection(controller),
            const SizedBox(height: 20),
            _buildInductionSection(controller),
            const SizedBox(height: 20),
            _buildWarningNote(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyEquipmentSection(PrecautionController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.security, color: ColorConstant.primary),
        title: const TText(
          'Safety Equipment Provided*',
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
                      value: controller.safetyEquipmentSelected.length ==
                          controller.safetyEquipmentOptions.length,
                      onChanged: (value) =>
                          controller.toggleAllSafetyEquipment(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),
                // Individual Equipment Options
                ...controller.safetyEquipmentOptions.map((equipment) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          equipment,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.safetyEquipmentSelected
                            .contains(equipment),
                        onChanged: (value) =>
                            controller.toggleSafetyEquipment(equipment),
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

  Widget _buildInductionSection(PrecautionController controller) {
    return Container(
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorConstant.primary.withValues(alpha: 0.2)),
      ),
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: Icon(Icons.school, color: ColorConstant.primary),
        title: const TText(
          'Induction Given*',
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
                      value: controller.inductionGivenSelected.length ==
                          controller.inductionOptions.length,
                      onChanged: (value) => controller.toggleAllInduction(),
                      activeColor: ColorConstant.primary,
                      controlAffinity: ListTileControlAffinity.leading,
                    )),
                const Divider(),
                // Individual Induction Options
                ...controller.inductionOptions.map((induction) {
                  return Obx(() => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: TText(
                          induction,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: controller.inductionGivenSelected
                            .contains(induction),
                        onChanged: (value) =>
                            controller.toggleInduction(induction),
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

  Widget _buildWarningNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: TText(
              'Confirm all precautions before proceeding to undertaking.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
