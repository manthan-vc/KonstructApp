// ignore_for_file: file_names

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/src/explore/screen/NewHoto/hotoModuleModel.dart';
import 'package:konstruct/src/explore/screen/NewHoto/newHotoController.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import 'package:konstruct/widget/custom_text_t.dart';

class NewHoto extends StatefulWidget {
  final String? url;
  const NewHoto({
    super.key,
    this.url,
  });

  @override
  State<NewHoto> createState() => _NewHotoState();
}

class _NewHotoState extends State<NewHoto> {
  late NewHotoController controller;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<NewHotoController>()) {
      controller = Get.find<NewHotoController>();
    } else {
      controller = Get.put(NewHotoController());
    }

    _scrollController.addListener(_onScroll);
    controller.initHotoChecklists(url: widget.url);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      if (maxScroll - currentScroll <= 250) {
        controller.loadNextPage();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: const CustomAppBar(
        title: "Checklists",
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.refreshHotoChecklists(),
          color: ColorConstant.primary,
          child: Column(
            children: [
              _buildSearchBar(),
              _buildFilterDropdowns(),
              _buildStatsBar(),
              Expanded(
                child: Obx(() {
                  // Shimmer loading while initial page is loading
                  if (controller.isHotoLoading.value) {
                    return _buildShimmerLoading();
                  }

                  final checklists = controller.filteredChecklists;
                  if (checklists.isEmpty) {
                    return _buildEmptyState();
                  }

                  final hasMore = controller.hasNextPage.value;

                  return ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: checklists.length + (hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == checklists.length) {
                        return _buildLoadingMoreIndicator();
                      }
                      return _buildChecklistCard(checklists[index]);
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Search Bar ────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD1D5DB)),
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
        onChanged: controller.updateHotoSearchQuery,
        decoration: InputDecoration(
          hintText: "Search checklist name, group, type...",
          hintStyle: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade500,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF64748B),
            size: 20,
          ),
          suffixIcon: Obx(() {
            if (controller.hotoSearchQuery.value.isNotEmpty) {
              return IconButton(
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: () {
                  _searchController.clear();
                  controller.clearSearchQuery();
                },
              );
            }
            return const SizedBox.shrink();
          }),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  // ─── Filter Dropdowns (Category + Frequency) ───────────────────────────────

  Widget _buildFilterDropdowns() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDropdownLabel("Category"),
                const SizedBox(height: 5),
                _buildCategoryDropdown(),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDropdownLabel("Frequency"),
                const SizedBox(height: 5),
                _buildFrequencyDropdown(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }

  Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD1D5DB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(child: child),
    );
  }

  Widget _buildCategoryDropdown() {
    return Obx(() {
      final categories = controller.hotoGenericGroups;
      final selectedId = controller.selectedHotoGroupId.value;

      return _buildDropdownContainer(
        child: DropdownButton<int?>(
          value: selectedId,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF374151),
            size: 20,
          ),
          hint: const Text(
            "Select Checklist Category",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w400,
            ),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text(
                "Select Checklist Category",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
            ...categories.map((c) {
              return DropdownMenuItem<int?>(
                value: c.id,
                child: Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }),
          ],
          onChanged: controller.setHotoCategory,
        ),
      );
    });
  }

  Widget _buildFrequencyDropdown() {
    return Obx(() {
      final selectedFreq = controller.selectedHotoFrequency.value;

      return _buildDropdownContainer(
        child: DropdownButton<String?>(
          value: selectedFreq,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF374151),
            size: 20,
          ),
          hint: const Text(
            "Select Frequency",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w400,
            ),
          ),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text(
                "Select Frequency",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
            ...NewHotoController.frequencyOptions.map((f) {
              return DropdownMenuItem<String?>(
                value: f,
                child: Text(
                  f,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1F2937),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }),
          ],
          onChanged: controller.setHotoFrequency,
        ),
      );
    });
  }

  // ─── Summary / Stats Bar with Pagination ───────────────────────────────────

  Widget _buildStatsBar() {
    return Obx(() {
      final total = controller.totalEntries.value > 0
          ? controller.totalEntries.value
          : controller.filteredChecklists.length;
      final currentLoaded = controller.filteredChecklists.length;
      final totalOverdue = controller.totalOverdueCount;
      final page = controller.currentPage.value;
      final pages = controller.totalPages.value;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            TText(
              pages > 1
                  ? "Showing $currentLoaded of $total (Page $page of $pages)"
                  : "Showing $currentLoaded of $total checklists",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const Spacer(),
            if (totalOverdue > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  "$totalOverdue Overdue",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  // ─── Checklist Card ────────────────────────────────────────────────────────

  Widget _buildChecklistCard(HotoChecklist item) {
    final questionsCount = item.totalQuestionsCount;
    final overdueCount = item.disabledSummary?.overdue ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showQuestionsBottomSheet(item),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Name & Status Badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(item),
                  ],
                ),
                const SizedBox(height: 8),

                // Group & frequency tags
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (item.groupName.isNotEmpty)
                      _buildInfoTag(
                        icon: Icons.folder_outlined,
                        label: item.groupName,
                        bgColor: const Color(0xFFEFF6FF),
                        textColor: const Color(0xFF1D4ED8),
                      ),
                    if (item.frequency.isNotEmpty)
                      _buildInfoTag(
                        icon: Icons.repeat_rounded,
                        label: item.frequency.toUpperCase(),
                        bgColor: const Color(0xFFF1F5F9),
                        textColor: const Color(0xFF475569),
                      ),
                    if (item.location.isNotEmpty)
                      _buildInfoTag(
                        icon: Icons.location_on_outlined,
                        label: item.location,
                        bgColor: const Color(0xFFF8FAFC),
                        textColor: const Color(0xFF334155),
                      ),
                    if (item.assetName.isNotEmpty &&
                        item.assetName != item.groupName)
                      _buildInfoTag(
                        icon: Icons.precision_manufacturing_outlined,
                        label: item.assetName,
                        bgColor: const Color(0xFFF0FDF4),
                        textColor: const Color(0xFF15803D),
                      ),
                    if (item.ctype.isNotEmpty &&
                        item.ctype != item.groupName &&
                        item.ctype != 'routine')
                      _buildInfoTag(
                        icon: Icons.category_outlined,
                        label: item.ctype,
                        bgColor: const Color(0xFFFAF5FF),
                        textColor: const Color(0xFF7E22CE),
                      ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // Bottom row: Supervisors, Questions count, and Overdue
                Row(
                  children: [
                    if (item.supervisors.isNotEmpty)
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.supervisors.join(", "),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const Spacer(),

                    // Questions pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 12,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "$questionsCount Questions",
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (overdueCount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Text(
                          "$overdueCount Overdue",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Color(0xFF94A3B8),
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

  Widget _buildStatusBadge(HotoChecklist item) {
    final status = item.status.trim().toLowerCase();
    Color bgColor;
    Color borderColor;
    Color dotColor;
    Color textColor;
    String label;

    if (status == 'pending') {
      bgColor = const Color(0xFFFEF3C7);
      borderColor = const Color(0xFFFDE68A);
      dotColor = const Color(0xFFF59E0B);
      textColor = const Color(0xFFB45309);
      label = "Pending";
    } else if (status == 'overdue') {
      bgColor = const Color(0xFFFEF2F2);
      borderColor = const Color(0xFFFECACA);
      dotColor = const Color(0xFFEF4444);
      textColor = const Color(0xFFDC2626);
      label = "Overdue";
    } else if (status == 'complete' || status == 'completed') {
      bgColor = const Color(0xFFECFDF5);
      borderColor = const Color(0xFFA7F3D0);
      dotColor = const Color(0xFF10B981);
      textColor = const Color(0xFF047857);
      label = "Completed";
    } else if (item.active) {
      bgColor = const Color(0xFFECFDF5);
      borderColor = const Color(0xFFA7F3D0);
      dotColor = const Color(0xFF10B981);
      textColor = const Color(0xFF047857);
      label = "Active";
    } else {
      bgColor = const Color(0xFFF1F5F9);
      borderColor = const Color(0xFFCBD5E1);
      dotColor = const Color(0xFF94A3B8);
      textColor = const Color(0xFF64748B);
      label = status.isNotEmpty
          ? status[0].toUpperCase() + status.substring(1)
          : "Inactive";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTag({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Questions Bottom Sheet ────────────────────────────────────────────────

  void _showQuestionsBottomSheet(HotoChecklist checklist) {
    final allQuestions = checklist.allQuestions;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Sheet Header Handle
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),

              // Title Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            checklist.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${allQuestions.length} Inspection Questions",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 16, color: Color(0xFFE2E8F0)),

              // Questions List
              Expanded(
                child: allQuestions.isEmpty
                    ? const Center(
                        child: Text(
                          "No questions available in this checklist",
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: allQuestions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, idx) {
                          final q = allQuestions[idx];
                          return _buildQuestionItem(idx + 1, q);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestionItem(int index, HotoQuestion q) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorConstant.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  "$index",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ColorConstant.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  q.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              if (q.questionMandatory)
                const Text(
                  "* Required",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
            ],
          ),

          // Options or field details
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (q.option1.isNotEmpty) _buildOptionChip(q.option1),
              if (q.option2.isNotEmpty) _buildOptionChip(q.option2),
              if (q.option3.isNotEmpty) _buildOptionChip(q.option3),
              if (q.option4.isNotEmpty) _buildOptionChip(q.option4),
              if (q.fieldType.isNotEmpty)
                _buildOptionChip("Type: ${q.fieldType}", isDetail: true),
              if (q.unitLabel.isNotEmpty)
                _buildOptionChip("Unit: ${q.unitLabel}", isDetail: true),
              if (q.minValue.isNotEmpty && q.maxValue.isNotEmpty)
                _buildOptionChip(
                  "Range: ${q.minValue} - ${q.maxValue}",
                  isDetail: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOptionChip(String text, {bool isDetail = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDetail ? const Color(0xFFF1F5F9) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isDetail ? const Color(0xFFCBD5E1) : const Color(0xFF94A3B8),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: isDetail ? FontWeight.w500 : FontWeight.w600,
          color: isDetail ? const Color(0xFF475569) : const Color(0xFF0F172A),
        ),
      ),
    );
  }

  // ─── Shimmer Loading State ─────────────────────────────────────────────────

  Widget _buildShimmerLoading() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => _buildShimmerCard(),
    );
  }

  Widget _buildShimmerCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Shimmer.fromColors(
        baseColor: const Color(0xFFE2E8F0),
        highlightColor: const Color(0xFFF8FAFC),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 56,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 90,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 60,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 110,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 80,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Pagination Loading More Indicator ─────────────────────────────────────

  Widget _buildLoadingMoreIndicator() {
    return Obx(() {
      if (!controller.isHotoLoadingMore.value) {
        return const SizedBox(height: 16);
      }
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor:
                    AlwaysStoppedAnimation<Color>(ColorConstant.primary),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Loading more checklists...",
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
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
                Icons.playlist_remove_rounded,
                size: 44,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "No Checklists Found",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Try searching for another keyword or change your filters.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => controller.refreshHotoChecklists(),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text("Reload"),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstant.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
