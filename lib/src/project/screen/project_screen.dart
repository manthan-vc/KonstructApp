// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/project/controller/project_controller.dart';
import 'package:konstruct/src/project/screen/units_screen.dart';
import 'package:konstruct/widget/custom_image_widget.dart';
import '../../../sessions/local_preference.dart';
import '../../../widget/custom_text_t.dart';
import '../../checklist/screen/add/add_checklist_screen.dart';
import '../../checklist/screen/sync_pending_checklist_screen.dart';
import '../../home/model/checklist_details_screen.dart';
import 'tower_schedule_question_screen.dart';

class ProjectScreen extends StatefulWidget {
  const ProjectScreen({super.key});

  @override
  State<ProjectScreen> createState() => _ProjectScreenState();
}

class _ProjectScreenState extends State<ProjectScreen> {
  final projectController = Get.put(ProjectController());
  String? _userRole;
  bool _isLoadingRole = true;

  double fabTop = 0;
  double fabLeft = 0;
  bool _fabInitialized = false;

  // Track expanded state per tower purely for rotating chevron indicator
  final Map<String, bool> _expandedTowers = {};

  // Classic Industrial Modern Palette (cohesive with Home, Login & Splash)
  static const Color _bgCanvas = Color(0xFFF4F6F9);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _surfaceSubtle = Color(0xFFF8FAFC);
  static const Color _inkPrimary = Color(0xFF141C2B);
  static const Color _inkSecondary = Color(0xFF526072);
  static const Color _inkMuted = Color(0xFF8390A2);
  static const Color _borderSubtle = Color(0xFFE3E8F0);
  static const Color _cobaltDeep = Color(0xFF2548D8);
  static const Color _cyanAccent = Color(0xFF0EA5C6);

