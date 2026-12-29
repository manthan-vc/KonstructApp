// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../../apiservices/core_http.dart';
import '../../../../constant/application_url.dart';
import '../../../../sessions/local_preference.dart';
import '../../MIRForm/projects_model.dart';

class MonitoringProjectData {
  final Projects project;
  final int milestoneInProgress;
  final int delayDays;
  final double pendingPercent;
  final String nextMilestone;
  final List<String> wings;
  int selectedWingIndex;

  MonitoringProjectData({
    required this.project,
    required this.milestoneInProgress,
    required this.delayDays,
    required this.pendingPercent,
    required this.nextMilestone,
    required this.wings,
    this.selectedWingIndex = 0,
  });
}

class MonitoringController extends GetxController {
  final projects = <Projects>[].obs;
  final monitoringData = <MonitoringProjectData>[].obs;
  final selectedProject = Rx<Projects?>(null);
  final isLoadingProjects = false.obs;

  static final List<MonitoringProjectData> _staticFallback = [
    MonitoringProjectData(
      project: Projects(
        id: 1,
        name: 'Mayfair Marvel, Malad',
        organizationId: 1,
        image: '',
        createdBy: 1,
        buildings: [],
        skipSupervisory: false,
        checklistRepoetory: false,
        makerToChechker: false,
      ),
      milestoneInProgress: 16,
      delayDays: 20,
      pendingPercent: 0.60,
      nextMilestone: '20 Jun',
      wings: ['Wing A', 'Wing B', 'Wing C', 'Wing D'],
    ),
    MonitoringProjectData(
      project: Projects(
        id: 2,
        name: 'Skyline Heights, Andheri',
        organizationId: 1,
        image: '',
        createdBy: 1,
        buildings: [],
        skipSupervisory: false,
        checklistRepoetory: false,
        makerToChechker: false,
      ),
      milestoneInProgress: 8,
      delayDays: 5,
      pendingPercent: 0.35,
      nextMilestone: '12 Jul',
      wings: ['Block 1', 'Block 2', 'Block 3'],
    ),
    MonitoringProjectData(
      project: Projects(
        id: 3,
        name: 'Green Valley, Thane',
        organizationId: 1,
        image: '',
        createdBy: 1,
        buildings: [],
        skipSupervisory: false,
        checklistRepoetory: false,
        makerToChechker: false,
      ),
      milestoneInProgress: 23,
      delayDays: 0,
      pendingPercent: 0.75,
      nextMilestone: '30 Aug',
      wings: ['Tower A', 'Tower B'],
    ),
  ];

  Future fetchProjects() async {
    try {
      isLoadingProjects.value = true;
      final orgID = await LocalPreference.getOrg();
      if (orgID == 0) {
        Fluttertoast.showToast(
          msg: 'Organization ID not found',
          toastLength: Toast.LENGTH_LONG,
        );
        _useFallbackData();
        return;
      }

      String url =
          '${ApplicationUrl.baseUrl}projects/projects/by_ownership/?organization_id=$orgID';
      final response = await getHttp(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        ProjectModel projectModel = ProjectModel.fromJson(data);
        projects.value = projectModel.projects ?? [];
        if (projects.isEmpty) {
          _useFallbackData();
        } else {
          _buildMonitoringData();
        }
      } else {
        _useFallbackData();
        Fluttertoast.showToast(
          msg: 'Failed to load projects',
          toastLength: Toast.LENGTH_LONG,
        );
      }
    } catch (e) {
      _useFallbackData();
      Fluttertoast.showToast(
        msg: 'Error loading projects: $e',
        toastLength: Toast.LENGTH_LONG,
      );
    } finally {
      isLoadingProjects.value = false;
    }
  }

  void _useFallbackData() {
    monitoringData.value = List.from(_staticFallback);
  }

  void _buildMonitoringData() {
    monitoringData.value = projects.map((p) {
      final wings = p.buildings.isNotEmpty
          ? p.buildings.map((b) => b.name).toList()
          : <String>['Wing A'];
      return MonitoringProjectData(
        project: p,
        milestoneInProgress: 0,
        delayDays: 0,
        pendingPercent: 0.0,
        nextMilestone: '--',
        wings: wings,
      );
    }).toList();
  }

  void selectWing(int projectIndex, int wingIndex) {
    if (projectIndex < monitoringData.length) {
      monitoringData[projectIndex].selectedWingIndex = wingIndex;
      monitoringData.refresh();
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchProjects();
  }
}
