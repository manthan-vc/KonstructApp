// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/controller/check_list_controller.dart';
import 'package:konstruct/src/checklist/screen/add/add_checklist_screen.dart';
import 'package:konstruct/src/checklist/screen/check_list_screen.dart';
import 'package:konstruct/src/checklist/screen/sync_pending_checklist_screen.dart';
import 'package:konstruct/src/project/model/flat_level_model.dart';
import 'package:konstruct/src/project/screen/floor_level_checklist_screen.dart';
import 'package:konstruct/src/project/screen/floor_level_report_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../widget/custom_text_t.dart';
import '../controller/floor_level_checklist_controller.dart';

class UnitsScreen extends StatefulWidget {
  const UnitsScreen({
    super.key,
    required this.projectID,
    required this.towerName,
    required this.phaseID,
    required this.towerID,
    required this.floor,
    this.phaseName,
  });

  final String projectID;
  final String phaseID;
  final String? phaseName;
  final String towerName;
  final String towerID;
  final FlatLevelModel floor;

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  final _checkListController = Get.put(CheckListController());
  final controller = Get.put(FloorLevelChecklistController());

  // ─── Helpers ──────────────────────────────────────────────────────────────

  bool get _isAnyDownloadInProgress =>
      _checkListController.unitDownloading.isNotEmpty;

  Future<bool> _onWillPop() async {
    if (_isAnyDownloadInProgress) {
      _showDownloadWarningToast(
        'Download in progress! Please wait, leaving now may cause data corruption.',
        Toast.LENGTH_LONG,
      );
      return false;
    }
    return true;
  }

  void _navigateIfNotDownloading(Widget screen) {
    if (_isAnyDownloadInProgress) {
      _showDownloadWarningToast(
        'Download in progress! Please wait until download completes.',
        Toast.LENGTH_LONG,
      );
      return;
    }
    Get.to(() => screen);
  }

