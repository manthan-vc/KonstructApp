// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/screen/add/add_checklist_screen.dart';
import 'package:konstruct/src/checklist/screen/tabs/assign_to_me_screen.dart';
import 'package:konstruct/src/checklist/screen/tabs/available_to_me_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_text_t.dart';
import 'flat_report_screen.dart';

import 'package:konstruct/constant/color_constant.dart'; // Adjust path as needed

class CheckListScreen extends StatefulWidget {
  const CheckListScreen({
    super.key,
    required this.projectId,
    required this.flatID,
    this.phaseID,
    this.phaseName,
    this.towerID,
    this.levelID,
  });

  final String projectId;
  final String flatID;
  final String? phaseID;
  final String? phaseName;
  final String? towerID;
  final String? levelID;

  @override
  State<CheckListScreen> createState() => _CheckListScreenState();
}

class _CheckListScreenState extends State<CheckListScreen>
    with SingleTickerProviderStateMixin {
  final CheckListController checkListController =
      Get.put(CheckListController());
  late TabController _tabController;
  String? _userRole;
  bool _isLoadingUserRole = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    try {
      final userRole = await LocalPreference.getRole();
      if (mounted) {
        setState(() {
          _userRole = userRole;
          _isLoadingUserRole = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingUserRole = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FB),
        appBar: CustomAppBar(title: "CheckList", action:
                // _isLoadingUserRole
                //     ? null
                //     : (_userRole != null && _userRole == "CHECKER")
                //     ?
                [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              final intFlatId = int.tryParse(widget.flatID) ?? 0;
              Get.to(() => FlatReportScreen(flatId: intFlatId));
            },
          ),
        ]
            // : null,
            ),
        body: Column(
          children: [
            Container(
              color: ColorConstant.white,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TabBar(
                  controller: _tabController,
                  dividerColor: Colors.transparent,
                  labelColor: ColorConstant.primary,
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicator: BoxDecoration(
                    color: ColorConstant.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13.5,
                  ),
                  tabs: const [
                    Tab(child: TText("Available To Me")),
                    Tab(child: TText("Assign To Me")),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  AvailableToMeScreen(
                    projectId: widget.projectId,
                    flatID: widget.flatID,
                    towerID: widget.towerID ?? "",
                    levelID: widget.levelID ?? "",
                    phaseID: widget.phaseID ?? "",
                  ),
                  AssignToMeScreen(
                    projectId: widget.projectId,
                    flatID: widget.flatID,
                    towerID: widget.towerID ?? "",
                    levelID: widget.levelID ?? "",
                    phaseID: widget.phaseID ?? "",
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final isAvailableTab = _tabController.index == 0;
            final selectedRoomId = isAvailableTab
                ? checkListController.activeAvailableRoomId.value
                : checkListController.activeAssignedRoomId.value;
            final selectedRoomName = isAvailableTab
                ? checkListController.activeAvailableRoomName.value
                : checkListController.activeAssignedRoomName.value;
            await Get.to(
              () => AddChecklistScreen(
                projectID: widget.projectId,
                flatID: widget.flatID,
                towerID: widget.towerID ?? "",
                levelID: widget.levelID ?? "",
                type: "unit",
                initialPhaseId: widget.phaseID,
                initialPhaseName: widget.phaseName,
                initialRoomId: selectedRoomId,
                initialRoomName: selectedRoomName,
              ),
            );
            checkListController.isInitialized.value = false;
            await checkListController.init(
              projectId: widget.projectId,
              flatID: widget.flatID,
              towerID: widget.towerID ?? "",
              levelID: widget.levelID ?? "",
              phaseID: widget.phaseID ?? "",
            );
          },
          backgroundColor: ColorConstant.primary,
          foregroundColor: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add_rounded, size: 26),
        ),
      ),
    );
  }
}
