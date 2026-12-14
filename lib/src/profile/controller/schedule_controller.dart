// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/apiServices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/profile/model/profile_model.dart';
import 'package:konstruct/src/profile/model/schedule_model.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../home/model/checklist_alert_model.dart';

class ScheduleController extends GetxController {
  RxBool isLoading = false.obs;
  var scheduleModel = Rxn<ScheduleModel>();
  var scheduleList = <Results>[].obs;
  var projectList = <Accesses>[].obs;
  var selectedProject = Rxn<Accesses>();

  void onProjectSelected(Accesses project) async {
    await LocalPreference.setSelectedProject(project);
    selectedProject.value = project;
    // fetchSchedule(project.projectId!.toString());
    fetchNotifications(project.projectId!.toString());
  }

  void fetchProject() async {
    final savedProject = await LocalPreference.getSelectedProject();
    projectList.value = await LocalPreference.getAccessList() ?? [];
    if (savedProject != null) {
      final matched = projectList.firstWhereOrNull(
        (p) => p.projectId == savedProject.projectId,
      );
      selectedProject.value = matched ?? savedProject;
      if (selectedProject.value?.projectId != null) {
        await fetchNotifications(selectedProject.value!.projectId.toString());
      }
    } else if (projectList.isNotEmpty) {
      selectedProject.value = projectList.first;
      await LocalPreference.setSelectedProject(projectList.first);
      if (projectList.first.projectId != null) {
        await fetchNotifications(projectList.first.projectId.toString());
      }
    }
  }

  Future<void> fetchSchedule(String id) async {
    try {
      isLoading.value = true;
      String url = ApplicationUrl.fetchSchedule + id;
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        scheduleModel.value = ScheduleModel.fromJson(parsed);
        final allSchedules = scheduleModel.value?.results ?? [];
        scheduleList.value =
            allSchedules.where((item) => isPendingSchedule(item)).toList();
        isLoading.value = false;
      } else {
        showToastDialog(msg: "${response.statusCode} Failed to load Schedule");
        isLoading.value = false;
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('ClientException') ||
          e.toString().contains('Failed host lookup')) {
        showToastDialog(
            msg: "Network not available. Please check your connection.");
      } else {
        showToastDialog(msg: "Failed to load Schedule");
      }
      isLoading.value = false;
    }
  }

  // RxBool isLoading = false.obs;

  var notificationModel = Rxn<ChecklistAlertModel>();
  var projectListNotification = <Projects>[].obs;

  Future<void> fetchNotifications(String projectID) async {
    try {
      isLoading.value = true;
      String role = await LocalPreference.getRole();
      if (role.trim().isEmpty) {
        final roles = await LocalPreference.getRoleList() ?? [];
        if (roles.isNotEmpty) {
          role = roles.first;
          await LocalPreference.setRole(role);
        }
      }
      if (role.trim().toLowerCase() == "intializer") {
        isLoading.value = false;
        notificationModel.value == null;
        projectListNotification.clear();
        return;
      }
      String url =
          "${ApplicationUrl.baseUrlCheckList}assigned-checklist-notifications/?role_id=$role";
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        notificationModel.value = ChecklistAlertModel.fromJson(parsed);
        final allProjects = notificationModel.value?.projects ?? [];
        projectListNotification.value = allProjects
            .where((proj) => proj.projectId.toString() == projectID)
            .toList();
        isLoading.value = false;
      } else {
        showToastDialog(
            msg: "${response.statusCode} Failed to load notifications");
        isLoading.value = false;
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('ClientException') ||
          e.toString().contains('Failed host lookup')) {
        showToastDialog(
            msg: "Network not available. Please check your connection.");
      } else {
        showToastDialog(msg: "Failed to load notifications");
      }
      isLoading.value = false;
    }
  }

  bool isPendingSchedule(Results item) {
    if (item.endDate == null) return false;

    final endDate = DateTime.tryParse(item.endDate!);
    if (endDate == null) return false;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final endOnlyDate = DateTime(endDate.year, endDate.month, endDate.day);

    return endOnlyDate.isAtSameMomentAs(todayDate) ||
        endOnlyDate.isAfter(todayDate);
  }

  @override
  void onInit() {
    super.onInit();
    fetchProject();
  }
}
