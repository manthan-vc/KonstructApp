// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/myMIRs/my_mirs_screen.dart';
import 'package:konstruct/src/explore/screen/EditImage/edit_image_screen.dart';
import 'package:konstruct/src/explore/screen/Ncr/ncr.dart';
import 'package:konstruct/src/explore/screen/NewHoto/newHoto.dart';
import 'package:konstruct/src/explore/screen/NewSafetyObservation/newSafetyObservation.dart';
import 'package:konstruct/src/explore/screen/SafePermit/safePermit.dart';
import 'package:konstruct/src/explore/screen/new_forms/screen/new_form_screen.dart';
import 'package:konstruct/src/explore/screen/observation/observation_list_items_screen.dart';
import 'package:konstruct/src/project/screen/project_screen.dart';
import 'package:konstruct/widget/custom_text_t.dart';
import 'HOTO/new/new_hoto_screen.dart';
import 'SafetyApp/Modules/IncidentReport/incident_report_screen.dart';
import 'SafetyApp/Modules/TrainingEvent/training_event_screen.dart';
import 'SafetyObservation/safetyObservation.dart';
import 'safety/safety_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickImageAndOpenEditor(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      final file = File(picked.path);
      Get.to(
        () => EditImageScreen(imageFile: file, isSnagging: true),
        transition: Transition.cupertino,
      );
    }
  }

  List<_ExploreModuleItem> _getSafetyModules() {
    return [
      _ExploreModuleItem(
        title: 'Checklist',
        tag: 'AUDIT',
        icon: Icons.health_and_safety_outlined,
        color: const Color(0xFF2563EB),
        description: 'Safety Inspection Checklist',
        onTap: () {
          Get.to(
            () => const SafetyScreen(),
            transition: Transition.cupertino,
          );
        },
      ),
      _ExploreModuleItem(
        title: 'Observation',
        tag: 'HAZARDS',
        icon: Icons.visibility_outlined,
        color: const Color(0xFFDB2777),
        description: 'Safety Observations & Hazards',
        onTap: () {
          // Get.to(
          //   () => const SafetyObservation(),
          //   transition: Transition.cupertino,
          // );
          Get.to(
            () => const NewSafetyObservation(),
            transition: Transition.cupertino,
          );
        },
      ),
      _ExploreModuleItem(
        title: 'Permit',
        tag: 'PTW',
        icon: Icons.assignment_turned_in_outlined,
        color: const Color(0xFF7C3AED),
        description: 'Permit To Work Authorization',
        onTap: () {
          Get.to(
            () => SafePermit(),
            transition: Transition.cupertino,
          );
        },
      ),
    ];
  }

  List<_ExploreModuleItem> _getQcModules() {
    return [
      _ExploreModuleItem(
        title: 'Observation',
        tag: 'TRACKING',
        icon: Icons.fact_check_outlined,
        color: const Color(0xFF0284C7),
        description: 'Monitor and track progress',
        onTap: () {
          Get.to(
            () => const ObservationListItemsScreen(),
            transition: Transition.cupertino,
          );
        },
      ),
      _ExploreModuleItem(
        title: 'Unit',
        tag: 'SPACES',
        icon: Icons.apartment_rounded,
        color: const Color(0xFF059669),
        description: 'Manage units, towers and spaces',
        onTap: () {
          Get.to(
            () => const ProjectScreen(),
            transition: Transition.cupertino,
          );
        },
      ),
      _ExploreModuleItem(
        title: 'Forms',
        tag: 'CUSTOM',
        icon: Icons.dynamic_form_rounded,
        color: const Color(0xFFEA580C),
        description: 'View & submit inspection forms',
        onTap: () {
          Get.to(
            () => NewFormScreen(),
            transition: Transition.cupertino,
          );
        },
      ),
      // _ExploreModuleItem(
      //   title: 'Training & Events',
      //   tag: 'EVENTS',
      //   icon: Icons.event_available_rounded,
      //   color: const Color(0xFF0D9488),
      //   description: 'Schedule and join events',
      //   onTap: () {
      //     Get.to(
      //       () => TrainingEventScreen(),
      //       transition: Transition.cupertino,
      //     );
      //   },
      // ),
      // _ExploreModuleItem(
      //   title: 'Incident Report',
      //   tag: 'REPORT',
      //   icon: Icons.warning_amber_rounded,
      //   color: const Color(0xFFDC2626),
      //   description: 'Report safety incidents',
      //   onTap: () {
      //     Get.to(
      //       () => IncidentReportScreen(),
      //       transition: Transition.cupertino,
      //     );
      //   },
      // ),
      _ExploreModuleItem(
        title: 'MIR',
        tag: 'MATERIAL',
        icon: Icons.inventory_2_outlined,
        color: const Color(0xFF4F46E5),
        description: 'Material Inspection Report Form',
        onTap: () {
          Get.to(
            () => MyMirsScreen(),
            transition: Transition.cupertino,
          );
        },
      ),
      _ExploreModuleItem(
        title: 'NCR',
        tag: 'QUALITY',
        icon: Icons.rule_folder_outlined,
        color: const Color(0xFFD97706),
        description: 'Non-conformance progress',
        onTap: () {
          Get.to(
            () => const Ncr(),
            transition: Transition.cupertino,
          );
        },
      ),

      // _ExploreModuleItem(
      //   title: 'HOTO',
      //   tag: 'HANDOVER',
      //   icon: Icons.handshake_outlined,
      //   color: const Color(0xFFBE185D),
      //   description: 'Handover & takeover checklists',
      //   onTap: () {
      //     Get.to(
      //       () => const NewHoto(),
      //       transition: Transition.cupertino,
      //     );
      //   },
      // ),
      // _ExploreModuleItem(
      //   title: 'HOTO',
      //   tag: 'HANDOVER',
      //   icon: Icons.handshake_outlined,
      //   color: const Color(0xFFBE185D),
      //   description: 'Handover & takeover checklists',
      //   onTap: () {
      //     Get.to(
      //           () => const NewHotoScreen(mode: mode),
      //       transition: Transition.cupertino,
      //     );
      //   },
      // ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 16,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TText(
                "Explore Modules",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Safety & Quality Control Operations",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 14),
              child: Tooltip(
                message: "Photo Snagging",
                child: InkWell(
                  onTap: () => _pickImageAndOpenEditor(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ColorConstant.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: ColorConstant.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      color: ColorConstant.primary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TabBar(
                padding: EdgeInsets.zero,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                indicator: BoxDecoration(
                  color: ColorConstant.primary,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: ColorConstant.primary.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF64748B),
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined, size: 16),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "Safety",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tab(
                    height: 38,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_outlined, size: 16),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "QC",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(
              child: TabBarView(
                children: [
                  _buildTabBody(_getSafetyModules()),
                  _buildTabBody(_getQcModules()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search Bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: "Search modules...",
          hintStyle: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade500,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF64748B),
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = "";
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  // ─── Tab Body ──────────────────────────────────────────────────────────────

  Widget _buildTabBody(List<_ExploreModuleItem> allItems) {
    final filtered = allItems.where((item) {
      if (_searchQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(_searchQuery) ||
          item.description.toLowerCase().contains(_searchQuery) ||
          item.tag.toLowerCase().contains(_searchQuery);
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 40,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "No Modules Found",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "No modules match \"$_searchQuery\"",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Text(
                "AVAILABLE MODULES",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${filtered.length} Modules",
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.86,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            return _buildOptionCard(context, filtered[index]);
          },
        ),
      ],
    );
  }

  // ─── Module Card ───────────────────────────────────────────────────────────

  Widget _buildOptionCard(
    BuildContext context,
    _ExploreModuleItem item,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16),
          splashColor: item.color.withValues(alpha: 0.1),
          highlightColor: item.color.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon and Tag row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: item.color.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        item.icon,
                        size: 24,
                        color: item.color,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        item.tag,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // Title
                TText(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),

                // Description
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.3,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                // Bottom action affordance
                Row(
                  children: [
                    Text(
                      "Launch",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: item.color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: item.color,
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
}

// ─── Module Item Model ───────────────────────────────────────────────────────

class _ExploreModuleItem {
  final String title;
  final String tag;
  final IconData icon;
  final Color color;
  final String description;
  final VoidCallback onTap;

  const _ExploreModuleItem({
    required this.title,
    required this.tag,
    required this.icon,
    required this.color,
    required this.description,
    required this.onTap,
  });
}
