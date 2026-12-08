import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/screen/tabs/assign_to_me_screen.dart';
import 'package:konstruct/src/checklist/screen/tabs/available_to_me_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/constant/color_constant.dart'; // Adjust path as needed
import 'package:konstruct/widget/custom_text_t.dart';
import 'flat_report_screen.dart';

class CheckListScreen extends StatefulWidget {
  const CheckListScreen({
    super.key,
    required this.projectId,
    required this.flatID,
    this.phaseID,
    this.towerID,
    this.levelID,
  });

  final String projectId;
  final String flatID;
  final String? phaseID;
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
              decoration: BoxDecoration(
                color: ColorConstant.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: ColorConstant.grey.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: ColorConstant.primary,
                unselectedLabelColor: ColorConstant.grey,
                indicatorColor: ColorConstant.primary,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
                tabs: const [
                  Tab(child: TText("Available To Me")),
                  Tab(child: TText("Assign To Me")),
                ],
              ),
            ),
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
      ),
    );
  }
}
