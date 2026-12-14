// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/profile/controller/schedule_controller.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';

class HomeController extends GetxController {
  RxString name = "".obs;
  var accessList = <Accesses>[].obs;
  var selectedProject = Rxn<Accesses>();
  var rolesList = <String>[].obs;
  RxString selectedRole = "".obs;

  Future<void> loadName() async {
    name.value = await LocalPreference.getUserName();
    accessList.value = await LocalPreference.getAccessList() ?? [];
    rolesList.value = await LocalPreference.getRoleList() ?? [];

    // Get stored role or set first role as default
    String storedRole = await LocalPreference.getRole();
    if (storedRole.isEmpty && rolesList.isNotEmpty) {
      selectedRole.value = rolesList[0];
      await LocalPreference.setRole(rolesList[0]);
    } else {
      selectedRole.value = storedRole;
      await LocalPreference.setRole(storedRole);
    }

    await enrichProjectNames();
  }

  Future<void> enrichProjectNames() async {
    try {
      bool needsUpdate = false;
      for (var access in accessList) {
        if (access.projectName == null ||
            access.projectName!.trim().isEmpty ||
            access.projectName == 'N/A') {
          needsUpdate = true;
          break;
        }
      }

      if (!needsUpdate) return;

      final orgID = await LocalPreference.getOrg();
      if (orgID > 0) {
        final url =
            '${ApplicationUrl.baseUrlProject}projects/by_ownership/?organization_id=$orgID';
        final response = await getHttp(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          List<dynamic> projectsJson = [];
          if (data is Map && data['projects'] is List) {
            projectsJson = data['projects'];
          } else if (data is List) {
            projectsJson = data;
          }

          final Map<int, String> nameMap = {};
          for (var p in projectsJson) {
            if (p is Map && p['id'] != null && p['name'] != null) {
              nameMap[p['id']] = p['name'].toString().trim();
            }
          }

          bool updatedAny = false;
          for (var access in accessList) {
            if ((access.projectName == null ||
                    access.projectName!.trim().isEmpty ||
                    access.projectName == 'N/A') &&
                access.projectId != null &&
                nameMap.containsKey(access.projectId)) {
              access.projectName = nameMap[access.projectId];
              updatedAny = true;
            }
          }

          if (updatedAny) {
            accessList.refresh();
            await LocalPreference.setAccessList(
              jsonEncode(accessList.map((x) => x.toJson()).toList()),
            );
            _syncScheduleController(nameMap);
            return;
          }
        }
      }

      // Fallback: fetch project directly by ID
      for (var access in accessList) {
        if ((access.projectName == null ||
                access.projectName!.trim().isEmpty ||
                access.projectName == 'N/A') &&
            access.projectId != null &&
            access.projectId! > 0) {
          final projUrl =
              '${ApplicationUrl.baseUrl}projects/projects/${access.projectId}/';
          final pRes = await getHttp(projUrl);
          if (pRes.statusCode == 200) {
            final pData = json.decode(pRes.body);
            if (pData is Map && pData['name'] != null) {
              access.projectName = pData['name'].toString().trim();
            }
          }
        }
      }
      accessList.refresh();
      await LocalPreference.setAccessList(
        jsonEncode(accessList.map((x) => x.toJson()).toList()),
      );
      _syncScheduleController({});
    } catch (_) {}
  }

  void _syncScheduleController(Map<int, String> nameMap) async {
    if (Get.isRegistered<ScheduleController>()) {
      final scheduleController = Get.find<ScheduleController>();
      scheduleController.projectList.value = List<Accesses>.from(accessList);
      final current = scheduleController.selectedProject.value;
      if (current != null) {
        final match = accessList.firstWhereOrNull(
          (a) => a.projectId == current.projectId,
        );
        if (match != null &&
            match.projectName != null &&
            match.projectName!.isNotEmpty) {
          current.projectName = match.projectName;
          scheduleController.selectedProject.refresh();
          await LocalPreference.setSelectedProject(current);
        }
      }
    }
  }

  // Method to update selected role
  Future<void> updateRole(String role) async {
    selectedRole.value = role;
    await LocalPreference.setRole(role);

    // Notify/refresh active module controllers if registered
    try {
      if (Get.isRegistered<dynamic>(tag: 'ObservationItemsController') ||
          Get.isRegistered<dynamic>()) {
        // Safe check for observation controller
      }
    } catch (_) {}
  }

  @override
  void onInit() {
    loadName();
    super.onInit();
  }
}
