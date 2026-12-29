// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'permit_submit_controller.dart';

class PermitSubmitScreen extends StatelessWidget {
  const PermitSubmitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PermitSubmitController controller = Get.put(PermitSubmitController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: ColorConstant.white,
      // appBar: AppBar(
      //   title: const TText("Review & Submit"),
      //   backgroundColor: ColorConstant.primary,
      //   foregroundColor: Colors.white,
      //   elevation: 0,
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: controller.refreshData,
      //       tooltip: 'Refresh Data',
      //     ),
      //   ],
      // ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // General Details Section
            _buildGeneralDetailsSection(controller),

            const SizedBox(height: 20),

            // Precautions Summary Section
            _buildPrecautionsSummarySection(controller),

            const SizedBox(height: 20),

            // Signature Section
            _buildSignatureSection(controller),

            const SizedBox(height: 30),

            // Submit Button
            _buildSubmitButton(controller),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneralDetailsSection(PermitSubmitController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.assignment, color: ColorConstant.primary, size: 24),
                const SizedBox(width: 12),
                TText(
                  "Permit Details",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.primary,
                  ),
                ),
              ],
            ),
          ),

          // Details Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() => Column(
                  children: controller
                      .getPermitSummary()
                      .entries
                      .map((entry) => _buildDetailRow(entry.key, entry.value))
                      .toList(),
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildPrecautionsSummarySection(PermitSubmitController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.security, color: ColorConstant.primary, size: 24),
                const SizedBox(width: 12),
                TText(
                  "Safety Precautions Summary",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.primary,
                  ),
                ),
              ],
            ),
          ),

          // Precautions Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() => Column(
                  children: [
                    _buildPrecautionsSummaryItem(
                      "Hazards Identified",
                      controller.selectedHazards.length,
                      controller.selectedHazards,
                      Icons.warning_amber,
                      Colors.orange,
                    ),
                    _buildPrecautionsSummaryItem(
                      "Precautions Selected",
                      controller.selectedPrecautions.length,
                      controller.selectedPrecautions,
                      Icons.verified_user,
                      Colors.blue,
                    ),
                    _buildPrecautionsSummaryItem(
                      "PPEs Required",
                      controller.selectedPPEs.length,
                      controller.selectedPPEs,
                      Icons.shield,
                      Colors.green,
                    ),
                    _buildPrecautionsSummaryItem(
                      "Tools & Equipment",
                      controller.selectedTools.length,
                      controller.selectedTools,
                      Icons.build,
                      Colors.purple,
                    ),
                    _buildPrecautionsSummaryItem(
                      "Assigned Checkers",
                      controller.selectedCheckers.length,
                      controller.selectedCheckers,
                      Icons.person,
                      Colors.teal,
                    ),
                  ],
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildPrecautionsSummaryItem(
    String title,
    int count,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              TText(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: color.withValues(alpha: 0.8),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TText(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: items
                  .take(3)
                  .map((item) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: color.withValues(alpha: 0.3)),
                        ),
                        child: TText(
                          item.length > 20
                              ? '${item.substring(0, 20)}...'
                              : item,
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            if (items.length > 3)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TText(
                  '... and ${items.length - 3} more',
                  style: TextStyle(
                    fontSize: 11,
                    color: color.withValues(alpha: 0.7),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ] else ...[
            const SizedBox(height: 4),
            TText(
              'None selected',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isLongText = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstant.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstant.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            label,
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: TText(
              value,
              style: TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
                height: isLongText ? 1.4 : 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatureSection(PermitSubmitController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.draw, color: ColorConstant.primary, size: 24),
                const SizedBox(width: 12),
                TText(
                  "Digital Signature",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: ColorConstant.primary,
                  ),
                ),
                const Spacer(),
                Obx(() => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: controller.hasSignature.value
                            ? Colors.green
                            : Colors.orange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            controller.hasSignature.value
                                ? Icons.check_circle
                                : Icons.pending,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          TText(
                            controller.hasSignature.value ? "Saved" : "Pending",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),

          // Signature Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Obx(() {
              if (controller.hasSignature.value &&
                  controller.signatureBytes.value != null) {
                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: Colors.green.shade300, width: 2),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          controller.signatureBytes.value!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        TText(
                          "Digital signature captured and undertaking completed",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              } else {
                return Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange.shade300, width: 2),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.orange.shade50,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: Colors.orange[600],
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      TText(
                        "Signature Required",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.orange[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      TText(
                        "Please complete the undertaking form\nto capture your signature",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(PermitSubmitController controller) {
    return Obx(() => Container(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed:
                controller.canSubmit.value ? controller.submitPermit : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: controller.canSubmit.value
                  ? ColorConstant.primary
                  : Colors.grey.shade400,
              foregroundColor: Colors.white,
              elevation: controller.canSubmit.value ? 8 : 0,
              shadowColor: ColorConstant.primary.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (controller.isSubmitting.value)
                  Container(
                    width: 20,
                    height: 20,
                    margin: const EdgeInsets.only(right: 12),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                else
                  const Icon(Icons.send, size: 20),
                const SizedBox(width: 8),
                TText(
                  controller.isSubmitting.value
                      ? "Submitting..."
                      : "Submit Permit Application",
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
