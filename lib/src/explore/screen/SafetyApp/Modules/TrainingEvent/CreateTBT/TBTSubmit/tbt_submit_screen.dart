// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import '../../../../../../../../widget/custom_text_t.dart';
import 'tbt_submit_controller.dart';

class TbtSubmitScreen extends StatelessWidget {
  const TbtSubmitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TbtSubmitController controller = Get.put(TbtSubmitController());
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      // appBar: AppBar(
      //   title: const TText(
      //     'Submit TBT',
      //     style: TextStyle(
      //       fontFamily: "Inter",
      //       fontSize: 18,
      //       fontWeight: FontWeight.w600,
      //       color: Colors.white,
      //     ),
      //   ),
      //   backgroundColor: ColorConstant.primary,
      //   foregroundColor: Colors.white,
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: const Icon(Icons.arrow_back),
      //     onPressed: () => Get.back(),
      //   ),
      // ),
      body: Obx(() => controller.isSubmissionComplete.value
          ? _buildSuccessView(controller)
          : _buildSubmissionView(controller, padding)),
    );
  }

  Widget _buildSuccessView(TbtSubmitController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green, width: 3),
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 60,
            ),
          ),
          const SizedBox(height: 32),
          const TText(
            'TBT Submitted Successfully!',
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TText(
            'Submission ID: ${controller.submissionId.value}',
            style: const TextStyle(
              fontFamily: "Inter",
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: ColorConstant.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TText(
            'Submitted on ${controller.submissionDate.value} at ${controller.submissionTime.value}',
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Get.back();
                controller.resetSubmission();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const TText(
                'Back to Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionView(TbtSubmitController controller, double padding) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Header with submission info
          _buildHeaderSection(controller),

          const SizedBox(height: 24),

          // TBT Details Section - Only this section now
          _buildTbtDetailsSection(controller),

          const SizedBox(height: 32),

          // Submit Button
          _buildSubmitButton(controller),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(TbtSubmitController controller) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorConstant.primary,
            ColorConstant.primary.withValues(alpha: 0.8)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            'TBT Submission Summary',
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              TText(
                controller.submissionDate.value,
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.access_time, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              TText(
                controller.submissionTime.value,
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.person, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              TText(
                'Submitted by: ${controller.submittedBy.value}',
                style: const TextStyle(
                  fontFamily: "Inter",
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTbtDetailsSection(TbtSubmitController controller) {
    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const TText(
                'TBT Details',
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              TextButton.icon(
                onPressed: () => controller.editTbtDetails(),
                icon: const Icon(Icons.edit, size: 16),
                label: const TText('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: ColorConstant.primary,
                ),
              ),
            ],
          ),
          const Divider(),

          // Only show the 6 key points from TBT Details
          _buildDetailRow('Search Activity',
              controller.tbtDetails['searchActivity'] ?? '-'),
          _buildDetailRow(
              'Work Permit', controller.tbtDetails['workPermit'] ?? '-'),
          _buildDetailRow(
              'Training Name', controller.tbtDetails['trainingName'] ?? '-'),
          _buildDetailRow('Training Details',
              controller.tbtDetails['trainingDetails'] ?? '-',
              isMultiline: true),
          _buildDetailRow('Induction Given',
              controller.tbtDetails['inductionGiven'] ?? '-'),

          if (controller.tbtDetails['reviewers'] != null &&
              (controller.tbtDetails['reviewers'] as List).isNotEmpty)
            _buildDetailRow('Reviewers',
                (controller.tbtDetails['reviewers'] as List).join(', ')),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value,
      {bool isMultiline = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            '$label:',
            style: TextStyle(
              fontFamily: "Inter",
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: TText(
              value,
              style: const TextStyle(
                fontFamily: "Inter",
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              maxLines: isMultiline ? null : 2,
              overflow: isMultiline ? null : TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(TbtSubmitController controller) {
    return Column(
      children: [
        // Form validation status
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: controller.isFormValid
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: controller.isFormValid ? Colors.green : Colors.orange,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                controller.isFormValid ? Icons.check_circle : Icons.warning,
                color: controller.isFormValid ? Colors.green : Colors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TText(
                  controller.isFormValid
                      ? "All required fields completed. Ready to submit!"
                      : "Please complete all required fields before submitting",
                  style: TextStyle(
                    fontFamily: "Inter",
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: controller.isFormValid
                        ? Colors.green[700]
                        : Colors.orange[700],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Submit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.isFormValid && !controller.isSubmitting.value
                ? controller.submitTBT
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorConstant.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: controller.isFormValid ? 2 : 0,
            ),
            child: controller.isSubmitting.value
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      TText(
                        'Submitting TBT...',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: "Inter",
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  )
                : const TText(
                    'SUBMIT TBT',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
