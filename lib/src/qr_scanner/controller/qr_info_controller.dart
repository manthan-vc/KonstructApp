// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/qr_scanner/model/qr_data_model.dart';

class QRInfoController extends GetxController {
  RxString qrData = ''.obs;
  RxBool isLoading = false.obs;
  Rx<QRDataModel?> parsedQRData = Rx<QRDataModel?>(null);

  @override
  void onInit() {
    super.onInit();
    // Get the QR data passed from the scanner
    final arguments = Get.arguments;
    if (arguments != null && arguments['qrData'] != null) {
      qrData.value = arguments['qrData'];
      parseQRData();
    }
  }

  void parseQRData() {
    // Parse the QR data using the model
    isLoading.value = true;

    // Simulate processing time
    Future.delayed(const Duration(seconds: 1), () {
      parsedQRData.value = QRDataModel.parseQRData(qrData.value);
      isLoading.value = false;
    });
  }

  void copyToClipboard() {
    // TODO: Implement clipboard functionality
    Get.snackbar(
      'Copied',
      'QR data copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void shareData() {
    // TODO: Implement share functionality
    Get.snackbar(
      'Share',
      'Sharing QR data...',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