  // ─── Lifecycle ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    projectController.selectedTowerPhase.clear();
    projectController.initializeData();
    _loadUserRole();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final size = MediaQuery.sizeOf(context);
      setState(() {
        fabLeft = size.width - 178;
        fabTop = size.height - 270;
        _fabInitialized = true;
      });
    });
  }

  Future<void> _loadUserRole() async {
    try {
      final role = await LocalPreference.getRole();
      if (mounted) {
        setState(() {
          _userRole = role;
          _isLoadingRole = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingRole = false);
    }
  }

  void _updateFabPosition(DragUpdateDetails details, Size screenSize) {
    const double fabWidth = 162;
    const double fabHeight = 52;
    const double horizontalMargin = 12;
    const double verticalMargin = 12;

    setState(() {
      fabLeft += details.delta.dx;
      fabTop += details.delta.dy;

      if (fabLeft < horizontalMargin) fabLeft = horizontalMargin;
      if (fabTop < verticalMargin) fabTop = verticalMargin;

      if (fabLeft > screenSize.width - fabWidth - horizontalMargin) {
        fabLeft = screenSize.width - fabWidth - horizontalMargin;
      }
      if (fabTop > screenSize.height - fabHeight - verticalMargin - 100) {
        fabTop = screenSize.height - fabHeight - verticalMargin - 100;
      }
    });
  }

  Future<dynamic>? _navigateIfNotDownloading(Widget screen) =>
      Get.to(() => screen);

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _bgCanvas,
        appBar: _buildAppBar(),
        body: Stack(
          children: [
            Obx(() {
              if (projectController.projectList.isEmpty) {
                return _buildEmptyState(
                  icon: Icons.folder_off_outlined,
                  message: "No projects found",
                  subtitle: "Assigned projects will appear here.",
                );
              }
              return Column(
                children: [
                  _buildCarouselSection(),
                  _buildTowerSection(),
                ],
              );
            }),
            _buildDraggableFab(screenSize),
          ],
        ),
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _bgCanvas,
      surfaceTintColor: _bgCanvas,
      foregroundColor: _inkPrimary,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      toolbarHeight: 64,
      titleSpacing: 18,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'WORKSPACE',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: _inkMuted,
            ),
          ),
          SizedBox(height: 1),
          TText(
            "Projects",
            style: TextStyle(
              fontFamily: 'Inter',
              color: _inkPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Tooltip(
            message: 'Upload / Download',
            child: Material(
              color: _surfaceWhite,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Get.to(
                    () => SyncPendingChecklistScreen(),
                    transition: Transition.cupertino,
                  );
                },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_sync_outlined,
                        color: ColorConstant.primary,
                        size: 19,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Sync',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Project Carousel Section ─────────────────────────────────────────────

  Widget _buildCarouselSection() {
    final totalProjects = projectController.projectList.length;

    return Column(
      children: [
        const SizedBox(height: 6),
        CarouselSlider.builder(
          itemCount: totalProjects,
          itemBuilder: (context, i, _) {
            final project = projectController.projectList[i];
            return Obx(() {
              final isActive =
                  projectController.selectedProjectIndex.value == i;
              return _buildCarouselCard(
                project,
                index: i,
                total: totalProjects,
                isActive: isActive,
              );
            });
          },
          options: CarouselOptions(
            height: 172,
            enlargeCenterPage: true,
            enlargeFactor: 0.14,
            viewportFraction: 0.88,
            enableInfiniteScroll: false,
            autoPlayCurve: Curves.easeInOut,
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            onPageChanged: (index, reason) async {
              HapticFeedback.selectionClick();
              projectController.selectedProjectIndex.value = index;
              final project = projectController.projectList[index];

              if (project.projectName == null || project.projectName == 'N/A') {
                projectController.towerList.clear();
                projectController.towerFloors.clear();
                projectController.selectedProjectID.value = 0;
                projectController.towerChecklistPhase.clear();
                projectController.selectedTowerPhase.clear();
              } else {
                projectController.selectedProjectID.value =
                    project.projectId ?? 0;

                await projectController.fetchPhase(
                  projectController.selectedProjectID.value.toString(),
                );

                projectController.selectedTowerPhase.clear();

                await projectController
                    .fetchTower(project.projectId.toString());

                if (project.projectId != null && project.buildingId != null) {
                  await projectController.fetchProjectStatuses(
                    project.projectId!,
                    project.buildingId!,
                  );
                }
              }
            },
          ),
        ),

        // Smooth Carousel Indicator Dots
        if (totalProjects > 1) ...[
          const SizedBox(height: 12),
          Obx(() {
            final current = projectController.selectedProjectIndex.value;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalProjects, (i) {
                final isSelected = i == current;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isSelected ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConstant.primary
                        : _inkMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            );
          }),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildCarouselCard(
    dynamic project, {
    required int index,
    required int total,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () async {},
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _inkPrimary.withValues(alpha: isActive ? 0.16 : 0.08),
              blurRadius: isActive ? 18 : 10,
              offset: Offset(0, isActive ? 8 : 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Project Image
              const CustomImageWidget(
                url:
                    "https://konstruct.world/static/media/Project.34c94e33bd3ebb5a0bac.png",
                width: double.infinity,
                height: 172,
                errorIconSize: 22.0,
              ),

              // Architectural Gradient Scrim
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x4D0F172A),
                      Color(0x1A0F172A),
                      Color(0xE00D1524),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),

              // Top Cobalt-to-Cyan Structural Accent Bar (active card)
              if (isActive)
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

              // Top Badges: Active Indicator & Slide Counter
              Positioned(
                top: 12,
                left: 14,
                right: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _inkPrimary.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6.5,
                            height: 6.5,
                            decoration: BoxDecoration(
                              color: isActive ? _cyanAccent : _inkMuted,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isActive ? 'ACTIVE SITE' : 'PROJECT',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (total > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          '${index + 1} / $total',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom Project Title Lockup
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'PROJECT SITE',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.4,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 2),
                          TText(
                            project.projectName ?? "N/A",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Tower Section ────────────────────────────────────────────────────────

  Widget _buildTowerSection() {
    return Obx(() {
      if (projectController.loadingTowers.value) {
        return const Expanded(
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
            ),
          ),
        );
      }

      final towers = projectController.towerList;
      if (towers.isEmpty) {
        return Expanded(
          child: _buildEmptyState(
            icon: Icons.domain_outlined,
            message: "No towers for this project",
            subtitle: "Swipe to another project or sync site data.",
          ),
        );
      }

      return Expanded(
        child: Column(
          children: [
            // Section Title Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 3.5,
                        height: 16,
                        decoration: BoxDecoration(
                          color: ColorConstant.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const TText(
                        "Towers",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: _inkPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _surfaceWhite,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _borderSubtle),
                    ),
                    child: Text(
                      "${towers.length} ${towers.length == 1 ? 'Tower' : 'Towers'}",
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tower Cards List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 110),
                itemCount: towers.length,
                itemBuilder: (context, index) {
                  final tower = towers[index];
                  final towerID = tower.id.toString();
                  return _buildTowerCard(tower, towerID);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTowerCard(dynamic tower, String towerID) {
    final isExpanded = _expandedTowers[towerID] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded
              ? ColorConstant.primary.withValues(alpha: 0.35)
              : _borderSubtle,
          width: isExpanded ? 1.3 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _inkPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.fromLTRB(14, 6, 12, 6),
                childrenPadding: EdgeInsets.zero,
                title: _buildTowerTileTitle(tower, isExpanded),
                trailing:
                    _buildTowerTrailingActions(tower, towerID, isExpanded),
                onExpansionChanged: (expanded) async {
                  HapticFeedback.selectionClick();
                  setState(() => _expandedTowers[towerID] = expanded);
                  if (expanded) await projectController.fetchLevel(towerID);
                },
                children: [
                  Container(
                    height: 1,
                    color: _borderSubtle.withValues(alpha: 0.8),
                  ),
                  _buildFloorSection(towerID),
                ],
              ),
            ),

            // Dedicated Full-Width Phase Selector Bar (never fights ExpansionTile tap)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: _buildPhaseDropdown(towerID),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Tower Tile Title ─────────────────────────────────────────────────────

  Widget _buildTowerTileTitle(dynamic tower, bool isExpanded) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isExpanded
                ? ColorConstant.primary
                : ColorConstant.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            Icons.domain_rounded,
            color: isExpanded ? Colors.white : ColorConstant.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TText(
                tower.name ?? "N/A",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: _inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isExpanded ? 'Hide floors' : 'Tap to view floors',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _inkMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Phase Dropdown ───────────────────────────────────────────────────────

  Widget _buildPhaseDropdown(String towerID) {
    return Obx(() {
      final phases = projectController.towerChecklistPhase;

      if (projectController.loadingPhases.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                height: 14,
                width: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Loading phases...',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  color: _inkMuted,
                ),
              ),
            ],
          ),
        );
      }

      if (phases.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _borderSubtle),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: _inkMuted),
              SizedBox(width: 6),
              TText(
                "No phases available",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  color: _inkMuted,
                ),
              ),
            ],
          ),
        );
      }

      return SizedBox(
        height: 40,
        child: DropdownButtonFormField<int>(
          isDense: true,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 19,
            color: _inkSecondary,
          ),
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            prefixIcon: const Icon(
              Icons.flag_outlined,
              size: 15,
              color: ColorConstant.primary,
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 34,
              minHeight: 34,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: ColorConstant.primary, width: 1.5),
            ),
            filled: true,
            fillColor: _surfaceSubtle,
          ),
          hint: const TText(
            "Select Phase",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: _inkMuted,
            ),
          ),
          key: ValueKey(
              'tower_phase_${towerID}_${projectController.selectedTowerPhase[towerID]}'),
          value: projectController.towerChecklistPhase.any((phase) =>
                  phase.id == projectController.selectedTowerPhase[towerID])
              ? projectController.selectedTowerPhase[towerID]
              : null,
          items: phases.map((phase) {
            return DropdownMenuItem<int>(
              value: phase.id,
              child: TText(
                phase.name ?? "N/A",
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _inkPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) async {
            if (value == null) return;
            projectController.selectedTowerPhase[towerID] = value;
            final role = await LocalPreference.getRole();
            if (role.trim().toLowerCase() == "intializer") {
              await projectController.fetchInitConTText(
                projectID: projectController.selectedProjectID.value.toString(),
                phaseID: value.toString(),
                towerID: towerID,
              );
            }
            await projectController.fetchTowerChecklistData(
              projectId: projectController.selectedProjectID.value.toString(),
              towerId: towerID,
              buildingId: towerID,
              phaseId: value.toString(),
            );
          },
        ),
      );
    });
  }

  bool _ensurePhaseSelected(String towerID) {
    final selectedPhaseId = projectController.selectedTowerPhase[towerID];
    final isValid = selectedPhaseId != null &&
        projectController.towerChecklistPhase
            .any((phase) => phase.id == selectedPhaseId);
    if (!isValid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Please select a phase first'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: _inkPrimary,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      return false;
    }
    return true;
  }

  // ─── Tower Trailing Actions ───────────────────────────────────────────────

  Widget _buildTowerTrailingActions(
      dynamic tower, String towerID, bool isExpanded) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Add Checklist Button
        _buildIconActionButton(
          icon: Icons.add_rounded,
          tooltip: "Add Checklist",
          onPressed: () async {
            HapticFeedback.selectionClick();
            if (!_ensurePhaseSelected(towerID)) return;
            final selectedPhaseId =
                projectController.selectedTowerPhase[towerID];
            final phaseModel = projectController.towerChecklistPhase
                .firstWhereOrNull((p) => p.id == selectedPhaseId);

            await _navigateIfNotDownloading(
              AddChecklistScreen(
                projectID: projectController.selectedProjectID.value.toString(),
                flatID: "",
                towerID: towerID,
                levelID: "",
                type: "tower",
                initialPhaseId: selectedPhaseId?.toString(),
                initialPhaseName: phaseModel?.name,
              ),
            );

            // When returning back, reset this tower's phase dropdown so it is unselected
            projectController.selectedTowerPhase.remove(towerID);
          },
        ),
        const SizedBox(width: 6),
        // View Tower Checklist Button with Badge
        Obx(() {
          final count = projectController.towerNotificationCount[towerID] ?? 0;
          final isLoading =
              projectController.towerNotificationLoading[towerID] ?? false;

          if (isLoading) {
            return const SizedBox(
              width: 34,
              height: 34,
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(ColorConstant.primary),
                  ),
                ),
              ),
            );
          }

          return _buildIconActionButton(
            icon: Icons.fact_check_outlined,
            tooltip: "View Checklist",
            badgeCount: count,
            onPressed: () async {
              HapticFeedback.selectionClick();
              if (!_ensurePhaseSelected(towerID)) return;
              final data = projectController.towerChecklistResponse[towerID];
              if (data != null) {
                final role = await LocalPreference.getRole();
                Get.to(() => TowerScheduleQuestionScreen(
                      towerID: towerID,
                      mode: role,
                      buildingId: tower.id.toString(),
                      projectId:
                          projectController.selectedProjectID.value.toString(),
                      phaseId: projectController.selectedTowerPhase[towerID]
                          .toString(),
                    ));
              }
            },
          );
        }),
        const SizedBox(width: 4),
        // Subtle Animated Expand/Collapse Chevron
        AnimatedRotation(
          turns: isExpanded ? 0.5 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 22,
            color: _inkMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildIconActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    int badgeCount = 0,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: ColorConstant.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(9),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Center(
              child: badgeCount > 0
                  ? Badge(
                      backgroundColor: const Color(0xFFDC2626),
                      label: TText(
                        badgeCount.toString(),
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Icon(icon, size: 18, color: ColorConstant.primary),
                    )
                  : Icon(icon, size: 18, color: ColorConstant.primary),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Floor Section ────────────────────────────────────────────────────────

  Widget _buildFloorSection(String towerID) {
    return Obx(() {
      final floors = projectController.towerFloors[towerID] ?? [];

      if (floors.isEmpty) {
        return Container(
          color: _surfaceSubtle,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: _buildEmptyState(
            icon: Icons.layers_outlined,
            message: "No floors available",
            compact: true,
          ),
        );
      }

      return Container(
        width: double.infinity,
        color: _surfaceSubtle,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Floors Header + Compact Status Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.layers_outlined,
                        size: 14, color: _inkSecondary),
                    const SizedBox(width: 6),
                    TText(
                      "Floors (${floors.length})",
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _inkSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _buildLegendDot(const Color(0xFF16A34A), 'Done'),
                    const SizedBox(width: 10),
                    _buildLegendDot(ColorConstant.primary, 'Active'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: floors.map((floor) {
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (!_ensurePhaseSelected(towerID)) return;
                      final selectedPhaseId =
                          projectController.selectedTowerPhase[towerID];
                      final phaseModel = projectController.towerChecklistPhase
                          .firstWhereOrNull((p) => p.id == selectedPhaseId);
                      Get.to(
                        () => UnitsScreen(
                          towerName: floor.name ?? "",
                          floor: floor,
                          projectID: projectController.selectedProjectID.value
                              .toString(),
                          towerID: towerID,
                          phaseID: (selectedPhaseId ?? "").toString(),
                          phaseName: phaseModel?.name,
                        ),
                        transition: Transition.cupertino,
                      );
                    },
                    child: _buildFloorChip(floor),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6.5,
          height: 6.5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: _inkMuted,
          ),
        ),
      ],
    );
  }

  // ─── Floor Chip ───────────────────────────────────────────────────────────

  Widget _buildFloorChip(dynamic floor) {
    return Obx(() {
      final status = projectController.getFloorStatus(floor);

      Color chipColor;
      Color textColor;
      Color borderColor;
      Color? dotColor;

      switch (status) {
        case 'in_progress':
          chipColor = ColorConstant.primary.withValues(alpha: 0.08);
          textColor = _cobaltDeep;
          borderColor = ColorConstant.primary.withValues(alpha: 0.28);
          dotColor = ColorConstant.primary;
          break;
        case 'completed':
          chipColor = const Color(0xFFECFDF5);
          textColor = const Color(0xFF15803D);
          borderColor = const Color(0xFF86EFAC);
          dotColor = const Color(0xFF16A34A);
          break;
        default:
          chipColor = _surfaceWhite;
          textColor = _inkPrimary;
          borderColor = _borderSubtle;
          dotColor = null;
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: chipColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            TText(
              floor.name ?? "N/A",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 14,
              color: textColor.withValues(alpha: 0.55),
            ),
          ],
        ),
      );
    });
  }

  // ─── Draggable FAB ────────────────────────────────────────────────────────

  Widget _buildDraggableFab(Size screenSize) {
    if (_isLoadingRole ||
        _userRole == null ||
        _userRole == "Intializer" ||
        !_fabInitialized) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: fabLeft,
      top: fabTop,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          Get.to(() => ChecklistDetailsScreen());
        },
        onPanUpdate: (details) => _updateFabPosition(details, screenSize),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_cobaltDeep, ColorConstant.primary],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: ColorConstant.primary.withValues(alpha: 0.36),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.drag_indicator_rounded,
                  color: Colors.white70, size: 16),
              SizedBox(width: 4),
              Icon(Icons.work_outline_rounded, color: Colors.white, size: 17),
              SizedBox(width: 7),
              TText(
                'View Work',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    String? subtitle,
    bool compact = false,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 8 : 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 44 : 66,
              height: compact ? 44 : 66,
              decoration: BoxDecoration(
                color: _surfaceWhite,
                shape: BoxShape.circle,
                border: Border.all(color: _borderSubtle),
              ),
              child: Icon(
                icon,
                size: compact ? 22 : 30,
                color: _inkMuted,
              ),
            ),
            SizedBox(height: compact ? 8 : 14),
            TText(
              message,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: compact ? 12.5 : 15,
                fontWeight: FontWeight.w700,
                color: _inkPrimary,
              ),
            ),
            if (subtitle != null && !compact) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  color: _inkMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
