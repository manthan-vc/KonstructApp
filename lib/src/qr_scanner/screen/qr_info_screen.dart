// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/qr_scanner/controller/qr_info_controller.dart';
import '../../../widget/custom_text_t.dart';

class QRInfoScreen extends StatelessWidget {
  const QRInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final QRInfoController qrInfoController = Get.put(QRInfoController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        title: const TText(
          'QR Code Information',
          style: TextStyle(color: ColorConstant.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ColorConstant.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy, color: ColorConstant.white),
            onPressed: () => qrInfoController.copyToClipboard(),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: ColorConstant.white),
            onPressed: () => qrInfoController.shareData(),
          ),
        ],
      ),
      body: Obx(() => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // QR Code Icon
                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.qr_code,
                      size: 80,
                      color: ColorConstant.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Title
                Obx(() => TText(
                      qrInfoController.parsedQRData.value?.title ??
                          'Scanned QR Code Data',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ColorConstant.primary,
                      ),
                    )),
                const SizedBox(height: 10),
                Obx(() => TText(
                      qrInfoController.parsedQRData.value?.description ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    )),
                const SizedBox(height: 20),

                // Data Container
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ColorConstant.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: ColorConstant.primary.withValues(alpha: 0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TText(
                        'Content:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: ColorConstant.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          qrInfoController.qrData.value.isEmpty
                              ? 'No QR data available'
                              : qrInfoController.qrData.value,
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => qrInfoController.copyToClipboard(),
                        icon: const Icon(Icons.copy),
                        label: const TText('Copy'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstant.primary,
                          foregroundColor: ColorConstant.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => qrInfoController.shareData(),
                        icon: const Icon(Icons.share),
                        label: const TText('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstant.primary,
                          foregroundColor: ColorConstant.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Scan Again Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back(); // Go back to scanner
                    },
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const TText('Scan Another QR Code'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ColorConstant.primary,
                      side: const BorderSide(color: ColorConstant.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}
