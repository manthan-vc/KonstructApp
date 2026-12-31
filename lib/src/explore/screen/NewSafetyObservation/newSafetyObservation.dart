// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

// Project imports:
import '../SafetyObservation/MakerViewObservation/makerViewObservation.dart';
import '../SafetyObservation/RaiseSafetyObservation/raise_safety_observation.dart';
import 'NewSafetyObservationController.dart';
import 'new_safety_observation_model.dart';

class NewSafetyObservation extends StatefulWidget {
  final bool embedded;

  const NewSafetyObservation({super.key, this.embedded = false});

  @override
  State<NewSafetyObservation> createState() => _NewSafetyObservationState();
}

class _NewSafetyObservationState extends State<NewSafetyObservation> {
  final NewSafetyObservationController controller =
      Get.put(NewSafetyObservationController());

  @override
  Widget build(BuildContext context) {
    final bodyContent = RefreshIndicator(
      color: const Color(0xFFEA580C),
      onRefresh: () => controller.fetchObservations(isRefresh: true),
      child: SingleChildScrollView(
        controller: controller.scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Hero Banner
            _buildTopBanner(context),
            const SizedBox(height: 14),

            // Summary Key Metrics Cards
            _buildMetricsSection(),
            const SizedBox(height: 12),

            // Quick Filter Pills (Risk & Categories)
            _buildQuickFilterPills(),
            const SizedBox(height: 14),

            // Search Bar
            _buildSearchBar(),
            const SizedBox(height: 12),

            // Section Tabs (Pending for Rectification, Pending for Review, All)
            _buildTabSelector(),
            const SizedBox(height: 14),

            // Active Filters Bar (if any filter active)
            _buildActiveFiltersIndicator(),

            // Observations List with Infinite Scroll
            _buildObservationsList(),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );

    if (widget.embedded) {
      return ColoredBox(
        color: const Color(0xFFF8FAFC),
        child: bodyContent,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 20, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Safety Observations",
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontFamily: "Inter",
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Obx(() {
            final isBusy =
                controller.isRefreshing.value || controller.isLoading.value;
            return IconButton(
              tooltip: "Refresh",
              icon: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFEA580C),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded,
                      color: Color(0xFF475569), size: 21),
              onPressed: isBusy
                  ? null
                  : () => controller.loadContextAndFetch(isRefresh: true),
            );
          }),
          Obx(() {
            if (!controller.isChecker) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: () => Get.to(() => const RaiseSafetyObservation()),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEA580C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: Colors.white),
                      SizedBox(width: 3),
                      Text(
                        "Raise",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Obx(() {
            if (controller.isRefreshing.value) {
              return const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFFEA580C),
                backgroundColor: Color(0xFFFFEDD5),
              );
            }
            return const Divider(height: 1, color: Color(0xFFE2E8F0));
          }),
        ),
      ),
      body: bodyContent,
    );
  }

  // ─── Top Hero Banner ──────────────────────────────────────────
  Widget _buildTopBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEA580C), // Vibrant Orange
            Color(0xFFF97316), // Light Orange
            Color(0xFFFB923C), // Amber Glow
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEA580C).withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.shield_outlined,
                          color: Colors.white, size: 14),
                      SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          "SAFETY AUDIT & HAZARDS",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Obx(() => Text(
                    "Total: ${controller.summary.value.totalRaisedObservations}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Safety Observations",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              fontFamily: "Inter",
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Track site observations, assign rectifications, and complete safety reviews.",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
              height: 1.35,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Summary Key Metrics (Mobile 2x2 Grid) ─────────────────────
  Widget _buildMetricsSection() {
    return Obx(() {
      final s = controller.summary.value;
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: "Pending Action",
                  count: s.totalPendingRectification > 0
                      ? s.totalPendingRectification
                      : s.pendingRectification,
                  subtitle: "Awaiting rectification",
                  icon: Icons.schedule_rounded,
                  color: const Color(0xFFD97706), // Amber
                  bgColor: const Color(0xFFFFFBEB),
                  onTap: () => controller.changeTab('rectification'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  title: "Pending Review",
                  count: s.pendingReview,
                  subtitle: "Ready for verification",
                  icon: Icons.visibility_outlined,
                  color: const Color(0xFFEA580C), // Orange
                  bgColor: const Color(0xFFFFF7ED),
                  onTap: () => controller.changeTab('review'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  title: "Open Observations",
                  count: s.openObservations,
                  subtitle: "Active site issues",
                  icon: Icons.folder_open_rounded,
                  color: const Color(0xFF0284C7), // Sky Blue
                  bgColor: const Color(0xFFF0F9FF),
                  onTap: () => controller.changeTab('all'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricCard(
                  title: "Approved / Closed",
                  count: s.closedObservations > 0
                      ? s.closedObservations
                      : s.approvedObservations,
                  subtitle: "Verified & resolved",
                  icon: Icons.check_circle_outline_rounded,
                  color: const Color(0xFF10B981), // Emerald Green
                  bgColor: const Color(0xFFECFDF5),
                  onTap: () => controller.changeTab('all'),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildMetricCard({
    required String title,
    required int count,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "$count",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: "Inter",
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Quick Filter Pills (Risk & Categories) ───────────────────
  Widget _buildQuickFilterPills() {
    return Obx(() {
      final s = controller.summary.value;
      final currentRisk = controller.selectedRiskFilter.value;
      final currentCat = controller.selectedCategoryFilter.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            // High Risk Chip
            _buildInteractivePill(
              label: "High Risk (${s.highRisk})",
              isSelected: currentRisk == 'High Risk',
              activeColor: const Color(0xFFB91C1C),
              activeBg: const Color(0xFFFEE2E2),
              defaultColor: const Color(0xFFB91C1C),
              defaultBg: const Color(0xFFFEF2F2),
              icon: Icons.warning_rounded,
              onTap: () => controller.toggleRiskFilter('High Risk'),
            ),
            const SizedBox(width: 6),

            // Medium Risk Chip
            _buildInteractivePill(
              label: "Medium Risk (${s.mediumRisk})",
              isSelected: currentRisk == 'Medium Risk',
              activeColor: const Color(0xFFB45309),
              activeBg: const Color(0xFFFEF3C7),
              defaultColor: const Color(0xFFD97706),
              defaultBg: const Color(0xFFFFFBEB),
              icon: Icons.speed_rounded,
              onTap: () => controller.toggleRiskFilter('Medium Risk'),
            ),
            const SizedBox(width: 6),

            // Low Risk Chip
            _buildInteractivePill(
              label: "Low Risk (${s.lowRisk})",
              isSelected: currentRisk == 'Low Risk',
              activeColor: const Color(0xFF15803D),
              activeBg: const Color(0xFFDCFCE7),
              defaultColor: const Color(0xFF16A34A),
              defaultBg: const Color(0xFFF0FDF4),
              icon: Icons.check_circle_outline_rounded,
              onTap: () => controller.toggleRiskFilter('Low Risk'),
            ),
            const SizedBox(width: 8),

            Container(
              height: 20,
              width: 1,
              color: const Color(0xFFCBD5E1),
              margin: const EdgeInsets.symmetric(horizontal: 2),
            ),
            const SizedBox(width: 8),

            // Unsafe Act Chip
            _buildInteractivePill(
              label: "Unsafe Act (${s.unsafeActObservations})",
              isSelected: currentCat == 'Unsafe Act',
              activeColor: const Color(0xFFDC2626),
              activeBg: const Color(0xFFFEE2E2),
              defaultColor: const Color(0xFF475569),
              defaultBg: const Color(0xFFF1F5F9),
              icon: Icons.person_off_outlined,
              onTap: () => controller.toggleCategoryFilter('Unsafe Act'),
            ),
            const SizedBox(width: 6),

            // Unsafe Condition Chip
            _buildInteractivePill(
              label: "Unsafe Condition (${s.unsafeConditionObservations})",
              isSelected: currentCat == 'Unsafe Condition',
              activeColor: const Color(0xFFEA580C),
              activeBg: const Color(0xFFFFEDD5),
              defaultColor: const Color(0xFF475569),
              defaultBg: const Color(0xFFF1F5F9),
              icon: Icons.report_problem_outlined,
              onTap: () => controller.toggleCategoryFilter('Unsafe Condition'),
            ),
            const SizedBox(width: 6),

            // Overdue indicator
            if (s.overdueObservations > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFFE4E6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time_filled_rounded,
                        size: 13, color: Color(0xFFE11D48)),
                    const SizedBox(width: 4),
                    Text(
                      "Overdue: ${s.overdueObservations}",
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE11D48),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildInteractivePill({
    required String label,
    required bool isSelected,
    required Color activeColor,
    required Color activeBg,
    required Color defaultColor,
    required Color defaultBg,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : defaultBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 13, color: isSelected ? activeColor : defaultColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? activeColor : defaultColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Search Bar ───────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: (val) {
          controller.searchQuery.value = val;
          controller.displayedItemCount.value = controller.pageSize;
        },
        decoration: InputDecoration(
          hintText: "Search report no, contractor, wing, text...",
          hintStyle: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(Icons.search_rounded,
              color: Color(0xFF94A3B8), size: 20),
          suffixIcon: Obx(() {
            if (controller.searchQuery.value.isNotEmpty) {
              return IconButton(
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: Color(0xFF94A3B8)),
                onPressed: () {
                  controller.searchController.clear();
                  controller.searchQuery.value = '';
                  controller.displayedItemCount.value = controller.pageSize;
                },
              );
            }
            return const SizedBox.shrink();
          }),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  // ─── Section Tabs ─────────────────────────────────────────────
  Widget _buildTabSelector() {
    return Obx(() {
      final s = controller.summary.value;
      final currentTab = controller.selectedTab.value;

      final tabs = [
        _TabItem(
          id: 'rectification',
          title: "Pending Rectification",
          count: s.totalPendingRectification > 0
              ? s.totalPendingRectification
              : controller.pendingRectificationList.length,
          icon: Icons.schedule_rounded,
          iconColor: const Color(0xFFD97706),
          badgeColor: const Color(0xFFFEF3C7),
          badgeTextColor: const Color(0xFFB45309),
        ),
        _TabItem(
          id: 'review',
          title: "Pending Review",
          count: s.pendingReview > 0
              ? s.pendingReview
              : controller.pendingReviewList.length,
          icon: Icons.visibility_outlined,
          iconColor: const Color(0xFFEA580C),
          badgeColor: const Color(0xFFFFEDD5),
          badgeTextColor: const Color(0xFFC2410C),
        ),
        _TabItem(
          id: 'all',
          title: "All",
          count: controller.allObservations.length,
          icon: Icons.list_alt_rounded,
          iconColor: const Color(0xFF475569),
          badgeColor: const Color(0xFFF1F5F9),
          badgeTextColor: const Color(0xFF475569),
        ),
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((t) {
            final isSelected = currentTab == t.id;
            return GestureDetector(
              onTap: () => controller.changeTab(t.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFEA580C)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.4 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color:
                                const Color(0xFFEA580C).withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, color: t.iconColor, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      t.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? const Color(0xFF0F172A)
                            : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? t.badgeColor : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        "${t.count}",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? t.badgeTextColor
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ─── Active Filters Indicator ─────────────────────────────────
  Widget _buildActiveFiltersIndicator() {
    return Obx(() {
      final hasRisk = controller.selectedRiskFilter.value != 'All';
      final hasCat = controller.selectedCategoryFilter.value != 'All';
      final hasSearch = controller.searchQuery.value.trim().isNotEmpty;

      if (!hasRisk && !hasCat && !hasSearch) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Active Filters",
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
                InkWell(
                  onTap: () => controller.clearAllFilters(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      "Clear All",
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEA580C),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (hasRisk)
                  _buildFilterBadge(
                    "Risk: ${controller.selectedRiskFilter.value}",
                    () => controller
                        .toggleRiskFilter(controller.selectedRiskFilter.value),
                  ),
                if (hasCat)
                  _buildFilterBadge(
                    "Category: ${controller.selectedCategoryFilter.value}",
                    () => controller.toggleCategoryFilter(
                        controller.selectedCategoryFilter.value),
                  ),
                if (hasSearch)
                  _buildFilterBadge(
                    "Query: ${controller.searchQuery.value}",
                    () {
                      controller.searchController.clear();
                      controller.searchQuery.value = '';
                      controller.displayedItemCount.value = controller.pageSize;
                    },
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterBadge(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 12, color: Color(0xFF92400E)),
          ),
        ],
      ),
    );
  }

  // ─── Observations List ────────────────────────────────────────
  Widget _buildObservationsList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return _buildShimmerLoading();
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.allObservations.isEmpty) {
        return _buildErrorState();
      }

      final pagedList = controller.pagedObservations;
      final totalFiltered = controller.totalFilteredCount;

      if (totalFiltered == 0) {
        return _buildEmptyState();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Counter header
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "Showing ${pagedList.length} of $totalFiltered observations",
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (controller.hasMoreItems)
                  Text(
                    "Scroll down for more",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFEA580C).withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: pagedList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = pagedList[index];
              return _buildObservationCard(item);
            },
          ),

          // Loading more indicator at bottom
          if (controller.isLoadingMore.value) ...[
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFEA580C),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Loading more observations...",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (!controller.hasMoreItems && totalFiltered > 5) ...[
            const SizedBox(height: 18),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 6),
                    Text(
                      "All $totalFiltered observations loaded",
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
    });
  }

  // ─── Observation Card ─────────────────────────────────────────
  Widget _buildObservationCard(SafetyObservationItemModel item) {
    final statusStyle = _getStatusStyle(item.status);
    final formattedDate = _formatDate(item.createdAt ?? item.reportDate);

    final bool isReviewPending = item.isPendingReview;
    final bool canReview = item.viewer.canReview || isReviewPending;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Observation Number, Report, Date (Left) & Status Badge (Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Observation #${item.observationNo ?? item.id}",
                      style: const TextStyle(
                        fontFamily: "Inter",
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.reportNumber.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        "Report: ${item.reportNumber}",
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (formattedDate.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Status Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusStyle.bgColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusStyle.borderColor),
                ),
                child: Text(
                  statusStyle.label,
                  style: TextStyle(
                    color: statusStyle.textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Location banner if available
          if (item.locationCombined.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 14, color: Color(0xFF0284C7)),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      item.locationCombined,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

          // Metadata Chips Wrap (Contractor, Wing, Currently With, Risk, Category)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (item.contractorName.isNotEmpty)
                _buildInfoChip(
                  icon: Icons.person_outline_rounded,
                  label: "Contractor: ${item.contractorName}",
                  color: const Color(0xFF0284C7),
                )
              else
                _buildInfoChip(
                  icon: Icons.business_outlined,
                  label: "Internal",
                  color: const Color(0xFF64748B),
                ),
              if (item.wing.isNotEmpty && item.wing != "Not Available")
                _buildInfoChip(
                  icon: Icons.apartment_outlined,
                  label: "Wing: ${item.wing}",
                ),
              if (item.currentlyWith.isNotEmpty)
                _buildInfoChip(
                  icon: Icons.account_circle_outlined,
                  label: "With: ${item.currentlyWith}",
                  color: const Color(0xFFD97706),
                ),
              if (item.unsafeActConditionCategory.isNotEmpty)
                _buildInfoChip(
                  icon: Icons.category_outlined,
                  label: item.unsafeActConditionCategory,
                  color: const Color(0xFF7C3AED),
                ),
              if (item.risk.isNotEmpty) _buildRiskChip(item.risk),
            ],
          ),

          // Description box if present
          if (item.unsafeActConditionDescription.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Text(
                item.unsafeActConditionDescription,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 10),

          // Actions Row (View details or Review Observation)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // View Icon Button
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  _showObservationDetailSheet(item);
                },
                child: Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Icon(
                    Icons.visibility_outlined,
                    color: Color(0xFF2563EB),
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Action button (Review Observation or View Details)
              if (canReview)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Get.to(() => const MakerViewObservation());
                  },
                  child: const Text(
                    "Review Observation",
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    foregroundColor: const Color(0xFF475569),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    _showObservationDetailSheet(item);
                  },
                  child: const Text(
                    "View Details",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Bottom Sheet for Observation Details ─────────────────────
  void _showObservationDetailSheet(SafetyObservationItemModel item) {
    final statusStyle = _getStatusStyle(item.status);
    final formattedDate = _formatDate(item.createdAt ?? item.reportDate);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Observation #${item.observationNo ?? item.id}",
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          "Report: ${item.reportNumber}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusStyle.bgColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusStyle.borderColor),
                    ),
                    child: Text(
                      statusStyle.label,
                      style: TextStyle(
                        color: statusStyle.textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(
                          "Project",
                          item.projectName.isNotEmpty
                              ? item.projectName
                              : "Project A"),
                      _buildDetailRow(
                          "Wing / Location",
                          item.locationCombined.isNotEmpty
                              ? item.locationCombined
                              : item.wing),
                      _buildDetailRow(
                          "Category",
                          item.unsafeActConditionCategory.isNotEmpty
                              ? item.unsafeActConditionCategory
                              : "Unsafe Act"),
                      _buildDetailRow("Risk Level",
                          item.risk.isNotEmpty ? item.risk : "Medium Risk"),
                      _buildDetailRow(
                          "Contractor",
                          item.contractorName.isNotEmpty
                              ? item.contractorName
                              : "Internal"),
                      _buildDetailRow(
                          "Currently With",
                          item.currentlyWith.isNotEmpty
                              ? item.currentlyWith
                              : "Safety Officer"),
                      _buildDetailRow("Created Date", formattedDate),
                      if (item.targetDate != null)
                        _buildDetailRow(
                            "Target Date", _formatDate(item.targetDate)),
                      const SizedBox(height: 12),
                      const Text(
                        "Hazard Description",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          item.unsafeActConditionDescription.isNotEmpty
                              ? item.unsafeActConditionDescription
                              : "No description provided.",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF475569),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEA580C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    "Close",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : "N/A",
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Chip Helpers ─────────────────────────────────────────────
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    Color color = const Color(0xFF2563EB),
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskChip(String risk) {
    Color bg = const Color(0xFFFEF3C7);
    Color fg = const Color(0xFFB45309);
    final r = risk.toLowerCase();
    if (r.contains('high') || r.contains('critical')) {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFFB91C1C);
    } else if (r.contains('low')) {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF15803D);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        risk,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  // ─── Status Style Helper ──────────────────────────────────────
  _StatusStyle _getStatusStyle(String rawStatus) {
    final s = rawStatus.toUpperCase();
    if (s.contains('RECTIFICATION') || s.contains('MAKER')) {
      return _StatusStyle(
        label: "Pending Rectification",
        bgColor: const Color(0xFFFEF9C3), // Light Yellow
        borderColor: const Color(0xFFFEF08A),
        textColor: const Color(0xFF854D0E),
      );
    } else if (s.contains('REVIEW') || s.contains('CHECKER')) {
      return _StatusStyle(
        label: "Pending For Review",
        bgColor: const Color(0xFFFFEDD5), // Light Orange/Peach
        borderColor: const Color(0xFFFED7AA),
        textColor: const Color(0xFFC2410C),
      );
    } else if (s.contains('APPROVED') || s.contains('CLOSED')) {
      return _StatusStyle(
        label: "Approved / Closed",
        bgColor: const Color(0xFFDCFCE7),
        borderColor: const Color(0xFFBBF7D0),
        textColor: const Color(0xFF15803D),
      );
    }
    return _StatusStyle(
      label: rawStatus.replaceAll('_', ' '),
      bgColor: const Color(0xFFF1F5F9),
      borderColor: const Color(0xFFE2E8F0),
      textColor: const Color(0xFF475569),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      return DateFormat('dd/MM/yyyy, hh:mm a').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  // ─── Shimmer & Error States ───────────────────────────────────
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        children: List.generate(
          4,
          (i) => Container(
            height: 120,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          children: [
            Container(
              height: 72,
              width: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFEA580C).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 36,
                color: Color(0xFFEA580C),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "No Observations Found",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "No safety observations match the selected filter or search query.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFEA580C),
                side: const BorderSide(color: Color(0xFFEA580C)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => controller.clearAllFilters(),
              child: const Text("Reset Filters"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        child: Column(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded,
                  size: 32, color: Colors.red.shade400),
            ),
            const SizedBox(height: 14),
            const Text(
              "Failed to Load Observations",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEA580C),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => controller.fetchObservations(),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text("Try Again"),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final String id;
  final String title;
  final int count;
  final IconData icon;
  final Color iconColor;
  final Color badgeColor;
  final Color badgeTextColor;

  _TabItem({
    required this.id,
    required this.title,
    required this.count,
    required this.icon,
    required this.iconColor,
    required this.badgeColor,
    required this.badgeTextColor,
  });
}

class _StatusStyle {
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  _StatusStyle({
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });
}
