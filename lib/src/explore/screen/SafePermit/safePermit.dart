import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import 'RaiseSafePermit/raiseSafePermit.dart';
import 'RaiseSafePermitDetails/raiseSafePermitDetails.dart';
import 'safePermitController.dart';

class SafePermit extends StatefulWidget {
  const SafePermit({super.key});

  @override
  State<SafePermit> createState() => _SafePermitState();
}

class _SafePermitState extends State<SafePermit>
    with SingleTickerProviderStateMixin {
  final SafePermitController controller = Get.put(SafePermitController());
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _entryController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _headerFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
    ));
    _fabScale = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutBack),
    );
    _entryController.forward();

    _scrollController.addListener(_onScroll);
    if (controller.permitList.isEmpty) {
      controller.fetchPermits(refreshWorkflow: false);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 200) {
      controller.loadMorePermits();
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ─── Industrial Status Styling Helper ─────────────────────────
  Color _getStatusBgColor(String status, String subStatus) {
    final s = "$status $subStatus".toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFFEF2F2); // Red 50
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFFFF7ED); // Orange 50
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFFEFCE8); // Yellow/Amber 50
    }
    if (s.contains('closed')) {
      return const Color(0xFFEFF6FF); // Blue 50
    }
    if (s.contains('issued')) {
      return const Color(0xFFF0FDF4); // Green 50
    }
    return const Color(0xFFF1F5F9); // Slate 50
  }

  Color _getStatusBorderColor(String status, String subStatus) {
    final s = "$status $subStatus".toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFFECACA); // Red 200
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFFED7AA); // Orange 200
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFFEF08A); // Yellow 200
    }
    if (s.contains('closed')) {
      return const Color(0xFFBFDBFE); // Blue 200
    }
    if (s.contains('issued')) {
      return const Color(0xFFBBF7D0); // Green 200
    }
    return const Color(0xFFCBD5E1); // Slate 200
  }

  Color _getStatusTextColor(String status, String subStatus) {
    final s = "$status $subStatus".toLowerCase();
    if (s.contains('reject') || s.contains('cancel')) {
      return const Color(0xFFB91C1C); // Red 700
    }
    if (s.contains('closer') || s.contains('closure')) {
      return const Color(0xFFC2410C); // Orange 700
    }
    if (s.contains('approval') || s.contains('issue in progress')) {
      return const Color(0xFFA16207); // Yellow/Amber 700
    }
    if (s.contains('closed')) {
      return const Color(0xFF1D4ED8); // Blue 700
    }
    if (s.contains('issued')) {
      return const Color(0xFF15803D); // Green 700
    }
    return const Color(0xFF475569); // Slate 700
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Clean slate background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(62),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          centerTitle: false,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: Color(0xFFEA580C),
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Permit To Work',
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Obx(() => Text(
                          '${controller.filteredPermitList.length} of ${controller.totalCount.value} permits',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            // Download Register Action Button
            Padding(
              padding: const EdgeInsets.only(right: 12, top: 14, bottom: 14),
              child: Obx(() {
                final isDownloading = controller.isDownloadingRegister.value;
                final isDone = controller.registerDownloadDone.value;

                final Color bgColor = isDone
                    ? const Color(0xFFDCFCE7)
                    : (isDownloading
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFECFDF5));
                final Color borderColor = isDone
                    ? const Color(0xFF4ADE80)
                    : (isDownloading
                        ? const Color(0xFF6EE7B7)
                        : const Color(0xFFA7F3D0));
                final Color fgColor = isDone
                    ? const Color(0xFF15803D)
                    : const Color(0xFF059669);

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isDownloading
                        ? null
                        : () => controller.downloadRegisterExcel(),
                    borderRadius: BorderRadius.circular(8),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor),
                      ),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, anim) =>
                                  ScaleTransition(
                                scale: anim,
                                child: FadeTransition(
                                    opacity: anim, child: child),
                              ),
                              child: isDownloading
                                  ? SizedBox(
                                      key: const ValueKey('loading'),
                                      width: 13,
                                      height: 13,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: fgColor,
                                      ),
                                    )
                                  : isDone
                                      ? Icon(
                                          Icons.check_circle_rounded,
                                          key: const ValueKey('done'),
                                          size: 14,
                                          color: fgColor,
                                        )
                                      : Icon(
                                          Icons.file_download_outlined,
                                          key: const ValueKey('idle'),
                                          size: 14,
                                          color: fgColor,
                                        ),
                            ),
                            const SizedBox(width: 5),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Text(
                                isDownloading
                                    ? 'Downloading...'
                                    : (isDone
                                        ? 'Downloaded'
                                        : 'Download Register'),
                                key: ValueKey(
                                  isDownloading
                                      ? 'lbl_loading'
                                      : (isDone ? 'lbl_done' : 'lbl_idle'),
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: fgColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      body: Column(
        children: [
          // Primary Navigation Tabs: My Permits, Action Required, All / Closed
          // _buildPrimaryTabs(),

          // Search & Filter Header
          FadeTransition(
            opacity: _headerFade,
            child: SlideTransition(
              position: _headerSlide,
              child: _buildSearchAndFilters(),
            ),
          ),

          // Permit List Content
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFFEA580C),
              onRefresh: () async => controller.refreshPermits(
                  refreshWorkflow: true, isSilent: true),
              child: Obx(() {
                Widget child;
                if (controller.isLoading.value) {
                  child = KeyedSubtree(
                    key: const ValueKey('permit_loading'),
                    child: _buildLoadingSkeleton(),
                  );
                } else if (controller.errorMessage.isNotEmpty &&
                    controller.permitList.isEmpty) {
                  child = KeyedSubtree(
                    key: const ValueKey('permit_error'),
                    child: _buildErrorState(),
                  );
                } else {
                  final items = controller.filteredPermitList;
                  if (items.isEmpty) {
                    child = KeyedSubtree(
                      key: const ValueKey('permit_empty'),
                      child: _buildEmptyState(),
                    );
                  } else {
                    final bool showFooter = controller.isLoadingMore.value ||
                        controller.hasMore.value;
                    child = ListView.separated(
                      key: const ValueKey('permit_list'),
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                          left: 16, right: 16, top: 12, bottom: 90),
                      itemCount: items.length + (showFooter ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == items.length) {
                          return _buildPaginationFooter();
                        }
                        final item = items[index];
                        return _buildAnimatedPermitCard(item, index);
                      },
                    );
                  }
                }

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: child,
                );
              }),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (!controller.isMaker.value) {
          return const SizedBox.shrink();
        }
        return ScaleTransition(
          scale: _fabScale,
          child: FloatingActionButton.extended(
            onPressed: () async {
              await Get.to(() => RaiseSafePermit(
                    templates: controller.templatesList,
                    contractors: controller.apiContractorsList,
                  ));
              controller.refreshPermits();
            },
            elevation: 3,
            backgroundColor: const Color(0xFFEA580C),
            icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
            label: const Text(
              "Raise Permit",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                letterSpacing: 0.2,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAnimatedPermitCard(Map<String, dynamic> item, int index) {
    final int cappedIndex = index < 6 ? index : 0;
    final double beginInterval = (cappedIndex * 0.07).clamp(0.0, 0.42);
    return TweenAnimationBuilder<double>(
      key: ValueKey('ptw_card_${item['id'] ?? index}'),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: index < 6 ? 460 : 280),
      curve: Interval(beginInterval, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * 16),
            child: child,
          ),
        );
      },
      child: _buildPermitCard(item),
    );
  }

  // ─── KPI Metrics Bar (Commented out) ──────────────────────────
  /*
  Widget _buildKpiMetrics() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Obx(() {
          return Row(
            children: [
              _buildKpiItem(
                "APPROVAL",
                controller.pendingApprovalCount.value.toString(),
                const Color(0xFFD97706),
                const Color(0xFFFEFCE8),
                Icons.schedule_rounded,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "CLOSER",
                controller.pendingCloserCount.value.toString(),
                const Color(0xFFEA580C),
                const Color(0xFFFFF7ED),
                Icons.send_outlined,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "ISSUED",
                controller.issuedCount.value.toString(),
                const Color(0xFF16A34A),
                const Color(0xFFF0FDF4),
                Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "CLOSED",
                controller.closedCount.value.toString(),
                const Color(0xFF2563EB),
                const Color(0xFFEFF6FF),
                Icons.verified_outlined,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "REJECTED",
                controller.rejectedCount.value.toString(),
                const Color(0xFFDC2626),
                const Color(0xFFFEF2F2),
                Icons.highlight_off_rounded,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "CANCELLED",
                controller.cancelledCount.value.toString(),
                const Color(0xFF64748B),
                const Color(0xFFF1F5F9),
                Icons.cancel_outlined,
              ),
              const SizedBox(width: 8),
              _buildKpiItem(
                "TOTAL",
                controller.totalCount.value.toString(),
                const Color(0xFF7C3AED),
                const Color(0xFFF5F3FF),
                Icons.inventory_2_outlined,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildKpiItem(
    String label,
    String count,
    Color textColor,
    Color bgColor,
    IconData icon,
  ) {
    return Container(
      constraints: const BoxConstraints(minWidth: 84),
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textColor.withValues(alpha: 0.25),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: textColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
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
    );
  }
  */

  // ─── Primary Navigation Tabs (All Permits, Action Required, My Permits, Closed) ──
  /*
  Widget _buildPrimaryTabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Obx(() {
          final active = controller.selectedTabIndex.value;
          return Row(
            children: [
              _buildTabButton(
                index: 0,
                isActive: active == 0,
                label: 'All Permits',
                icon: Icons.inventory_2_outlined,
                badgeCount: controller.totalCount.value,
              ),
              const SizedBox(width: 4),
              _buildTabButton(
                index: 1,
                isActive: active == 1,
                label: 'Action Req',
                icon: Icons.pending_actions_rounded,
                badgeCount: controller.pendingApprovalCount.value,
              ),
              const SizedBox(width: 4),
              _buildTabButton(
                index: 2,
                isActive: active == 2,
                label: 'My Permits',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(width: 4),
              _buildTabButton(
                index: 3,
                isActive: active == 3,
                label: 'Closed',
                icon: Icons.task_alt_rounded,
                badgeCount: controller.closedCount.value,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required bool isActive,
    required String label,
    required IconData icon,
    int? badgeCount,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () => controller.switchTab(index),
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isActive
                    ? const Color(0xFFEA580C)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive
                        ? const Color(0xFF0F172A)
                        : const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeCount != null && badgeCount > 0) ...[
                const SizedBox(width: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFEA580C)
                        : const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
  */

  // ─── Search & Quick Filter Chips ─────────────────────────────
  Widget _buildSearchAndFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
      child: Column(
        children: [
          // Search & Filter Actions row
          Row(
            children: [
              // Search Field
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) => controller.searchQuery.value = val,
                    style: const TextStyle(
                        fontSize: 13.5, color: Color(0xFF1E293B)),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      hintText: "Search PTW by number, contractor, type...",
                      hintStyle: const TextStyle(
                          fontSize: 12.5, color: Color(0xFF94A3B8)),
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
              ),
              const SizedBox(width: 8),

              // Filter Button (Type, Contractor & Date range)
              Obx(() {
                final hasAdvancedFilter = controller
                        .fromDate.value.isNotEmpty ||
                    controller.selectedTypeFilter.value != 'All Types' ||
                    controller.selectedContractor.value != 'All Contractors';

                return InkWell(
                  onTap: () => _showFilterBottomSheet(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: hasAdvancedFilter
                          ? const Color(0xFFFFF7ED)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: hasAdvancedFilter
                            ? const Color(0xFFFED7AA)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_list_rounded,
                          size: 18,
                          color: hasAdvancedFilter
                              ? const Color(0xFFEA580C)
                              : const Color(0xFF64748B),
                        ),
                        if (hasAdvancedFilter) ...[
                          const SizedBox(width: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEA580C),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(width: 8),

              // Clear All Filters button (if active)
              Obx(() {
                final isFiltered = controller.selectedStatusFilter.value !=
                        'Pending for Approval' ||
                    controller.searchQuery.isNotEmpty ||
                    controller.fromDate.value.isNotEmpty ||
                    controller.selectedTypeFilter.value != 'All Types' ||
                    controller.selectedContractor.value != 'All Contractors';
                if (!isFiltered) return const SizedBox.shrink();

                return TextButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    controller.searchQuery.value = '';
                    controller.clearDateRange();
                    controller.selectedTypeFilter.value = 'All Types';
                    controller.selectedContractor.value = 'All Contractors';
                    controller.setStatusFilter('Pending for Approval');
                  },
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Text(
                    'Clear',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFEA580C),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 10),

          // Horizontal Status Filter Chips (matching the 6 columns in screenshot)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Obx(() {
              final selected = controller.selectedStatusFilter.value;

              final filterTabs = [
                /*
                {
                  'key': 'All',
                  'label': 'All',
                  'icon': Icons.tune_rounded,
                  'count': controller.totalCount.value,
                  'color': const Color(0xFF0F172A),
                  'bg': const Color(0xFFF1F5F9),
                },
                */
                {
                  'key': 'Pending for Approval',
                  'label': 'Pending for Approval',
                  'icon': Icons.schedule_rounded,
                  'count': controller.pendingApprovalCount.value,
                  'color': const Color(0xFFCA8A04),
                  'bg': const Color(0xFFFEFCE8),
                },
                {
                  'key': 'Pending for Closer',
                  'label': 'Pending for Closer',
                  'icon': Icons.send_rounded,
                  'count': controller.pendingCloserCount.value,
                  'color': const Color(0xFFEA580C),
                  'bg': const Color(0xFFFFF7ED),
                },
                {
                  'key': 'Issued Permits',
                  'label': 'Issued Permits',
                  'icon': Icons.check_circle_outline_rounded,
                  'count': controller.issuedCount.value,
                  'color': const Color(0xFF16A34A),
                  'bg': const Color(0xFFF0FDF4),
                },
                {
                  'key': 'Closed Permits',
                  'label': 'Closed Permits',
                  'icon': Icons.verified_outlined,
                  'count': controller.closedCount.value,
                  'color': const Color(0xFF2563EB),
                  'bg': const Color(0xFFEFF6FF),
                },
                {
                  'key': 'Rejected Permits',
                  'label': 'Rejected Permits',
                  'icon': Icons.highlight_off_rounded,
                  'count': controller.rejectedCount.value,
                  'color': const Color(0xFFDC2626),
                  'bg': const Color(0xFFFEF2F2),
                },
                {
                  'key': 'Cancelled Permits',
                  'label': 'Cancelled Permits',
                  'icon': Icons.cancel_outlined,
                  'count': controller.cancelledCount.value,
                  'color': const Color(0xFF64748B),
                  'bg': const Color(0xFFF1F5F9),
                },
              ];

              return Row(
                children: filterTabs.map((tab) {
                  final key = tab['key'] as String;
                  final label = tab['label'] as String;
                  final icon = tab['icon'] as IconData;
                  final count = tab['count'] as int;
                  final color = tab['color'] as Color;
                  final isSelected = selected == key;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => controller.setStatusFilter(key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF0F172A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFE2E8F0),
                            width: 1.1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              icon,
                              size: 14,
                              color: isSelected ? Colors.white : color,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.2)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : (count > 0
                                          ? color
                                          : const Color(0xFF94A3B8)),
                                ),
                              ),
                            ),
                          ],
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

  // ─── Industrial PTW Card ─────────────────────────────────────
  Widget _buildPermitCard(Map<String, dynamic> item) {
    final String ptwNo = item['ptw_no'] ?? 'PTW';
    final String workType =
        (item['work_type'] ?? 'GENERAL WORK').toString().toUpperCase();
    final String status = item['status'] ?? 'Pending';
    final String subStatus = item['sub_status'] ?? status;
    final String rawContractor = (item['contractor'] ?? '').toString().trim();
    final String contractor =
        rawContractor.isNotEmpty ? rawContractor : 'Internal';
    final String wing = (item['wing'] ?? '').toString().trim();
    final String timeWindow = (item['time_window'] ?? '').toString().trim();
    final bool isOverdue = item['is_overdue'] == true;
    final String remainingTime =
        (item['remaining_time'] ?? '').toString().trim();
    final String startTimeDisplay =
        (item['start_time_display'] ?? '').toString().trim();
    final String createdAt = item['created_at'] ?? '';
    final String waitingOn = item['waiting_on'] ?? '';
    final String currentlyWith =
        (item['currently_with'] ?? waitingOn).toString().trim();
    final int rejectionCount = item['rejection_count'] ?? 0;
    final String rejectionType = item['rejection_type'] ?? 'Approval Rejection';
    final int rejectionMax = item['rejection_max'] ?? 3;
    final String issuedDate = item['issued_date'] ?? '';
    final String closedDate = item['closed_date'] ?? '';
    final String rejectedDate = item['rejected_date'] ?? '';
    final bool canRequestClosure = item['can_request_closure'] ?? false;
    final bool canResubmit = item['can_resubmit'] ?? false;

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
          onTap: () async {
            if (item['id'] != null) {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RaiseSafePermitDetails(permitId: item['id']),
                ),
              );
              controller.refreshPermits(refreshWorkflow: true, isSilent: true);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Work Type Title, Sub-Status Badge & View Action
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Work Type Title
                    Expanded(
                      child: Text(
                        workType,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Status Pill Badge (e.g. Issue In Progress, Closure In Progress, Issued, Closed, Rejected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: _getStatusBgColor(status, subStatus),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: _getStatusBorderColor(status, subStatus)),
                      ),
                      child: Text(
                        subStatus,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _getStatusTextColor(status, subStatus),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // View / Action Pill Button
                    Obx(() {
                      final bool showAction =
                          controller.canUserTakeAction(item);
                      return InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () async {
                          if (item['id'] != null) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RaiseSafePermitDetails(permitId: item['id']),
                              ),
                            );
                            controller.refreshPermits(
                                refreshWorkflow: true, isSilent: true);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: showAction
                                ? const Color(0xFFFFF7ED)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: showAction
                                  ? const Color(0xFFFED7AA)
                                  : const Color(0xFFBFDBFE),
                            ),
                          ),
                          child: Text(
                            showAction ? 'Action' : 'View',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: showAction
                                  ? const Color(0xFFEA580C)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 10),

                // Tags Row: Contractor, Wing & PTW Number
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    // Contractor Tag (e.g. 👤 Internal)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_outline_rounded,
                              size: 13, color: Color(0xFF2563EB)),
                          const SizedBox(width: 4),
                          Text(
                            contractor,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Wing Tag (e.g. 🏢 Wing: Tower 1)
                    if (wing.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.apartment_rounded,
                                size: 13, color: Color(0xFF475569)),
                            const SizedBox(width: 4),
                            RichText(
                              text: TextSpan(
                                children: [
                                  const TextSpan(
                                    text: 'Wing: ',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  TextSpan(
                                    text: wing,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    // PTW No Tag (e.g. 📄 PTW No.: ADL-AN-PTW-GW-1329)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.description_outlined,
                              size: 13, color: Color(0xFF475569)),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              "PTW No.: $ptwNo",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (currentlyWith.isNotEmpty ||
                    timeWindow.isNotEmpty ||
                    isOverdue ||
                    remainingTime.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (currentlyWith.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.manage_accounts_outlined,
                                  size: 13, color: Color(0xFF475569)),
                              const SizedBox(width: 4),
                              Flexible(
                                child: RichText(
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: 'Currently With: ',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                      TextSpan(
                                        text: currentlyWith,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (timeWindow.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: isOverdue
                                ? const Color(0xFFFEF2F2)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: isOverdue
                                  ? const Color(0xFFFECACA)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 13,
                                color: isOverdue
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF475569),
                              ),
                              const SizedBox(width: 4),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Time: ',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: isOverdue
                                            ? const Color(0xFF991B1B)
                                            : const Color(0xFF64748B),
                                      ),
                                    ),
                                    TextSpan(
                                      text: timeWindow,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isOverdue
                                            ? const Color(0xFFDC2626)
                                            : const Color(0xFF0F172A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (isOverdue)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline_rounded,
                                  size: 13, color: Color(0xFFDC2626)),
                              SizedBox(width: 4),
                              Text(
                                'Overdue',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (remainingTime.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFFDE68A)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  size: 13, color: Color(0xFFD97706)),
                              const SizedBox(width: 4),
                              Text(
                                remainingTime,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 10),

                // Timestamp & Details Row (exactly matching screenshot formats)
                if (status == 'Closed') ...[
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Issued Date: ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: issuedDate.isNotEmpty ? issuedDate : '—',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(
                          text: '   Closed Date: ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: closedDate.isNotEmpty ? closedDate : '—',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (status == 'Rejected') ...[
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Issued Date: ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: issuedDate.isNotEmpty ? issuedDate : '—',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(
                          text: '   Rejected Date: ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: rejectedDate.isNotEmpty ? rejectedDate : '—',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    'Start Time: ${startTimeDisplay.isNotEmpty ? startTimeDisplay : (issuedDate.isNotEmpty ? issuedDate : createdAt)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],

                // Rejection text info (e.g. Approval Rejection 1 of 3 / Closure Rejection 1 of 3)
                if (rejectionCount > 0) ...[
                  const SizedBox(height: 5),
                  Text(
                    "$rejectionType $rejectionCount of $rejectionMax",
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFEA580C),
                    ),
                  ),
                ],

                // Action Buttons matching Screenshot:
                // 1) Issued: [Request Closure] (Orange button) - Maker only
                if (status == 'Issued' || canRequestClosure)
                  Obx(() {
                    if (!controller.isMaker.value) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: () => _showRequestClosureDialog(
                              context,
                              permitId: item['id'],
                              ptwNo: ptwNo,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEA580C),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: const Text(
                              'Request Closure',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),

                // 2) Closed: [Download Report] (Green) & [Download TBT Attendance] (Purple)
                if (status == 'Closed') ...[
                  const SizedBox(height: 10),
                  Obx(() {
                    final activeKey = controller.downloadingPermitKey.value;
                    final isReportLoading =
                        activeKey == '${item['id']}_report';
                    final isTbtLoading =
                        activeKey == '${item['id']}_tbt-attendance-report';

                    return Row(
                      children: [
                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: isReportLoading
                                ? null
                                : () {
                                    controller.downloadPermitReport(
                                      permitId: item['id'],
                                      ptwNo: ptwNo,
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669),
                              disabledBackgroundColor:
                                  const Color(0xFF059669).withValues(alpha: 0.7),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: isReportLoading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Download Report',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 32,
                          child: ElevatedButton(
                            onPressed: isTbtLoading
                                ? null
                                : () {
                                    controller.downloadTbtAttendanceReport(
                                      permitId: item['id'],
                                      ptwNo: ptwNo,
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              disabledBackgroundColor:
                                  const Color(0xFF7C3AED).withValues(alpha: 0.7),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            child: isTbtLoading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Download TBT Attendance',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],

                // 3) Rejected: [Resubmit] (Blue button)
                if (status == 'Rejected' || canResubmit) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (item['id'] != null) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  RaiseSafePermitDetails(permitId: item['id']),
                            ),
                          );
                          controller.refreshPermits(
                              refreshWorkflow: true, isSilent: true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: const Text(
                        'Resubmit',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Request Closure Dialog ──────────────────────────────────
  void _showRequestClosureDialog(BuildContext context,
      {required dynamic permitId, required String ptwNo}) {
    final TextEditingController remarksCtrl = TextEditingController();
    final SignatureController sigCtrl = SignatureController(
      penStrokeWidth: 3.0,
      penColor: const Color(0xFF0F172A),
      exportBackgroundColor: Colors.transparent,
    );
    bool consentAccepted = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dlgCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 520),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.assignment_turned_in_rounded,
                                color: Color(0xFFFF7A22),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Request Closure',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Route permit $ptwNo into the closure review workflow.',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Navigator.of(dlgCtx).pop();
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded,
                                    size: 18, color: Color(0xFF475569)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                          height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Text(
                          'Are you sure all permit work has finished on site? This will route the permit into the closure review workflow.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                            height: 1.4,
                          ),
                        ),
                      ),

                      // Closure remarks (optional)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: TextField(
                          controller: remarksCtrl,
                          maxLines: 2,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF0F172A)),
                          decoration: InputDecoration(
                            hintText: 'Closure remarks (optional)...',
                            hintStyle: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF94A3B8),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFFF7A22)),
                            ),
                          ),
                        ),
                      ),

                      // Declaration / Consent Checkbox
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: InkWell(
                          onTap: () {
                            setDialogState(() {
                              consentAccepted = !consentAccepted;
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: consentAccepted,
                                  activeColor: const Color(0xFFFF7A22),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setDialogState(() {
                                        consentAccepted = val;
                                      });
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'I confirm all permit work has finished on site and request closure.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Signature Canvas
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Signature *',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFCBD5E1), width: 1.2),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Signature(
                                controller: sigCtrl,
                                backgroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Footer Action Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF8FAFC),
                          border:
                              Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Clear button
                            OutlinedButton.icon(
                              onPressed: () => sigCtrl.clear(),
                              icon: const Icon(Icons.refresh_rounded,
                                  size: 15, color: Color(0xFF475569)),
                              label: const Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side:
                                    const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                minimumSize: const Size(0, 36),
                              ),
                            ),

                            // Cancel & Confirm Buttons
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.of(dlgCtx).pop();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    minimumSize: const Size(0, 36),
                                  ),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Obx(() {
                                  final isSubmitting =
                                      controller.isSubmittingClosure.value;
                                  return ElevatedButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            if (sigCtrl.isEmpty) {
                                              Get.snackbar(
                                                'Signature Required',
                                                'Please draw your signature before requesting closure.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons
                                                        .warning_amber_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                              return;
                                            }

                                            if (!consentAccepted) {
                                              Get.snackbar(
                                                'Consent Required',
                                                'Please accept the declaration checkbox to request closure.',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons
                                                        .warning_amber_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                              return;
                                            }

                                            final bytes =
                                                await sigCtrl.toPngBytes();
                                            if (bytes == null ||
                                                bytes.isEmpty) {
                                              return;
                                            }

                                            final success = await controller
                                                .requestPermitClosure(
                                              permitId: permitId,
                                              signatureBytes: bytes,
                                              remarks: remarksCtrl.text.trim(),
                                              consentAccepted: consentAccepted,
                                            );

                                            if (dlgCtx.mounted) {
                                              Navigator.of(dlgCtx).pop();
                                            }

                                            if (success) {
                                              Get.snackbar(
                                                'Success',
                                                'Permit closure requested successfully for $ptwNo!',
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFF0FDF4),
                                                colorText:
                                                    const Color(0xFF15803D),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 3),
                                                icon: const Icon(
                                                    Icons
                                                        .check_circle_rounded,
                                                    color: Color(0xFF16A34A)),
                                              );
                                            } else {
                                              final errorMsg = controller
                                                      .lastClosureError
                                                      .value
                                                      .isNotEmpty
                                                  ? controller
                                                      .lastClosureError.value
                                                  : 'Failed to request closure for $ptwNo. Please try again.';
                                              Get.snackbar(
                                                'Action Failed',
                                                errorMsg,
                                                snackPosition:
                                                    SnackPosition.BOTTOM,
                                                backgroundColor:
                                                    const Color(0xFFFEF2F2),
                                                colorText:
                                                    const Color(0xFFDC2626),
                                                margin:
                                                    const EdgeInsets.all(16),
                                                borderRadius: 8,
                                                duration:
                                                    const Duration(seconds: 4),
                                                icon: const Icon(
                                                    Icons
                                                        .error_outline_rounded,
                                                    color: Color(0xFFDC2626)),
                                              );
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFF7A22),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                    child: isSubmitting
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child:
                                                CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<
                                                          Color>(
                                                      Colors.white),
                                            ),
                                          )
                                        : const Text(
                                            'Request Closure',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                  );
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      remarksCtrl.dispose();
      sigCtrl.dispose();
    });
  }

  // ─── Loading Skeleton ─────────────────────────────────────────
  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                    width: 140,
                    height: 16,
                    decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4))),
                const Spacer(),
                Container(
                    width: 90,
                    height: 20,
                    decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(4))),
              ],
            ),
            const SizedBox(height: 12),
            Container(
                width: 200,
                height: 14,
                decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 12),
            Container(
                width: double.infinity,
                height: 1,
                color: const Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Container(
                width: 120,
                height: 12,
                decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4))),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────
  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 64).clamp(0.0, double.infinity),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF7ED),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_late_outlined,
                size: 48,
                color: Color(0xFFEA580C),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Permits Found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'No permit-to-work records match your current filter criteria.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _searchCtrl.clear();
                controller.searchQuery.value = '';
                controller.clearDateRange();
                controller.selectedTypeFilter.value = 'All Types';
                controller.selectedContractor.value = 'All Contractors';
                controller.setStatusFilter('Pending for Approval');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEA580C),
                side: const BorderSide(color: Color(0xFFFED7AA)),
                backgroundColor: const Color(0xFFFFF7ED),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: const Text('Reset Filters'),
            ),
          ],
        ),
            ),
          ),
        );
      },
    );
  }

  // ─── Error State ──────────────────────────────────────────────
  Widget _buildErrorState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF2F2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 48,
                color: Color(0xFFDC2626),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Permits',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              controller.errorMessage.value.isNotEmpty
                  ? controller.errorMessage.value
                  : 'An error occurred while fetching permit records.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => controller.refreshPermits(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text(
                'Try Again',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Type, Contractor & Date Range Filter Bottom Sheet ───────
  void _showFilterBottomSheet(BuildContext context) {
    if (controller.templatesList.isEmpty &&
        !controller.isTemplatesLoading.value) {
      controller.fetchTemplates();
    }
    if (controller.apiContractorsList.isEmpty &&
        !controller.isContractorsLoading.value) {
      controller.fetchContractors();
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filter Permits',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 20, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 16),

                  // Type Dropdown
                  const Text(
                    'Type',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(() {
                    final typeOptions = controller.workTypes.isNotEmpty
                        ? controller.workTypes
                        : <String>['All Types'];
                    final safeTypeVal = typeOptions
                            .contains(controller.selectedTypeFilter.value)
                        ? controller.selectedTypeFilter.value
                        : 'All Types';

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: controller.isTemplatesLoading.value &&
                              typeOptions.length <= 1
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Loading permit types...',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: safeTypeVal,
                                isExpanded: true,
                                items: typeOptions.map((t) {
                                  return DropdownMenuItem<String>(
                                    value: t,
                                    child: Text(
                                      t,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF0F172A),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      controller.selectedTypeFilter.value = val;
                                    });
                                  }
                                },
                              ),
                            ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Contractor Dropdown
                  const Text(
                    'Contractor',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(() {
                    final contractorOptions =
                        controller.contractorsList.isNotEmpty
                            ? controller.contractorsList
                            : <String>['All Contractors'];
                    final safeContractorVal = contractorOptions
                            .contains(controller.selectedContractor.value)
                        ? controller.selectedContractor.value
                        : 'All Contractors';

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: controller.isContractorsLoading.value &&
                              contractorOptions.length <= 1
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Loading contractors...',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: safeContractorVal,
                                isExpanded: true,
                                items: contractorOptions.map((c) {
                                  return DropdownMenuItem<String>(
                                    value: c,
                                    child: Text(
                                      c,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF0F172A),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      controller.selectedContractor.value = val;
                                    });
                                  }
                                },
                              ),
                            ),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Date Range Picker
                  const Text(
                    'Date Range',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.light(
                                primary: Color(0xFFEA580C),
                                onPrimary: Colors.white,
                                onSurface: Color(0xFF0F172A),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        final from =
                            "${picked.start.year}-${picked.start.month.toString().padLeft(2, '0')}-${picked.start.day.toString().padLeft(2, '0')}";
                        final to =
                            "${picked.end.year}-${picked.end.month.toString().padLeft(2, '0')}-${picked.end.day.toString().padLeft(2, '0')}";
                        setModalState(() {
                          controller.fromDate.value = from;
                          controller.toDate.value = to;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.date_range_rounded,
                              size: 18, color: Color(0xFFEA580C)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Obx(() {
                              if (controller.fromDate.value.isNotEmpty &&
                                  controller.toDate.value.isNotEmpty) {
                                return Text(
                                  "${controller.fromDate.value} to ${controller.toDate.value}",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                );
                              }
                              return const Text(
                                "Select Date Range (All Dates)",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF94A3B8),
                                ),
                              );
                            }),
                          ),
                          if (controller.fromDate.value.isNotEmpty)
                            InkWell(
                              onTap: () {
                                setModalState(() {
                                  controller.clearDateRange();
                                });
                              },
                              child: const Icon(Icons.close_rounded,
                                  size: 16, color: Color(0xFF94A3B8)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.selectedTypeFilter.value = 'All Types';
                            controller.selectedContractor.value =
                                'All Contractors';
                            controller.clearDateRange();
                            Navigator.pop(ctx);
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA580C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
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
                color: Color(0xFFEA580C),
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
              onPressed: () => controller.loadMorePermits(),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEA580C),
                side: const BorderSide(color: Color(0xFFFED7AA)),
                backgroundColor: const Color(0xFFFFF7ED),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.expand_more_rounded, size: 18),
              label: const Text(
                'Load More Permits',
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
