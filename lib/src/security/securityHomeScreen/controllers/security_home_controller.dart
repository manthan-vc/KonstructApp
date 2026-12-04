import 'package:get/get.dart';
import 'package:konstruct/sessions/local_preference.dart';
import '../../../profile/model/profile_model.dart';

class SecurityHomeController extends GetxController {
  RxString name = "".obs;
  var accessList = <Accesses>[].obs;

  void loadName() async {
    name.value = await LocalPreference.getUserName();
    accessList.value = await LocalPreference.getAccessList() ?? [];
  }

  @override
  void onInit() {
    loadName();
    super.onInit();
  }
}
