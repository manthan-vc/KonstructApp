// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'package:konstruct/src/explore/screen/Ncr/NcrDetails/ncrDetails.dart';
import 'NewNcr/newNcr.dart';
import 'ncrController.dart';

class Ncr extends StatefulWidget {
  const Ncr({super.key});

  @override
  State<Ncr> createState() => _NcrState();
}

class _NcrState extends State<Ncr> {
  final NcrController controller = Get.put(NcrController());
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller.fetchNcrList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Industrial Status Color System
  Color _getStatusBgColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('resubmission') ||
        s.contains('resubmit') ||
        s.contains('reject')) {
      return const Color(0xFFFEF2F2); // Red 50
    }
    if (s.contains('maker_submitted') ||
        s.contains('submitted') ||
        s.contains('review') ||
        s.contains('checker')) {
      return const Color(0xFFF0F9FF); // Sky 50
    }
    if (s.contains('close') || s.contains('resolve') || s.contains('approve')) {
      return const Color(0xFFF0FDF4); // Green 50
    }
    return const Color(0xFFFFF7ED); // Orange 50 (Assigned to Maker / Open)
  }

  Color _getStatusBorderColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('resubmission') ||
        s.contains('resubmit') ||
        s.contains('reject')) {
      return const Color(0xFFFECACA); // Red 200
    }
    if (s.contains('maker_submitted') ||
        s.contains('submitted') ||
        s.contains('review') ||
        s.contains('checker')) {
      return const Color(0xFFBAE6FD); // Sky 200
    }
    if (s.contains('close') || s.contains('resolve') || s.contains('approve')) {
      return const Color(0xFFBBF7D0); // Green 200
    }
    return const Color(0xFFFED7AA); // Orange 200
  }

  Color _getStatusTextColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('resubmission') ||
        s.contains('resubmit') ||
        s.contains('reject')) {
      return const Color(0xFFB91C1C); // Red 700
    }
    if (s.contains('maker_submitted') ||
        s.contains('submitted') ||
        s.contains('review') ||
        s.contains('checker')) {
      return const Color(0xFF0369A1); // Sky 700
    }
    if (s.contains('close') || s.contains('resolve') || s.contains('approve')) {
      return const Color(0xFF15803D); // Green 700
    }
    return const Color(0xFFC2410C); // Orange 700
  }

  String _formatStatusLabel(String rawStatus) {
    final s = rawStatus.toLowerCase().trim();
    if (s == 'maker_submitted' ||
        s == 'submitted' ||
        s.contains('pending_checker') ||
        s.contains('review') ||
        s.contains('checker')) {
      return 'Awaiting Checker';
    }
    if (s == 'assigned_to_maker' ||
        s == 'open' ||
        s == 're-assigned' ||
        s.contains('pending_maker') ||
        s.contains('maker')) {
      return 'Pending Maker';
    }
    if (s == 'resubmission_required' || s.contains('resubmit')) {
      return 'Resubmission Required';
    }
    if (s == 'rejected') {
      return 'Rejected';
    }
    if (s.contains('close') || s.contains('approve')) {
      return 'Closed & Approved';
    }
    return rawStatus.replaceAll('_', ' ').capitalizeFirst ?? rawStatus;
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    try {
      final parsed = DateTime.parse(rawDate.trim()).toLocal();
      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;
      return "$day/$month/$year";
    } catch (_) {
      try {
        if (rawDate.contains('T')) {
          final datePart = rawDate.split('T')[0];
          final parts = datePart.split('-');
          if (parts.length == 3) {
            return "${parts[2]}/${parts[1]}/${parts[0]}";
          }
          return datePart;
        }
        if (rawDate.contains('-')) {
          final parts = rawDate.split('-');
          if (parts.length == 3 && parts[0].length == 4) {
            return "${parts[2]}/${parts[1]}/${parts[0]}";
          }
        }
      } catch (_) {}
    }
    return rawDate;
  }

  String _formatDateTime(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '—';
    try {
      final parsed = DateTime.parse(rawDate.trim()).toLocal();
      final day = parsed.day.toString().padLeft(2, '0');
      final month = parsed.month.toString().padLeft(2, '0');
      final year = parsed.year;

      final hourInt = parsed.hour;
      final minute = parsed.minute.toString().padLeft(2, '0');
      final period = hourInt >= 12 ? 'PM' : 'AM';
      final hour12 =
          hourInt == 0 ? 12 : (hourInt > 12 ? hourInt - 12 : hourInt);
      final hourStr = hour12.toString().padLeft(2, '0');

      return "$day/$month/$year, $hourStr:$minute $period";
    } catch (_) {
      return _formatDate(rawDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Clean slate background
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
                'Non-Conformance Reports',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              Obx(() => Text(
                    '${controller.filteredNcrList.length} of ${controller.totalCount} records',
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
              tooltip: "Refresh List",
              onPressed: () => controller.fetchNcrList(),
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
          // KPI Metric Header
          _buildKpiMetrics(),

          // Search & Filter Header
          _buildSearchAndFilters(),

          // List Content
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFF2563EB),
              onRefresh: () async => controller.fetchNcrList(),
              child: Obx(() {
                if (controller.isLoading.value && controller.ncrList.isEmpty) {
                  return _buildLoadingSkeleton();
                }

                final items = controller.filteredNcrList;

                if (items.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(
                      left: 16, right: 16, top: 12, bottom: 84),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _buildNcrCard(item);
                  },
                );
              }),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (controller.isMaker.value) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () async {
            await Get.to(() => const NewNcr());
            controller.fetchNcrList();
          },
          elevation: 3,
          backgroundColor: const Color(0xFF1D4ED8),
          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
          label: const Text(
            "New NCR",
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

  // ─── KPI Metrics Bar ──────────────────────────────────────────
  Widget _buildKpiMetrics() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Obx(() {
        return Row(
          children: [
            _buildKpiItem("TOTAL", controller.totalCount.toString(),
                const Color(0xFF0F172A), const Color(0xFFF1F5F9)),
            const SizedBox(width: 8),
            _buildKpiItem("PENDING", controller.openCount.toString(),
                const Color(0xFFC2410C), const Color(0xFFFFF7ED)),
            const SizedBox(width: 8),
            _buildKpiItem("REVIEW", controller.inReviewCount.toString(),
                const Color(0xFF0369A1), const Color(0xFFF0F9FF)),
            const SizedBox(width: 8),
            _buildKpiItem("CLOSED", controller.closedCount.toString(),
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
    final filterOptions = ['All', 'Open', 'In Review', 'Resubmit', 'Closed'];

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
                hintText: "Search NCR by number, project, location, title...",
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

  // ─── Industrial NCR Card ─────────────────────────────────────
  Widget _buildNcrCard(dynamic item) {
    final String idStr =
        (item['ncr_no'] != null && item['ncr_no'].toString().trim().isNotEmpty)
            ? item['ncr_no'].toString().trim()
            : (item['id'] != null
                ? "NCR-${item['id'].toString().padLeft(3, '0')}"
                : 'NCR');

    final String title = (item['non_conformity_related_to'] ??
            item['identification_of_non_conformance'] ??
            item['ref_no'] ??
            item['title'] ??
            'Non-conformance recorded')
        .toString()
        .trim();

    final String status =
        (item['status'] ?? item['state'] ?? 'Pending').toString().trim();
    final String project =
        (item['project_name'] ?? item['project'] ?? 'Project')
            .toString()
            .trim();
    final String tower =
        (item['tower_name'] ?? item['tower'] ?? '').toString().trim();
    final String location =
        (item['location_text'] ?? item['full_location'] ?? '')
            .toString()
            .trim();
    final String classification =
        (item['classification'] ?? item['severity'] ?? 'Major')
            .toString()
            .trim();
    final String currentRound =
        (item['current_round'] ?? '1').toString().trim();
    final String raisedDate = _formatDateTime(
        (item['created_at'] ?? item['raised_at'] ?? item['date'])?.toString());
    final String targetDate =
        _formatDate(item['target_date_of_compliance']?.toString());
    final String raisedBy =
        (item['raised_by_name'] ?? item['raised_by'] ?? '').toString().trim();

    final bool isMajor = classification.toLowerCase().contains('major');
    final int targetId = item['id'] is int
        ? item['id']
        : int.tryParse(item['id']?.toString() ?? '0') ?? 0;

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
            if (targetId > 0) {
              await Get.to(() => NcrDetails(ncrId: targetId));
              controller.fetchNcrList();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: NCR Code, Classification, Round, Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // NCR Number Code
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Text(
                        idStr,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Classification Tag (MAJOR / MINOR)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: isMajor
                            ? const Color(0xFFEF4444)
                            : const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        classification.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // Round Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "R$currentRound",
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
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
                  ],
                ),

                const SizedBox(height: 10),

                // Main Non-Conformance Title / Description
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 10),
                const Divider(
                    height: 1, color: Color(0xFFF1F5F9), thickness: 1),
                const SizedBox(height: 10),

                // Project & Tower Info
                Row(
                  children: [
                    const Icon(Icons.apartment_rounded,
                        size: 15, color: Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tower.isNotEmpty ? "$project  •  $tower" : project,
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

                if (location.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          size: 15, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          location,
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

                // Footer Metadata: Date, Target & Raised By
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(
                          raisedDate,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (raisedBy.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.person_outline_rounded,
                              size: 13, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 120),
                            child: Text(
                              raisedBy,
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
                if (targetDate != '—') ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.flag_outlined,
                          size: 13, color: Color(0xFFD97706)),
                      const SizedBox(width: 4),
                      Text(
                        "Target: $targetDate",
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFD97706),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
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
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, __) => Container(
        height: 130,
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
                    width: 70, height: 20, color: const Color(0xFFF1F5F9)),
                const SizedBox(width: 8),
                Container(
                    width: 50, height: 20, color: const Color(0xFFF1F5F9)),
                const Spacer(),
                Container(
                    width: 90, height: 20, color: const Color(0xFFF1F5F9)),
              ],
            ),
            const SizedBox(height: 14),
            Container(
                width: double.infinity,
                height: 16,
                color: const Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Container(width: 200, height: 14, color: const Color(0xFFF1F5F9)),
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
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 40,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              "No NCR records found",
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
                  ? "Try adjusting your search terms or filter."
                  : "No Non-Conformance Reports have been recorded yet.",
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
}