  void _showDownloadWarningToast(String msg, Toast length) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: length,
      gravity: ToastGravity.CENTER,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  // ─── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      final role = await LocalPreference.getRole();
      if (role.trim().toLowerCase() == "intializer") {
        await controller.fetchInitConTText(
          projectID: widget.projectID,
          phaseID: widget.phaseID,
          towerID: widget.towerID,
          levelID: widget.floor.id.toString(),
        );
      }
      await controller.fetchTowerChecklistData(
        projectId: widget.projectID,
        phaseId: widget.phaseID,
        towerId: widget.towerID,
        buildingId: widget.towerID,
        levelId: widget.floor.id.toString(),
      );
    });
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final flats = widget.floor.flats ?? [];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: _buildAppBar(),
        body: flats.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: flats.length,
                itemBuilder: (context, index) {
                  final flat = flats[index];
                  final flatId = flat.id?.toString() ?? '';
                  return _buildUnitCard(flat, flatId);
                },
              ),
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: ColorConstant.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        onPressed: () async {
          final canPop = await _onWillPop();
          if (canPop) Get.back();
        },
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TText(
            widget.towerName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: 0.3,
            ),
          ),
          TText(
            widget.floor.name ?? '',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.80),
              fontSize: 12,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
      actions: [
        _buildAppBarAction(
          icon: Icons.add_circle_outline,
          tooltip: 'Add Checklist',
          onPressed: () => _navigateIfNotDownloading(
            AddChecklistScreen(
              projectID: widget.projectID,
              flatID: "",
              towerID: widget.towerID,
              levelID: widget.floor.id.toString(),
              type: "floor",
              initialPhaseId: widget.phaseID,
              initialPhaseName: widget.phaseName,
            ),
          ),
        ),
        _buildAppBarAction(
          icon: Icons.receipt_long_outlined,
          tooltip: 'View Report',
          onPressed: () async {
            final role = await LocalPreference.getRole();
            Get.to(() => FloorLevelReportScreen(
                  appbar: "${widget.towerName} / ${widget.floor.name}",
                  buildingId: int.tryParse(widget.towerID.toString()) ?? 0,
                  levelId: int.tryParse((widget.floor.id ?? 0).toString()) ?? 0,
                  projectId: int.tryParse(widget.projectID.toString()) ?? 0,
                  towerId: int.tryParse(widget.towerID.toString()) ?? 0,
                  phaseId: int.tryParse(widget.phaseID.toString()) ?? 0,
                  roleId: role.toString(),
                ));
          },
        ),
        Obx(() {
          final count = controller.floorNotificationCount.value;
          return _buildAppBarAction(
            icon: Icons.checklist_outlined,
            tooltip: 'Floor Checklist',
            badgeCount: count,
            onPressed: () async {
              final role = await LocalPreference.getRole();
              if (controller.floorChecklistResponse.value != null) {
                Get.to(() => FloorLevelChecklistScreen(
                      mode: role,
                      phaseID: widget.phaseID,
                      towerID: widget.towerID,
                      floorID: widget.floor.id.toString(),
                      projectID: widget.projectID,
                      towerName: widget.towerName,
                    ));
              } else {
                showToastDialog(msg: "No Checklist Available");
              }
            },
          );
        }),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildAppBarAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    int badgeCount = 0,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: badgeCount > 0
            ? Badge(
                backgroundColor: ColorConstant.red,
                label: TText(
                  badgeCount.toString(),
                  style: const TextStyle(fontSize: 10),
                ),
                child: Icon(icon, color: Colors.white),
              )
            : Icon(icon, color: Colors.white),
      ),
    );
  }

  // ─── Unit Card ────────────────────────────────────────────────────────────

  Widget _buildUnitCard(dynamic flat, String flatId) {
    return GestureDetector(
      onTap: () => _navigateIfNotDownloading(CheckListScreen(
        projectId: widget.projectID,
        flatID: flat?.id?.toString() ?? "",
        phaseID: widget.phaseID,
        phaseName: widget.phaseName,
        levelID: widget.floor.id.toString(),
        towerID: widget.towerID,
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.055),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Unit icon avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ColorConstant.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.door_front_door_outlined,
                  color: ColorConstant.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),

              // Unit info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      flat?.number?.toString() ?? "N/A",
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 3),
                    TText(
                      flat?.flattype?.typeName ?? "Unknown Type",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              // Action buttons
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildCardIconButton(
                    icon: Icons.add_circle_outline,
                    tooltip: 'Add Checklist',
                    color: ColorConstant.primary,
                    onPressed: () => _navigateIfNotDownloading(
                      AddChecklistScreen(
                        projectID: widget.projectID,
                        flatID: flat!.id.toString(),
                        towerID: widget.towerID,
                        levelID: widget.floor.id.toString(),
                        type: "unit",
                        initialPhaseId: widget.phaseID,
                        initialPhaseName: widget.phaseName,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _buildDownloadButton(flatId),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Card Icon Button ─────────────────────────────────────────────────────

  Widget _buildCardIconButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }

  // ─── Download Button ──────────────────────────────────────────────────────

  Widget _buildDownloadButton(String flatId) {
    return FutureBuilder(
      future: _checkListController.isUnitCached(widget.projectID, flatId),
      builder: (context, snapshot) {
        return Obx(() {
          final k = _checkListController.unitKey(widget.projectID, flatId);
          final downloading = _checkListController.unitDownloading.contains(k);
          final progress = _checkListController.unitDownloadProgress[k];
          final cached = _checkListController.unitDownloaded.contains(k) ||
              (snapshot.data == true);
          final isDone = cached && (progress == null || progress >= 1.0);

          if (downloading) {
            return SizedBox(
              width: 36,
              height: 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      value:
                          (progress != null && progress > 0 && progress <= 1.0)
                              ? progress
                              : null,
                      valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                      backgroundColor:
                          ColorConstant.primary.withValues(alpha: 0.15),
                    ),
                  ),
                  Icon(
                    Icons.cloud_download_outlined,
                    size: 14,
                    color: ColorConstant.primary,
                  ),
                ],
              ),
            );
          }

          return Tooltip(
            message: isDone ? 'Downloaded for Offline' : 'Download for Offline',
            child: InkWell(
              onTap: () async {
                if (_checkListController.unitDownloading.contains(k)) {
                  Fluttertoast.showToast(
                    msg: 'Download already in progress',
                    toastLength: Toast.LENGTH_SHORT,
                  );
                  return;
                }

                final online = await _checkListController.isOnline();
                if (!online) {
                  Fluttertoast.showToast(
                    msg:
                        'Internet connection required to download for offline use',
                    toastLength: Toast.LENGTH_LONG,
                    backgroundColor: Colors.orange,
                    textColor: Colors.white,
                  );
                  return;
                }

                Fluttertoast.showToast(
                  msg:
                      "Download started. Please don't leave this screen until complete.",
                  toastLength: Toast.LENGTH_SHORT,
                  backgroundColor: ColorConstant.primary,
                  textColor: Colors.white,
                );

                _checkListController.downloadUnitForOffline(
                  widget.projectID,
                  flatId,
                  widget.phaseID,
                  widget.towerID,
                  widget.floor.id.toString(),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDone
                      ? Colors.green.withValues(alpha: 0.10)
                      : ColorConstant.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isDone
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_download_outlined,
                  size: 18,
                  color: isDone ? Colors.green.shade600 : ColorConstant.primary,
                ),
              ),
            ),
          );
        });
      },
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.meeting_room_outlined,
            size: 56,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 14),
          TText(
            "No units found on this floor",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
