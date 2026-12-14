// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/observation/QcObservation/qcObservation.dart';
import 'observation_item_detail_screen.dart';
import 'observation_item_model.dart';
import 'observation_items_controller.dart';

class ObservationListItemsScreen extends StatefulWidget {
  const ObservationListItemsScreen({super.key});

  @override
  State<ObservationListItemsScreen> createState() =>
      _ObservationListItemsScreenState();
}

class _ObservationListItemsScreenState
    extends State<ObservationListItemsScreen> {
  final ObservationItemsController controller =
      Get.put(ObservationItemsController());
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    controller.checkUserRole();
    controller.loadInitialProjectAndFetch();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 200) {
      controller.loadMoreObservationItems();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // Industrial Status Color System
  Color _getStatusBgColor(String status) {
    final s = status.toLowerCase();
    if (s == 'open' || s == 'pending' || s.contains('assigned')) {
      return const Color(0xFFFFF7ED); // Orange 50
    }
    if (s.contains('progress') || s.contains('work')) {
      return const Color(0xFFF0F9FF); // Sky 50
    }
    if (s.contains('resolved') || s.contains('completed')) {
      return const Color(0xFFF0FDF4); // Green 50
    }
    if (s.contains('reject')) {
      return const Color(0xFFFEF2F2); // Red 50
    }
    return const Color(0xFFF1F5F9); // Slate 50 (Closed/Approved)
  }

  Color _getStatusBorderColor(String status) {
    final s = status.toLowerCase();
    if (s == 'open' || s == 'pending' || s.contains('assigned')) {
      return const Color(0xFFFED7AA); // Orange 200
    }
    if (s.contains('progress') || s.contains('work')) {
      return const Color(0xFFBAE6FD); // Sky 200
    }
    if (s.contains('resolved') || s.contains('completed')) {
      return const Color(0xFFBBF7D0); // Green 200
    }
    if (s.contains('reject')) {
      return const Color(0xFFFECACA); // Red 200
    }
    return const Color(0xFFCBD5E1); // Slate 300
  }

  Color _getStatusTextColor(String status) {
    final s = status.toLowerCase();
    if (s == 'open' || s == 'pending' || s.contains('assigned')) {
      return const Color(0xFFC2410C); // Orange 700
    }
    if (s.contains('progress') || s.contains('work')) {
      return const Color(0xFF0369A1); // Sky 700
    }
    if (s.contains('resolved') || s.contains('completed')) {
      return const Color(0xFF15803D); // Green 700
    }
    if (s.contains('reject')) {
      return const Color(0xFFB91C1C); // Red 700
    }
    return const Color(0xFF475569); // Slate 600
  }

  String _formatStatusLabel(String rawStatus) {
    final s = rawStatus.toLowerCase().trim();
    if (s == 'open' || s == 'pending') return 'Open';
    if (s.contains('progress') || s.contains('work')) return 'In Progress';
    if (s.contains('resolved') || s.contains('completed')) return 'Resolved';
    if (s.contains('close') || s.contains('approved')) return 'Closed';
    if (s == 'rejected') return 'Rejected';
    return rawStatus.replaceAll('_', ' ').capitalizeFirst ?? rawStatus;
  }

  void _showProjectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          titlePadding:
              const EdgeInsets.only(left: 20, top: 18, right: 8, bottom: 8),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Select Project',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              IconButton(
                icon:
                    const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Obx(() {
              if (controller.availableProjects.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text("No projects available",
                      textAlign: TextAlign.center),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                itemCount: controller.availableProjects.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                itemBuilder: (context, index) {
                  final project = controller.availableProjects[index];
                  final isSelected = controller.selectedProjectId.value ==
                      project.projectId.toString();
                  return ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    title: Text(
                      project.projectName ?? "",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded,
                            color: Color(0xFF1D4ED8), size: 20)
                        : null,
                    onTap: () {
                      controller.onProjectSelected(project);
                      Navigator.of(context).pop();
                    },
                  );
                },
              );
            }),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern clean slate background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          centerTitle: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Observations',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              Obx(() => Text(
                    '${controller.filteredObservationItems.length} of ${controller.totalCount} records',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  )),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF475569)),
              tooltip: "Refresh Observations",
              onPressed: () => controller.refresh(),
            ),
            const SizedBox(width: 4),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      body: Column(
        children: [
          // Project Selector Bar
          _buildProjectSelectorBar(),

          // KPI Metric Header
          _buildKpiMetrics(),

          // Search & Filter Header
          _buildSearchAndFilters(),

          // List Content
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFF2563EB),
              onRefresh: () async => controller.refresh(),
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.observationItems.isEmpty) {
                  return _buildLoadingSkeleton();
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.observationItems.isEmpty) {
                  return _buildErrorState();
                }

                final items = controller.filteredObservationItems;

                if (items.isEmpty) {
                  return _buildEmptyState();
                }

                final bool showFooter =
                    controller.isLoadingMore.value || controller.hasMore.value;

                return ListView.separated(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                      left: 16, right: 16, top: 12, bottom: 84),
                  itemCount: items.length + (showFooter ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return _buildPaginationFooter();
                    }
                    final item = items[index];
                    return _buildObservationCard(item);
                  },
                );
              }),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (!controller.isChecker.value) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () async {
            final result = await Get.to(() => const QcObservation());
            if (result == true) {
              controller.fetchObservationItems();
            }
          },
          elevation: 3,
          backgroundColor: const Color(0xFF1D4ED8),
          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
          label: const Text(
            "New Observation",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: 0.2,
            ),
          ),
        );
      }),
    );
  }

  // ─── Project Selector Bar ─────────────────────────────────────
  Widget _buildProjectSelectorBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _showProjectDialog(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Row(
            children: [
              const Icon(Icons.apartment_rounded,
                  size: 18, color: Color(0xFF1D4ED8)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "ACTIVE PROJECT",
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Obx(() => Text(
                          controller.selectedProjectName.value.isNotEmpty
                              ? controller.selectedProjectName.value
                              : "Select Project",
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        )),
                  ],
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: Color(0xFF475569)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── KPI Metrics Bar ──────────────────────────────────────────
  Widget _buildKpiMetrics() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Obx(() {
        return Row(
          children: [
            _buildKpiItem("TOTAL", controller.totalCount.toString(),
                const Color(0xFF0F172A), const Color(0xFFF1F5F9)),
            const SizedBox(width: 8),
            _buildKpiItem("OPEN", controller.openCount.toString(),
                const Color(0xFFC2410C), const Color(0xFFFFF7ED)),
            const SizedBox(width: 8),
            _buildKpiItem("PROGRESS", controller.inProgressCount.toString(),
                const Color(0xFF0369A1), const Color(0xFFF0F9FF)),
            const SizedBox(width: 8),
            _buildKpiItem("RESOLVED", controller.resolvedCount.toString(),
                const Color(0xFF15803D), const Color(0xFFF0FDF4)),
          ],
        );
      }),
    );
  }

  Widget _buildKpiItem(
      String label, String count, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: textColor.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: textColor.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              count,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search & Quick Filter Chips ─────────────────────────────
  Widget _buildSearchAndFilters() {
    final filterOptions = ['All', 'Open', 'In Progress', 'Resolved', 'Closed'];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
      child: Column(
        children: [
          // Search Field
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => controller.searchQuery.value = val,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF1E293B)),
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                hintText: "Search by ID, checklist, remark, location...",
                hintStyle:
                    const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                prefixIcon: const Icon(Icons.search,
                    size: 18, color: Color(0xFF64748B)),
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
                suffixIcon: Obx(() {
                  if (controller.searchQuery.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return IconButton(
                    icon: const Icon(Icons.cancel,
                        size: 16, color: Color(0xFF94A3B8)),
                    onPressed: () {
                      _searchCtrl.clear();
                      controller.searchQuery.value = '';
                    },
                  );
                }),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() {
              final selected = controller.selectedStatusFilter.value;
              return Row(
                children: filterOptions.map((opt) {
                  final isSelected = selected == opt;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => controller.selectedStatusFilter.value = opt,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ─── Industrial Observation Card ─────────────────────────────
  Widget _buildObservationCard(ObservationItemModel item) {
    final header = item.observationHeader;
    final targetId = item.observation != 0 ? item.observation : item.id;

    final String codeStr = item.id != 0
        ? "OBS-#${item.id.toString().padLeft(3, '0')}"
        : (item.observation != 0 ? "OBS-#${item.observation}" : "OBS");

    final String checklistTitle =
        header.checklistName.isNotEmpty ? header.checklistName : "Observation";

    final String? remark = item.observationRemark;
    final String? gapType = item.gapTypeName ?? item.gapType;
    final String status = item.status;
    final String projectName =
        header.projectName ?? controller.selectedProjectName.value;
    final String location = [
      if (header.towerName != null && header.towerName!.isNotEmpty)
        header.towerName,
      if (header.floorName != null && header.floorName!.isNotEmpty)
        header.floorName,
    ].join(' • ');

    final String customLoc = header.customLocation ?? '';
    final String createdBy = header.createdByName ?? '';
    final String rawDate =
        item.createdAt.isNotEmpty ? item.createdAt : (header.createdAt ?? '');
    final String createdDate = controller.formatDateTime(rawDate);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            Get.to(
              () => ObservationItemDetailScreen(itemId: targetId),
              transition: Transition.cupertino,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Code, Gap Tag, Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // OBS Code
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        codeStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Gap Type Tag
                    if (gapType != null && gapType.trim().isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Text(
                          gapType.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFBE123C),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),

                    const Spacer(),

                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: _getStatusBgColor(status),
                        borderRadius: BorderRadius.circular(6),
                        border:
                            Border.all(color: _getStatusBorderColor(status)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _getStatusTextColor(status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatStatusLabel(status),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _getStatusTextColor(status),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Quick Preview Eye Icon
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () =>
                            _showObservationPreviewDialog(context, item),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: const Icon(
                            Icons.visibility_outlined,
                            size: 16,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Checklist Name
                Text(
                  checklistTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.3,
                  ),
                ),

                // Remark / Observation details
                if (remark != null && remark.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    remark,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF475569),
                      fontStyle: FontStyle.italic,
                      height: 1.3,
                    ),
                  ),
                ],

                const SizedBox(height: 10),
                const Divider(
                    height: 1, color: Color(0xFFF1F5F9), thickness: 1),
                const SizedBox(height: 10),

                // Project & Hierarchy
                Row(
                  children: [
                    const Icon(Icons.apartment_rounded,
                        size: 15, color: Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        projectName.isNotEmpty ? projectName : "Project",
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                // Location / Tower / Floor
                if (location.isNotEmpty || customLoc.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 15, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          location.isNotEmpty
                              ? (customLoc.isNotEmpty
                                  ? "$location ($customLoc)"
                                  : location)
                              : customLoc,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 8),

                // Footer Metadata: Date, Created By, Attachments
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(
                          createdDate,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (item.attachments.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Row(
                            children: [
                              const Icon(Icons.attach_file_rounded,
                                  size: 13, color: Color(0xFF64748B)),
                              const SizedBox(width: 2),
                              Text(
                                "${item.attachments.length}",
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    if (createdBy.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_outline_rounded,
                              size: 13, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 110),
                            child: Text(
                              createdBy,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  // ─── Loading Skeleton ─────────────────────────────────────────
  Widget _buildLoadingSkeleton() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                    width: 75, height: 20, color: const Color(0xFFF1F5F9)),
                const SizedBox(width: 8),
                Container(
                    width: 60, height: 20, color: const Color(0xFFF1F5F9)),
                const Spacer(),
                Container(
                    width: 80, height: 20, color: const Color(0xFFF1F5F9)),
              ],
            ),
            const SizedBox(height: 14),
            Container(
                width: double.infinity,
                height: 16,
                color: const Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Container(width: 220, height: 14, color: const Color(0xFFF1F5F9)),
          ],
        ),
      ),
    );
  }

  // ─── Error State ──────────────────────────────────────────────
  Widget _buildErrorState() {
    final msg = controller.errorMessage.value;
    final isNoInternet = msg.toLowerCase().contains('internet') ||
        msg.toLowerCase().contains('connection') ||
        msg.toLowerCase().contains('network') ||
        msg.toLowerCase().contains('socket');

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isNoInternet
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFFFF7ED),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNoInternet
                    ? Icons.wifi_off_rounded
                    : Icons.error_outline_rounded,
                size: 48,
                color: isNoInternet
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFEA580C),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isNoInternet ? "No Internet Connection" : "Something Went Wrong",
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              msg.isNotEmpty
                  ? msg
                  : "We encountered an issue while loading observations. Please check your connection and try again.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => controller.refresh(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                "Retry",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.visibility_off_outlined,
                size: 40,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "No observations found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              controller.searchQuery.isNotEmpty ||
                      controller.selectedStatusFilter.value != 'All'
                  ? "Try adjusting your search terms or status filter."
                  : "No observations recorded for the selected project.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            if (controller.searchQuery.isNotEmpty ||
                controller.selectedStatusFilter.value != 'All')
              OutlinedButton.icon(
                onPressed: () {
                  _searchCtrl.clear();
                  controller.searchQuery.value = '';
                  controller.selectedStatusFilter.value = 'All';
                },
                icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                label: const Text("Clear Filters"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                  side: const BorderSide(color: Color(0xFF93C5FD)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Quick Preview Methods ─────────────────────────────────────
  String _getCompleteUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    String url = rawUrl.trim();

    if (url.startsWith('https://konstruct.world/checklists/') ||
        url.startsWith('http://konstruct.world/checklists/')) {
      return url.replaceFirst('http://', 'https://');
    }

    if (url.startsWith('https://konstruct.world/media/') ||
        url.startsWith('http://konstruct.world/media/')) {
      return url.replaceFirst('http://', 'https://').replaceFirst(
          'konstruct.world/media/', 'konstruct.world/checklists/media/');
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    final cleanPath = url.startsWith('/') ? url.substring(1) : url;

    if (cleanPath.startsWith('checklists/')) {
      return 'https://konstruct.world/$cleanPath';
    }

    if (cleanPath.startsWith('media/')) {
      return 'https://konstruct.world/checklists/$cleanPath';
    }

    return 'https://konstruct.world/checklists/media/$cleanPath';
  }

  void _viewImage(BuildContext context, String imageUrl) {
    final String fullUrl = _getCompleteUrl(imageUrl);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: fullUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (_, __, ___) => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.broken_image,
                            color: Colors.white54, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Failed to load image',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showObservationPreviewDialog(
      BuildContext context, ObservationItemModel item) {
    final header = item.observationHeader;
    final targetId = item.observation != 0 ? item.observation : item.id;
    final String codeStr = item.id != 0
        ? "OBS-#${item.id.toString().padLeft(3, '0')}"
        : (item.observation != 0 ? "OBS-#${item.observation}" : "OBS");
    final String checklistTitle =
        header.checklistName.isNotEmpty ? header.checklistName : "Observation";
    final String? remark = item.observationRemark;
    final String? actionTaken = item.actionTaken;
    final String? gapType = item.gapTypeName ?? item.gapType;
    final String status = item.status;
    final String projectName =
        header.projectName ?? controller.selectedProjectName.value;
    final String location = [
      if (header.towerName != null && header.towerName!.isNotEmpty)
        header.towerName,
      if (header.floorName != null && header.floorName!.isNotEmpty)
        header.floorName,
    ].join(' • ');
    final String customLoc = header.customLocation ?? '';
    final String createdBy = header.createdByName ?? '';
    final String createdByRole = header.createdByRoleName ?? '';
    final String rawDate =
        item.createdAt.isNotEmpty ? item.createdAt : (header.createdAt ?? '');
    final String createdDate = controller.formatDateTime(rawDate);

    // Build Assignee string from assignments or currentActor
    String assigneeText = '';
    if (item.assignments.isNotEmpty) {
      final activeAssignments =
          item.assignments.where((a) => a.isActive).toList();
      final listToUse =
          activeAssignments.isNotEmpty ? activeAssignments : item.assignments;
      final assignees = listToUse
          .map((a) {
            final name = (a.userName ?? '').trim();
            final role = (a.roleName ?? '').trim();
            if (name.isEmpty && role.isEmpty) return '';
            if (role.isNotEmpty) {
              return name.isNotEmpty ? '$name ($role)' : role;
            }
            return name;
          })
          .where((s) => s.isNotEmpty)
          .toList();
      assigneeText = assignees.join(', ');
    }
    if (assigneeText.isEmpty &&
        (item.currentActorName ?? '').trim().isNotEmpty) {
      final role = (item.currentActorRoleName ?? '').trim();
      assigneeText = role.isNotEmpty
          ? '${item.currentActorName} ($role)'
          : (item.currentActorName ?? '');
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
            maxWidth: 520,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        codeStr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (gapType != null && gapType.trim().isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFFECDD3)),
                        ),
                        child: Text(
                          gapType.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFBE123C),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: _getStatusBgColor(status),
                        borderRadius: BorderRadius.circular(5),
                        border:
                            Border.all(color: _getStatusBorderColor(status)),
                      ),
                      child: Text(
                        _formatStatusLabel(status),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _getStatusTextColor(status),
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 20, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // ── Scrollable Body ──
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Checklist Name
                      Text(
                        checklistTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Location & Project Info Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            if (projectName.isNotEmpty)
                              _buildPreviewRow(
                                Icons.apartment_rounded,
                                "Project",
                                projectName,
                              ),
                            if (location.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildPreviewRow(
                                Icons.layers_outlined,
                                "Location",
                                location,
                              ),
                            ],
                            if (customLoc.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildPreviewRow(
                                Icons.place_outlined,
                                "Custom Loc",
                                customLoc,
                              ),
                            ],
                            if (createdBy.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildPreviewRow(
                                Icons.person_outline,
                                "Created By",
                                "$createdBy${createdByRole.isNotEmpty ? ' ($createdByRole)' : ''}",
                              ),
                            ],
                            const SizedBox(height: 8),
                            _buildPreviewRow(
                              Icons.assignment_ind_outlined,
                              "Assignee",
                              assigneeText.isNotEmpty ? assigneeText : "N/A",
                            ),
                            if (createdDate.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _buildPreviewRow(
                                Icons.schedule_rounded,
                                "Date & Time",
                                createdDate,
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Remark / Observation Description
                      if (remark != null && remark.trim().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          "Observation Remark",
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Text(
                            remark.trim(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF92400E),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],

                      // Action Taken (if resolved)
                      if (actionTaken != null &&
                          actionTaken.trim().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Text(
                          "Action Taken (Resolution)",
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF15803D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Text(
                            actionTaken.trim(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF166534),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],

                      // Attachments (Photos)
                      if (item.attachments.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          "Attachments (${item.attachments.length})",
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.attachments.map((att) {
                            final isImage =
                                att.file.toLowerCase().endsWith('.png') ||
                                    att.file.toLowerCase().endsWith('.jpg') ||
                                    att.file.toLowerCase().endsWith('.jpeg') ||
                                    att.file.toLowerCase().endsWith('.webp') ||
                                    att.type.toLowerCase().contains('image');
                            return GestureDetector(
                              onTap: () {
                                if (isImage) {
                                  _viewImage(context, att.file);
                                }
                              },
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFCBD5E1)),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: isImage
                                    ? CachedNetworkImage(
                                        imageUrl: _getCompleteUrl(att.file),
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => const Center(
                                          child: SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        ),
                                        errorWidget: (_, __, ___) => const Icon(
                                          Icons.broken_image_outlined,
                                          color: Color(0xFF94A3B8),
                                          size: 24,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.insert_drive_file_outlined,
                                        color: Color(0xFF64748B),
                                        size: 24,
                                      ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // ── Footer Action ──
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(16)),
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "Close",
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Get.to(
                            () => ObservationItemDetailScreen(itemId: targetId),
                            transition: Transition.cupertino,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF7A22),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 16),
                        label: const Text(
                          "View Full Details",
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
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
      ),
    );
  }

  Widget _buildPreviewRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 6),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const Text(
          ": ",
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaginationFooter() {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Color(0xFF1D4ED8),
              ),
            ),
          ),
        );
      }
      if (controller.hasMore.value) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: OutlinedButton.icon(
              onPressed: () => controller.loadMoreObservationItems(),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1D4ED8),
                side: const BorderSide(color: Color(0xFFBFDBFE)),
                backgroundColor: const Color(0xFFEFF6FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.expand_more_rounded, size: 18),
              label: const Text(
                'Load More Observations',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }
}
