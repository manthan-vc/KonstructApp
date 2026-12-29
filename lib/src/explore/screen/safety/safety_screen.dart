// safety_screen.dart  (only the changed parts sho
// wn — replace your existing file)

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/constant/function_constant.dart';
import 'package:konstruct/src/explore/screen/safety/create/create_safety_screen.dart';
import 'package:konstruct/src/explore/screen/safety/safety_controller.dart';
import 'package:konstruct/src/explore/screen/safety/safety_filter_bottom_sheet.dart';
import 'package:konstruct/src/explore/screen/safety/safety_filter_model.dart';
import 'package:konstruct/src/explore/screen/safety/safety_question_completed_screen.dart';
import 'package:konstruct/src/explore/screen/safety/safety_question_history_screen.dart';
import 'package:konstruct/widget/custom_app_bar.dart';
import '../../../../widget/custom_text_t.dart';
import 'safety_model.dart';
import 'safety_question_screen.dart';

class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});

  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen>
    with SingleTickerProviderStateMixin {
  final SafetyController controller = Get.put(SafetyController());

  // ── Filter state (completed tab only) ──────────────────────
  SafetyFilterModel _completedFilter = SafetyFilterModel();

  @override
  void initState() {
    super.initState();
    controller.fetchSafetyList();
  }

  // ─── Raw list getters ──────────────────────────────────────
  List<SafetyModel> _getInProgressList() {
    final role = controller.role.value;
    final list = controller.safetyList.where((item) {
      final status = (item.status ?? "").toLowerCase();
      return status == "pending" ||
          status == "in_progress" ||
          status == "in progress";
    }).toList();
    list.sort((a, b) {
      final aFirstReview = a.reviewState?.isFirstReview == true;
      final bFirstReview = b.reviewState?.isFirstReview == true;

      // First-review items always on top
      if (aFirstReview && !bFirstReview) return -1;
      if (!aFirstReview && bFirstReview) return 1;

      // Within same group, newest first
      final aDate = DateTime.tryParse(a.createdAt ?? '');
      final bDate = DateTime.tryParse(b.createdAt ?? '');

      if (aDate == null || bDate == null) return 0;
      return bDate.compareTo(aDate);
    });
    return list;
  }

  List<SafetyModel> _getRawCompletedList() {
    return controller.safetyList.where((item) {
      final status = (item.status ?? "").toLowerCase();
      return status == "completed" || status == "closed_rejected";
    }).toList();
  }

  // ─── Filtered completed list ───────────────────────────────
  List<SafetyModel> _getFilteredCompletedList() {
    final raw = _getRawCompletedList();
    final f = _completedFilter;

    if (!f.hasActiveFilters) return raw;

    return raw.where((item) {
      // ── Date filter ──────────────────────────────────────
      if (f.fromDate != null || f.toDate != null) {
        DateTime? itemDate;
        try {
          if (item.createdAt != null) {
            itemDate = DateTime.parse(item.createdAt!).toLocal();
          }
        } catch (_) {}

        if (itemDate == null) return false;

        final itemDateOnly = DateTime(
          itemDate.year,
          itemDate.month,
          itemDate.day,
        );

        if (f.fromDate != null) {
          final from = DateTime(
            f.fromDate!.year,
            f.fromDate!.month,
            f.fromDate!.day,
          );
          if (itemDateOnly.isBefore(from)) return false;
        }

        if (f.toDate != null) {
          final to = DateTime(f.toDate!.year, f.toDate!.month, f.toDate!.day);
          if (itemDateOnly.isAfter(to)) return false;
        }
      }

      // ── Status filter ────────────────────────────────────
      if (f.status != null && f.status!.isNotEmpty) {
        final itemStatus = (item.status ?? "").toLowerCase();
        if (itemStatus != f.status!.toLowerCase()) return false;
      }

      // ── Contractor filter ────────────────────────────────
      if (f.contractorName != null && f.contractorName!.isNotEmpty) {
        if (item.displayContractor.toLowerCase() !=
            f.contractorName!.toLowerCase()) return false;
      }

      // ── Template filter ──────────────────────────────────
      if (f.templateTitle != null && f.templateTitle!.isNotEmpty) {
        if ((item.templateTitle ?? "").toLowerCase() !=
            f.templateTitle!.toLowerCase()) return false;
      }

      return true;
    }).toList();
  }

  // ─── Open filter sheet ─────────────────────────────────────
  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => SafetyFilterBottomSheet(
          currentFilter: _completedFilter,
          allCompletedList: _getRawCompletedList(),
          onApply: (newFilter) {
            setState(() {
              _completedFilter = newFilter;
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xffF6F7FB),
        appBar: const CustomAppBar(title: "Safety Checklists"),
        body: Column(
          children: [
            Container(
              color: Colors.white,
              child: const TabBar(
                labelColor: Color(0xff3D5AFE),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xff3D5AFE),
                indicatorWeight: 3,
                tabs: [
                  Tab(text: "In Progress"),
                  Tab(text: "Completed"),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isSafetyLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                final inProgressList = _getInProgressList();
                final completedList = _getFilteredCompletedList();

                return TabBarView(
                  children: [
                    // ── Tab 1: In Progress (no filter) ──────────
                    _buildChecklistView(
                      context,
                      inProgressList,
                      emptyText: "No In Progress Checklist",
                    ),

                    // ── Tab 2: Completed (with filter) ──────────
                    _buildCompletedView(context, completedList),
                  ],
                );
              }),
            ),
          ],
        ),
        floatingActionButton: Obx(() {
          final isMaker = controller.role.value.trim().toLowerCase() == "maker";
          if (!isMaker) return const SizedBox.shrink();

          return FloatingActionButton(
            shape: const CircleBorder(),
            backgroundColor: ColorConstant.primary,
            onPressed: () async {
              await Get.to(() => CreateSafetyScreen());
              controller.fetchSafetyList();
            },
            child: Icon(Icons.add, color: ColorConstant.white),
          );
        }),
      ),
    );
  }

  // ─── Completed tab view (with filter bar) ─────────────────
  Widget _buildCompletedView(BuildContext context, List<SafetyModel> list) {
    return Column(
      children: [
        // ── Filter bar ─────────────────────────────────────
        _CompletedFilterBar(
          activeFilter: _completedFilter,
          onFilterTap: _openFilterSheet,
          onClearFilter: () {
            setState(() {
              _completedFilter = SafetyFilterModel();
            });
          },
        ),

        // ── List ───────────────────────────────────────────
        Expanded(
          child: _buildChecklistView(
            context,
            list,
            emptyText: _completedFilter.hasActiveFilters
                ? "No results for applied filters"
                : "No Completed Checklist",
            emptyIcon: _completedFilter.hasActiveFilters
                ? Icons.search_off_rounded
                : Icons.assignment_turned_in_outlined,
          ),
        ),
      ],
    );
  }

  // ─── Generic list view ─────────────────────────────────────
  Widget _buildChecklistView(
    BuildContext context,
    List<SafetyModel> list, {
    required String emptyText,
    IconData emptyIcon = Icons.assignment_turned_in_outlined,
  }) {
    final theme = Theme.of(context);

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 164, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            TText(
              emptyText,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => await controller.fetchSafetyList(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final checkList = list[index];
          return _SafetyChecklistCard(
            checkList: checkList,
            role: controller.role.value,
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Filter Bar Widget (shown above completed list)
// ─────────────────────────────────────────────────────────────
class _CompletedFilterBar extends StatelessWidget {
  final SafetyFilterModel activeFilter;
  final VoidCallback onFilterTap;
  final VoidCallback onClearFilter;

  const _CompletedFilterBar({
    required this.activeFilter,
    required this.onFilterTap,
    required this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasFilter = activeFilter.hasActiveFilters;
    final _dateFormat = DateFormat("dd MMM yy");

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          // ── Filter button ──────────────────────────────
          GestureDetector(
            onTap: onFilterTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: hasFilter
                    ? const Color(0xff3D5AFE)
                    : const Color(0xffF0F2FF),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: hasFilter
                      ? const Color(0xff3D5AFE)
                      : const Color(0xffC5CAE9),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: hasFilter ? Colors.white : const Color(0xff3D5AFE),
                  ),
                  const SizedBox(width: 6),
                  TText(
                    "Filter",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: hasFilter ? Colors.white : const Color(0xff3D5AFE),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ── Active filter chips ────────────────────────
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (activeFilter.fromDate != null ||
                      activeFilter.toDate != null)
                    _ActiveChip(
                      label: [
                        if (activeFilter.fromDate != null)
                          _dateFormat.format(activeFilter.fromDate!),
                        if (activeFilter.toDate != null)
                          _dateFormat.format(activeFilter.toDate!),
                      ].join(" → "),
                      icon: Icons.date_range_rounded,
                    ),
                  if (activeFilter.status != null &&
                      activeFilter.status!.isNotEmpty)
                    _ActiveChip(
                      label: activeFilter.status!.toLowerCase() ==
                              "closed_rejected"
                          ? "Rejected"
                          : activeFilter.status!.toLowerCase() == "completed"
                              ? "Approved"
                              : activeFilter.status!
                                  .split("_")
                                  .map(
                                    (w) => w.isEmpty
                                        ? ""
                                        : "${w[0].toUpperCase()}${w.substring(1).toLowerCase()}",
                                  )
                                  .join(" "),
                      icon: Icons.flag_outlined,
                    ),
                  if (activeFilter.contractorName != null &&
                      activeFilter.contractorName!.isNotEmpty)
                    _ActiveChip(
                      label: activeFilter.contractorName!,
                      icon: Icons.business_outlined,
                    ),
                  if (activeFilter.templateTitle != null &&
                      activeFilter.templateTitle!.isNotEmpty)
                    _ActiveChip(
                      label: activeFilter.templateTitle!,
                      icon: Icons.description_outlined,
                    ),
                ],
              ),
            ),
          ),

          // ── Clear all ──────────────────────────────────
          if (hasFilter) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onClearFilter,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xffFFEEEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: Color(0xffE63946),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _ActiveChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xffEEF3FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xff3D5AFE).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xff3D5AFE)),
          const SizedBox(width: 5),
          TText(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xff3D5AFE),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyChecklistCard extends StatelessWidget {
  final SafetyModel checkList;
  final String role;

  const _SafetyChecklistCard({required this.checkList, required this.role});

  Color _getStatusColor(SafetyModel? safety, String role) {
    final status = safety?.status ?? "";
    var apiRole = safety?.currentAssigneeRole ?? "";
    final isFirstReview = safety?.reviewState?.isFirstReview ?? false;
    switch ((status).toLowerCase()) {
      case "completed":
      case "approved":
        return const Color(0xff1F8A70);
      case "in_progress" when isFirstReview == true:
        return const Color(0xffe4a306);
      case "in_progress" when apiRole == role:
        return const Color(0xffac6aea);
      case "in_progress" when apiRole != role:
        return const Color(0xffF4A261);
      case "closed_rejected":
        return const Color(0xffE63946);
      default:
        return const Color(0xff5C6BC0);
    }
  }

  String _getStatus(SafetyModel? safety, String role) {
    final status = safety?.status ?? "";
    var apiRole = safety?.currentAssigneeRole ?? "";
    final isFirstReview = safety?.reviewState?.isFirstReview ?? false;
    switch ((status).toLowerCase()) {
      case "completed":
        return "Approved";
      case "in_progress" when isFirstReview == true:
        return role.toLowerCase() == "maker"
            ? "In Review"
            : "Pending for Review";
      case "in_progress" when apiRole == role:
        return "Review Rectification";
      case "in_progress" when apiRole != role:
        return "Rectifying"; //Rectifying
      case "closed_rejected":
        return "Rejected";
      default:
        return status;
    }
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2.0),
          child: Icon(icon, size: 13, color: const Color(0xff3D5AFE)),
        ),
        const SizedBox(width: 6),
        TText(
          "$label: ",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
        Expanded(
          child: TText(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xff1E2432),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(checkList, role);
    final isCompletedOrRejected =
        (checkList.status ?? "").toLowerCase() == "completed" ||
            (checkList.status ?? "").toLowerCase() == "closed_rejected";

    final showSubtitle = (checkList.templateTitle ?? "").isNotEmpty &&
        (checkList.templateTitle?.trim().toLowerCase() !=
            checkList.name?.trim().toLowerCase());

    final contractor = checkList.displayContractor;
    final reportNo = checkList.displayInspectionReportNo;
    final filledBy = checkList.displayFilledBy;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top Header Row (Logo, Name & Status) ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: const Color(0xffEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xff3D5AFE),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TText(
                      checkList.name ?? "Untitled Checklist",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: const Color(0xff1E2432),
                      ),
                    ),
                    if (showSubtitle) ...[
                      const SizedBox(height: 2),
                      TText(
                        checkList.templateTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TText(
                  _getStatus(checkList, role),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),

          // ── Additional Info Block (Report No, Contractor, Filled By) ──
          if (reportNo.isNotEmpty || contractor.isNotEmpty
              // || filledBy.isNotEmpty
              ) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xffF8F9FD),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (reportNo.isNotEmpty)
                    _buildInfoRow(
                      icon: Icons.tag_rounded,
                      label: "Report No",
                      value: reportNo,
                    ),
                  if (contractor.isNotEmpty) ...[
                    if (reportNo.isNotEmpty) const SizedBox(height: 5),
                    _buildInfoRow(
                      icon: Icons.business_outlined,
                      label: "Contractor",
                      value: contractor,
                    ),
                  ],
                  // if (filledBy.isNotEmpty) ...[
                  //   if (reportNo.isNotEmpty || contractor.isNotEmpty)
                  //     const SizedBox(height: 5),
                  //   _buildInfoRow(
                  //     icon: Icons.person_outline_rounded,
                  //     label: "Filled By",
                  //     value: filledBy,
                  //   ),
                  // ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // ── Middle Meta Info Row (Items Count & Date) ──
          Row(
            children: [
              if (checkList.effectiveEquipmentCount >= 1) ...[
                Icon(
                  Icons.format_list_bulleted_rounded,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                TText(
                  "${checkList.effectiveEquipmentCount} ${checkList.effectiveEquipmentCount == 1 ? 'Equipment' : 'Equipments'}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const Spacer(),
              Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 4),
              TText(
                FunctionConstant.formatDateTime(checkList.createdAt),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),

          // ── Action Buttons ──
          const SizedBox(height: 10),
          if (isCompletedOrRejected)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Get.to(
                          () => SafetyQuestionCompletedScreen(
                            id: checkList.id.toString(),
                          ),
                        );
                        if (Get.isRegistered<SafetyController>()) {
                          Get.find<SafetyController>().fetchSafetyList();
                        }
                      },
                      icon: const Icon(Icons.remove_red_eye_outlined, size: 14),
                      label: const TText(
                        "View",
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final controller = Get.find<SafetyController>();
                        controller.downloadSafetyReport(
                          checklistId: checkList.id.toString(),
                        );
                      },
                      icon: const Icon(Icons.download, size: 14),
                      label: const TText(
                        "Download",
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              height: 32,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await Get.to(
                    () => SafetyQuestionScreen(
                      checkListID: checkList.id.toString(),
                    ),
                  );
                  if (Get.isRegistered<SafetyController>()) {
                    Get.find<SafetyController>().fetchSafetyList();
                  }
                },
                icon: const Icon(Icons.remove_red_eye_outlined, size: 14),
                label: const Text("View", style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
