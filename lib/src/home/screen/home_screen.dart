// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/image_constant.dart';
import 'package:konstruct/sessions/local_preference.dart';
import 'package:konstruct/src/checklist/screen/check_list_screen.dart';
import 'package:konstruct/src/home/controller/home_controller.dart';
import 'package:konstruct/src/home/model/checklist_alert_model.dart';
import 'package:konstruct/src/project/screen/floor_level_checklist_screen.dart';
import 'package:konstruct/src/project/screen/tower_schedule_question_screen.dart';
import 'package:konstruct/widget/toast_dialog.dart';
import '../../../widget/custom_text_t.dart';
import '../../notification/screen/notification_screen.dart';
import '../../profile/controller/schedule_controller.dart';
import '../../profile/model/profile_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final homeController = Get.put(HomeController());
  final ScheduleController scheduleController = Get.put(ScheduleController());

  late TabController _tabController;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  bool _isOffline = false;

  // Classic Industrial Modern Palette
  static const Color _bgCanvas = Color(0xFFF4F6F9);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _inkPrimary = Color(0xFF141C2B);
  static const Color _inkSecondary = Color(0xFF526072);
  static const Color _inkMuted = Color(0xFF8390A2);
  static const Color _borderSubtle = Color(0xFFE3E8F0);
  static const Color _cobaltDeep = Color(0xFF2548D8);
  static const Color _cyanAccent = Color(0xFF0EA5C6);
  static const Color _amberStatus = Color(0xFFD97706);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 1, vsync: this);
    _checkInitialConnectivity();
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final isOffline = results.contains(ConnectivityResult.none);
      if (mounted && isOffline != _isOffline) {
        setState(() {
          _isOffline = isOffline;
        });
      }
    });

    _initializeHomeData();
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
    });
  }

  Future<void> _initializeHomeData() async {
    await homeController.loadName();
    scheduleController.fetchProject();
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    if (mounted) {
      setState(() {
        _isOffline = result.contains(ConnectivityResult.none);
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _bgCanvas,
        body: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return [
              // ─── 1. Clean Architectural Top Bar ───────────────────────────
              SliverAppBar(
                backgroundColor: _bgCanvas,
                surfaceTintColor: _bgCanvas,
                elevation: 0,
                scrolledUnderElevation: 0.5,
                pinned: true,
                floating: false,
                toolbarHeight: 64,
                expandedHeight: 64,
                titleSpacing: 18,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('EEEE, d MMM yyyy')
                          .format(DateTime.now())
                          .toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: _inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Obx(() => TText(
                          "Hello ${homeController.name}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _inkPrimary,
                            fontFamily: "Inter",
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        )),
                  ],
                ),
                actions: [
                  _buildHeaderActionButton(
                    icon: Icons.qr_code_scanner_rounded,
                    tooltip: 'Scan QR',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Get.toNamed('/qr-scanner');
                    },
                  ),
                  const SizedBox(width: 10),
                  _buildHeaderActionButton(
                    icon: Icons.notifications_none_rounded,
                    tooltip: 'Notifications',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Get.to(() => const NotificationScreen());
                    },
                  ),
                  const SizedBox(width: 18),
                ],
                bottom: _isOffline
                    ? PreferredSize(
                        preferredSize: const Size.fromHeight(28),
                        child: Container(
                          height: 28,
                          width: double.infinity,
                          color: const Color(0xFFDC2626),
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.wifi_off_rounded,
                                  size: 13, color: Colors.white),
                              SizedBox(width: 6),
                              TText(
                                "You're offline",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Inter",
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : null,
              ),

              // ─── 2. Signature Active Site Hero Card (Project + Role Fused) ─
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
                  child: _buildActiveSiteHeroCard(context),
                ),
              ),

              // ─── 3. Schedules Section Header ──────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  color: _bgCanvas,
                  padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const TText(
                            "Schedules",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: _inkPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  ColorConstant.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: ColorConstant.primary
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: ColorConstant.primary,
                                ),
                                SizedBox(width: 5),
                                TText(
                                  "Ongoing",
                                  style: TextStyle(
                                    fontFamily: "Inter",
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: ColorConstant.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Obx(() {
                        final totalCount = scheduleController
                            .projectListNotification
                            .fold<int>(
                                0,
                                (sum, p) =>
                                    sum + (p.notifications?.length ?? 0));
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _surfaceWhite,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _borderSubtle),
                          ),
                          child: Text(
                            totalCount == 1
                                ? '1 Pending'
                                : '$totalCount Pending',
                            style: const TextStyle(
                              fontFamily: "Inter",
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _inkSecondary,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: Obx(() {
            if (scheduleController.isLoading.value &&
                scheduleController.projectList.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.6,
                  valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                ),
              );
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _notificationList(
                  scheduleController.projectListNotification,
                  scheduleController,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  /// Sleek squircle header action button (QR / Notification)
  Widget _buildHeaderActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderSubtle, width: 1),
              boxShadow: [
                BoxShadow(
                  color: _inkPrimary.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: _inkPrimary),
          ),
        ),
      ),
    );
  }

  /// Signature Active Site Hero Card fusing the construction banner photo,
  /// project selector, and role switcher into one cohesive industrial centerpiece.
  Widget _buildActiveSiteHeroCard(BuildContext context) {
    return Container(
      height: 194,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _inkPrimary.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Project Construction Background Image
            Image.asset(
              ImageConstant.projectConstruction,
              fit: BoxFit.cover,
            ),

            // Architectural Gradient Scrim for Crisp Legibility
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x550F172A),
                    Color(0x280F172A),
                    Color(0xD90E1625),
                  ],
                  stops: [0.0, 0.38, 1.0],
                ),
              ),
            ),

            // Top Cobalt-to-Cyan Hairline Structural Accent
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_cobaltDeep, _cyanAccent],
                    ),
                  ),
                ),
              ),
            ),

            // Card Controls & Active Site Info
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Role Selector Glass Chip + Date Tag
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Role Selector Pill
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _showRolesDialog(context, scheduleController);
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _inkPrimary.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: _cyanAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Obx(() {
                                  final role =
                                      homeController.selectedRole.value.trim();
                                  return ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 145),
                                    child: Text(
                                      role.isNotEmpty ? role : "Select Role",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        fontFamily: "Inter",
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Subtle Live Site Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          DateFormat('d MMM').format(DateTime.now()),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            fontFamily: "Inter",
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Bottom Row: Active Project Selector Bar
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _showProjectDialog(context);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: ColorConstant.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.apartment_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ACTIVE PROJECT',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.4,
                                      color:
                                          Colors.white.withValues(alpha: 0.72),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Obx(() {
                                    final selected = scheduleController
                                        .selectedProject.value;
                                    String projectName =
                                        _getProjectDisplayName(selected);
                                    if (projectName == "Select Project" &&
                                        homeController.accessList.isNotEmpty) {
                                      projectName = _getProjectDisplayName(
                                          homeController.accessList.first);
                                    }
                                    return Text(
                                      projectName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.2,
                                        fontFamily: "Inter",
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Switch',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationList(
      List<Projects> projects, ScheduleController controller) {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2.6,
          valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
        ),
      );
    }
    if (projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: _surfaceWhite,
                  shape: BoxShape.circle,
                  border: Border.all(color: _borderSubtle),
                ),
                child: const Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 30,
                  color: _inkMuted,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                "No Task Available",
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "You're all caught up on pending inspections.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "Inter",
                  fontSize: 12.5,
                  color: _inkMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final proj = projects[index];
        final items = proj.notifications ?? [];

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Project Group Header
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 3.5,
                      height: 15,
                      decoration: BoxDecoration(
                        color: ColorConstant.primary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        proj.projectName ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: "Inter",
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                          color: _inkPrimary,
                        ),
                      ),
                    ),
                    Text(
                      "${items.length} ${items.length == 1 ? 'task' : 'tasks'}",
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _inkMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // Notification Task Cards
              if (items.isNotEmpty)
                ...items.map(
                    (notification) => _buildNotificationTaskCard(notification))
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _surfaceWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borderSubtle),
                  ),
                  child: const Text(
                    "No notifications",
                    style: TextStyle(
                      fontFamily: "Inter",
                      fontSize: 13,
                      color: _inkMuted,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// High-craft inspection task card with scope badge, checklist counter & clear CTA
  Widget _buildNotificationTaskCard(Notifications notification) {
    final scope = (notification.scopeType ?? '').toLowerCase();
    final _ScopeStyle scopeStyle = _resolveScopeStyle(scope);

    Future<void> openTask() async {
      HapticFeedback.selectionClick();
      final role = await LocalPreference.getRole();
      if (notification.scopeType == "flat") {
        Get.to(() => CheckListScreen(
              projectId: notification.filters?.projectId.toString() ?? "",
              flatID: notification.filters?.flatId.toString() ?? "",
              towerID: notification.filters?.towerId.toString() ?? "",
              levelID: notification.filters?.levelId.toString() ?? "",
              phaseID: notification.filters?.phaseId.toString() ?? "",
            ));
      } else if (notification.scopeType == "floor") {
        Get.to(() => FloorLevelChecklistScreen(
              mode: role,
              projectID: notification.filters?.projectId.toString() ?? "",
              phaseID: notification.filters?.phaseId.toString() ?? "",
              towerName: notification.tower?.name ?? "",
              towerID: notification.filters?.towerId.toString() ?? "",
              floorID: notification.filters?.levelId.toString() ?? "",
            ));
      } else if (notification.scopeType == "tower") {
        Get.to(() => TowerScheduleQuestionScreen(
              mode: role,
              projectId: notification.filters?.projectId.toString() ?? "",
              phaseId: notification.filters?.phaseId.toString() ?? "",
              towerID: notification.filters?.towerId.toString() ?? "",
              buildingId: notification.filters?.towerId.toString() ?? "",
            ));
      } else {
        showToastDialog(msg: "Scope not defined");
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: openTask,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderSubtle, width: 1),
              boxShadow: [
                BoxShadow(
                  color: _inkPrimary.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Scope Type Pill + Checklist Count Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scopeStyle.color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            scopeStyle.icon,
                            size: 13,
                            color: scopeStyle.color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            scopeStyle.label,
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: scopeStyle.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (notification.checklistCount != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _bgCanvas,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: _borderSubtle),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.fact_check_outlined,
                              size: 12.5,
                              color: _inkSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "${notification.checklistCount} ${notification.checklistCount == 1 ? 'Checklist' : 'Checklists'}",
                              style: const TextStyle(
                                fontFamily: "Inter",
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 11),

                // Main Notification Message
                Text(
                  notification.message ?? "",
                  style: const TextStyle(
                    fontFamily: "Inter",
                    fontSize: 13.8,
                    fontWeight: FontWeight.w600,
                    height: 1.42,
                    color: _inkPrimary,
                  ),
                ),

                const SizedBox(height: 12),

                // Subtle Divider
                Container(
                  height: 1,
                  color: _borderSubtle.withValues(alpha: 0.7),
                ),

                const SizedBox(height: 10),

                // Bottom Footer Row: Pending Status + View CTA
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.5,
                          height: 6.5,
                          decoration: const BoxDecoration(
                            color: _amberStatus,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Pending inspection',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: _inkMuted,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: ColorConstant.primary.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "View",
                            style: TextStyle(
                              fontFamily: "Inter",
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ColorConstant.primary,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: ColorConstant.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _ScopeStyle _resolveScopeStyle(String scope) {
    switch (scope) {
      case 'flat':
        return const _ScopeStyle(
          label: 'FLAT',
          icon: Icons.door_front_door_outlined,
          color: ColorConstant.primary,
        );
      case 'floor':
        return const _ScopeStyle(
          label: 'FLOOR',
          icon: Icons.layers_outlined,
          color: _cyanAccent,
        );
      case 'tower':
        return const _ScopeStyle(
          label: 'TOWER',
          icon: Icons.domain_rounded,
          color: Color(0xFF4F46E5),
        );
      default:
        return const _ScopeStyle(
          label: 'INSPECTION',
          icon: Icons.assignment_outlined,
          color: _inkSecondary,
        );
    }
  }

  String _getProjectDisplayName(Accesses? project) {
    if (project == null) return "Select Project";
    final name = project.projectName?.trim();
    if (name != null && name.isNotEmpty && name != 'N/A') {
      return name;
    }
    final bName = project.buildingName?.trim();
    if (bName != null && bName.isNotEmpty) {
      return bName;
    }
    if (project.projectId != null && project.projectId != 0) {
      return "Project #${project.projectId}";
    }
    return "Select Project";
  }

  /// Modern rounded Bottom Sheet for selecting the active project
  void _showProjectDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.65,
          ),
          decoration: const BoxDecoration(
            color: _surfaceWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Project',
                        style: TextStyle(
                          color: _inkPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          fontFamily: "Inter",
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: _inkMuted),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: _borderSubtle),
                Flexible(
                  child: Obx(() => ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                        itemCount: homeController.accessList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final project = homeController.accessList[index];
                          final isSelected = scheduleController
                                  .selectedProject.value?.projectId ==
                              project.projectId;
                          final displayName = _getProjectDisplayName(project);

                          return Material(
                            color: isSelected
                                ? ColorConstant.primary.withValues(alpha: 0.07)
                                : _bgCanvas,
                            borderRadius: BorderRadius.circular(13),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(13),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                scheduleController.onProjectSelected(project);
                                Navigator.of(sheetContext).pop();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: isSelected
                                        ? ColorConstant.primary
                                        : _borderSubtle,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.apartment_rounded,
                                      size: 19,
                                      color: isSelected
                                          ? ColorConstant.primary
                                          : _inkSecondary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        displayName,
                                        style: TextStyle(
                                          color: isSelected
                                              ? ColorConstant.primary
                                              : _inkPrimary,
                                          fontSize: 14.5,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontFamily: "Inter",
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 20,
                                        color: ColorConstant.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      )),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Modern rounded Bottom Sheet for switching the active user role
  void _showRolesDialog(BuildContext context, ScheduleController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.55,
          ),
          decoration: const BoxDecoration(
            color: _surfaceWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Role',
                        style: TextStyle(
                          color: _inkPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          fontFamily: "Inter",
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: _inkMuted),
                        onPressed: () => Navigator.of(sheetContext).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: _borderSubtle),
                Flexible(
                  child: Obx(() => ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                        itemCount: homeController.rolesList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final role = homeController.rolesList[index];
                          final isSelected =
                              homeController.selectedRole.value == role;

                          return Material(
                            color: isSelected
                                ? ColorConstant.primary.withValues(alpha: 0.07)
                                : _bgCanvas,
                            borderRadius: BorderRadius.circular(13),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(13),
                              onTap: () async {
                                HapticFeedback.selectionClick();
                                await homeController.updateRole(role);
                                controller.fetchNotifications(controller
                                        .selectedProject.value?.projectId
                                        .toString() ??
                                    "");
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: isSelected
                                        ? ColorConstant.primary
                                        : _borderSubtle,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.badge_outlined,
                                      size: 19,
                                      color: isSelected
                                          ? ColorConstant.primary
                                          : _inkSecondary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        role,
                                        style: TextStyle(
                                          color: isSelected
                                              ? ColorConstant.primary
                                              : _inkPrimary,
                                          fontSize: 14.5,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontFamily: "Inter",
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 20,
                                        color: ColorConstant.primary,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      )),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ScopeStyle {
  final String label;
  final IconData icon;
  final Color color;

  const _ScopeStyle({
    required this.label,
    required this.icon,
    required this.color,
  });
}
