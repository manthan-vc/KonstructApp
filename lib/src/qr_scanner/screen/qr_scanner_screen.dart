// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/qr_scanner/controller/qr_scanner_controller.dart';
import '../../../widget/custom_text_t.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final QRScannerController qrScannerController =
      Get.put(QRScannerController());
  late MobileScannerController mobileScannerController;

  @override
  void initState() {
    super.initState();
    mobileScannerController = MobileScannerController();
    qrScannerController.setMobileScannerController(mobileScannerController);
  }

  @override
  void reassemble() {
    super.reassemble();
    mobileScannerController.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        title: const TText(
          'QR Scanner',
          style: TextStyle(color: ColorConstant.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ColorConstant.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: mobileScannerController,
            onDetect: qrScannerController.onDetect,
          ),
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FloatingActionButton(
                  heroTag: 'flash',
                  backgroundColor: ColorConstant.primary,
                  onPressed: () => qrScannerController.toggleFlash(),
                  child: const Icon(Icons.flash_on, color: ColorConstant.white),
                ),
                FloatingActionButton(
                  heroTag: 'flip',
                  backgroundColor: ColorConstant.primary,
                  onPressed: () => qrScannerController.flipCamera(),
                  child: const Icon(Icons.flip_camera_ios,
                      color: ColorConstant.white),
                ),
                FloatingActionButton(
                  heroTag: 'reset',
                  backgroundColor: ColorConstant.primary,
                  onPressed: () => qrScannerController.resetScanner(),
                  child: const Icon(Icons.refresh, color: ColorConstant.white),
                ),
              ],
            ),
          ),
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const TText(
                  'Position QR code within the frame',
                  style: TextStyle(
                    color: ColorConstant.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
