// Package imports:
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerController extends GetxController {
  MobileScannerController? mobileScannerController;
  RxBool isScanning = true.obs;
  RxString scannedData = ''.obs;
  RxBool hasScanned = false.obs;

  void setMobileScannerController(MobileScannerController controller) {
    mobileScannerController = controller;
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onClose() {
    mobileScannerController?.dispose();
    super.onClose();
  }

  void onDetect(BarcodeCapture capture) {
    if (isScanning.value && !hasScanned.value) {
      final List<Barcode> barcodes = capture.barcodes;
      if (barcodes.isNotEmpty) {
        scannedData.value = barcodes.first.rawValue ?? '';
        hasScanned.value = true;
        isScanning.value = false;

        // Navigate to QR info page after successful scan
        Get.toNamed('/qr-info', arguments: {'qrData': scannedData.value});
      }
    }
  }

  void resetScanner() {
    isScanning.value = true;
    hasScanned.value = false;
    scannedData.value = '';
  }

  void toggleFlash() {
    mobileScannerController?.toggleTorch();
  }

  void flipCamera() {
    mobileScannerController?.switchCamera();
  }
}
