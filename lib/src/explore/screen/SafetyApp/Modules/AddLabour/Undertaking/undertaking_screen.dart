// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:signature/signature.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../widget/custom_text_t.dart';
import 'undertaking_controller.dart';

class UndertakingScreen extends StatelessWidget {
  const UndertakingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // final UndertakingController controller = Get.find();
    final UndertakingController controller = Get.put(UndertakingController());

    return Container(
      color: const Color(0xFFF5F7FA),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              TText(
                "Undertaking Acknowledgement",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: ColorConstant.primary,
                ),
              ),
              const SizedBox(height: 24),

              // Select All Container
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Obx(() => Checkbox(
                          value: controller.selectAll.value,
                          onChanged: (value) => controller.toggleSelectAll(),
                          activeColor: ColorConstant.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: TText(
                        "Select All",
                        style: TextStyle(
                          fontFamily: "Inter",
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Undertaking Items
              _buildUndertakingItem(
                controller: controller,
                title:
                    "I accept all the company regulations explained to me and I will comply to those.",
                value: controller.acceptCompanyRegulations,
                onChanged: controller.toggleCompanyRegulations,
              ),
              _buildUndertakingItem(
                controller: controller,
                title:
                    "I hereby authorize that the documents of my aadhaar card and other government ID cards submitted here are true I solely will be fully responsible for any discrepancy found. I give my consent to share these documents for official use, understanding that my personal data will be sorted securely and used solely for the stated purpose. I acknowledge that I have read and understood the terms of these consent.",
                value: controller.authorizeDocuments,
                onChanged: controller.toggleAuthorizeDocuments,
              ),
              _buildUndertakingItem(
                controller: controller,
                title:
                    "I hereby declare that the information/ documents provided in above form is true & correct to the best of my knowledge and belief and nothing has been falsely stated. In case any of the above information is found to be false or untrue or misleading or misrepresenting, I am aware that may be held liable it.",
                value: controller.declareInformation,
                onChanged: controller.toggleDeclareInformation,
              ),
              _buildUndertakingItem(
                controller: controller,
                title:
                    "I understand and I will follow all the safety measures.",
                value: controller.followAllRules,
                onChanged: controller.toggleFollowAllRules,
              ),

              // Signature Section
              _buildSignatureSection(controller),

              const SizedBox(height: 24),

              // Form validation status
              Obx(() => Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: controller.isFormValid.value
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: controller.isFormValid.value
                            ? Colors.green
                            : Colors.orange,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          controller.isFormValid.value
                              ? Icons.check_circle
                              : Icons.warning,
                          color: controller.isFormValid.value
                              ? Colors.green
                              : Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TText(
                            controller.isFormValid.value
                                ? "All undertakings accepted and signature saved"
                                : "Please accept all undertakings and provide signature to proceed",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: controller.isFormValid.value
                                  ? Colors.green[700]
                                  : Colors.orange[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSignatureSection(UndertakingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            "Digital Signature",
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ColorConstant.primary,
            ),
          ),
          const SizedBox(height: 12),
          TText(
            "Please draw your signature below:",
            style: const TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

          // Signature Canvas
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300, width: 2),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Obx(() => controller.isSignatureSaved.value
                ? Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      image: controller.signatureBytes.value != null
                          ? DecorationImage(
                              image:
                                  MemoryImage(controller.signatureBytes.value!),
                              fit: BoxFit.contain,
                            )
                          : null,
                    ),
                    child: controller.signatureBytes.value == null
                        ? const Center(
                            child: TText(
                              "Signature Saved",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        : null,
                  )
                : Signature(
                    controller: controller.signatureController,
                    backgroundColor: Colors.white,
                  )),
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.clearSignature,
                  icon: const Icon(Icons.clear, size: 18),
                  label: const TText("Clear"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(() => ElevatedButton.icon(
                      onPressed: controller.isSignatureSaved.value
                          ? null
                          : controller.saveSignature,
                      icon: Icon(
                        controller.isSignatureSaved.value
                            ? Icons.check_circle
                            : Icons.save,
                        size: 18,
                      ),
                      label: TText(
                        controller.isSignatureSaved.value
                            ? "Saved"
                            : "Save Signature",
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.isSignatureSaved.value
                            ? Colors.green
                            : ColorConstant.primary,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    )),
              ),
            ],
          ),

          // Status indicator
          const SizedBox(height: 12),
          Obx(() => Row(
                children: [
                  Icon(
                    controller.isSignatureSaved.value
                        ? Icons.check_circle
                        : Icons.edit,
                    size: 16,
                    color: controller.isSignatureSaved.value
                        ? Colors.green
                        : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  TText(
                    controller.isSignatureSaved.value
                        ? "Signature saved successfully"
                        : "Draw your signature and tap Save",
                    style: TextStyle(
                      fontSize: 12,
                      color: controller.isSignatureSaved.value
                          ? Colors.green
                          : Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildUndertakingItem({
    required UndertakingController controller,
    required String title,
    required RxBool value,
    required Function(bool?) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Checkbox(
                value: value.value,
                onChanged: onChanged,
                activeColor: ColorConstant.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TText(
                title,
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
