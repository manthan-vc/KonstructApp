// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../apiServices/core_http.dart';
import '../../../constant/application_url.dart';
import '../model/more_flat_details_model.dart';

class FlatReportController extends GetxController {
  final int flatId;
  FlatReportController({required this.flatId});

  // data
  RxBool isLoading = false.obs;
  RxDouble progress = 0.0.obs;
  Rx<MoreFlatDetails?> moreFlatDetails = Rx(null);

  Future<void> fetchDetailedReport() async {
    try {
      isLoading.value = true;
      progress.value = 0.1;

      String url = "${ApplicationUrl.baseUrl}checklists/flat-report/$flatId/";
      final response = await getHttp(url);

      progress.value = 0.5;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        moreFlatDetails.value = MoreFlatDetails.fromJson(data);
        progress.value = 1.0;
      } else {
        Fluttertoast.showToast(msg: "Failed to load report");
        progress.value = 0.0;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Network error");
      progress.value = 0.0;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchDetailedReport();
  }
}
