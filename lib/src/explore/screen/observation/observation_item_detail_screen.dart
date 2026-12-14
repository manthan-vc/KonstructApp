// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:konstruct/constant/color_constant.dart';
import 'package:konstruct/widget/mark_image_screen.dart';
import '../../../../widget/custom_text_t.dart';
import 'observation_item_detail_controller.dart';
import 'observation_item_model.dart';

class ObservationItemDetailScreen extends StatelessWidget {
  final int itemId;
  const ObservationItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ObservationItemDetailController(itemId: itemId),
      tag: 'observation_detail_$itemId',
    );
    final padding = MediaQuery.of(context).size.width * 0.04;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: ColorConstant.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Obx(() {
          final detail = controller.observationDetail.value;
          final titleText = detail?.observationName.isNotEmpty == true
              ? detail!.observationName
              : 'Observation #$itemId';
          return TText(
            titleText,
            style: const TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
          );
        }),
        actions: [
          Obx(() {
            final isPreviewing = controller.isPreviewingReport.value;
            final isDownloading = controller.isDownloadingReport.value;

            return IconButton(
              onPressed: (isPreviewing || isDownloading)
                  ? null
                  : () => controller.previewPdf(),
              icon: isPreviewing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.remove_red_eye_outlined,
                      color: Colors.white),
              tooltip: 'Preview PDF',
            );
          }),
          Obx(() {
            final isPreviewing = controller.isPreviewingReport.value;
            final isDownloading = controller.isDownloadingReport.value;

            return IconButton(
              onPressed: (isPreviewing || isDownloading)
                  ? null
                  : () => controller.downloadReport(),
              icon: isDownloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded, color: Colors.white),
              tooltip: 'Download Report',
            );
          }),
          Obx(() {
            final detail = controller.observationDetail.value;
            final statusStr = detail?.overallStatus ??
                controller.observationItem.value?.status ??
                '';
            if (statusStr.isEmpty) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(right: 12, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Color(int.parse(controller.getStatusColor(statusStr))),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TText(
                statusStr.capitalize ?? statusStr,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(padding * 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 60, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  TText(
                    controller.errorMessage.value,
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.fetchObservationDetail(),
                    icon: const Icon(Icons.refresh),
                    label: const TText('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstant.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final items = controller.observationItems;
        final header = controller.observationHeader.value ??
            (items.isNotEmpty ? items.first.observationHeader : null);

        if (items.isEmpty && header == null) {
          return const Center(child: TText('Observation item not found.'));
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchObservationDetail(),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top PDF Actions (Preview & Download) ───────────────────
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      // Preview PDF Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (controller.isPreviewingReport.value ||
                                  controller.isDownloadingReport.value)
                              ? null
                              : () => controller.previewPdf(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1D4ED8),
                            disabledBackgroundColor: Colors.grey.shade100,
                            elevation: 1,
                            side: const BorderSide(
                                color: Color(0xFF1D4ED8), width: 1.5),
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: controller.isPreviewingReport.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                )
                              : const Icon(Icons.remove_red_eye_outlined,
                                  size: 19, color: Color(0xFF1D4ED8)),
                          label: Text(
                            controller.isPreviewingReport.value
                                ? "Loading..."
                                : "Preview PDF",
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Download Report Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (controller.isPreviewingReport.value ||
                                  controller.isDownloadingReport.value)
                              ? null
                              : () => controller.downloadReport(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFF93C5FD),
                            elevation: 1.5,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: controller.isDownloadingReport.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded,
                                  size: 19, color: Colors.white),
                          label: Text(
                            controller.isDownloadingReport.value
                                ? "Downloading..."
                                : "Download PDF",
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Checklist Information Header Card ─────────────────────
                if (header != null)
                  _sectionCard(
                    icon: Icons.assignment_outlined,
                    title: 'Checklist Information',
                    badge: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: ColorConstant.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "${items.length} ${items.length == 1 ? 'Item' : 'Items'}",
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ColorConstant.primary,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _detailRow('Checklist', header.checklistName),
                        _detailRow('Project', header.projectName ?? 'N/A'),
                        if (header.phaseName != null)
                          _detailRow('Phase', header.phaseName!),
                        if (header.stageName != null)
                          _detailRow('Stage', header.stageName!),
                        _detailRow('Category', header.categoryName ?? 'N/A'),
                        if (header.subCategoryName != null)
                          _detailRow('Sub-Category', header.subCategoryName!),
                        _detailRow('Tower', header.towerName ?? 'N/A'),
                        _detailRow('Floor', header.floorName ?? 'N/A'),
                        if (header.customLocation != null &&
                            header.customLocation!.isNotEmpty)
                          _detailRow('Custom Location', header.customLocation!),
                        _detailRow('Created By',
                            '${header.createdByName ?? 'N/A'} (${header.createdByRoleName ?? '-'})'),
                        _detailRow('Created At',
                            controller.formatDateTime(header.createdAt)),
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // ── Observation Items Section Title & Filter Tabs ──────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.format_list_bulleted_rounded,
                            size: 20, color: Color(0xFF0F172A)),
                        const SizedBox(width: 8),
                        Text(
                          "Observation Items (${items.length})",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Item tabs switcher (if more than 1 item)
                if (items.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterTab(
                          label: "All Items (${items.length})",
                          isSelected: controller.selectedItemIndex.value == -1,
                          onTap: () => controller.selectItem(-1),
                        ),
                        ...items.asMap().entries.map((e) {
                          final idx = e.key;
                          final itm = e.value;
                          final isSelected =
                              controller.selectedItemIndex.value == idx;
                          final label =
                              "Item #${idx + 1}${itm.gapTypeName != null ? ' - ${itm.gapTypeName}' : ''}";
                          return _buildFilterTab(
                            label: label,
                            isSelected: isSelected,
                            onTap: () => controller.selectItem(idx),
                          );
                        }),
                      ],
                    ),
                  ),

                if (items.length > 1) const SizedBox(height: 12),

                // ── Render Items ──────────────────────────────────────────
                if (controller.selectedItemIndex.value == -1) ...[
                  // Show ALL items
                  ...items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return _buildObservationItemCard(
                        context, item, index + 1, items.length, controller);
                  }),
                ] else ...[
                  // Show selected item
                  if (controller.selectedItemIndex.value >= 0 &&
                      controller.selectedItemIndex.value < items.length)
                    _buildObservationItemCard(
                      context,
                      items[controller.selectedItemIndex.value],
                      controller.selectedItemIndex.value + 1,
                      items.length,
                      controller,
                    ),
                ],

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFilterTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstant.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? ColorConstant.primary : const Color(0xFFE2E8F0),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: ColorConstant.primary.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  // ── Observation Item Card ───────────────────────────────────────────────
  Widget _buildObservationItemCard(
    BuildContext context,
    ObservationItemModel item,
    int itemNumber,
    int totalItems,
    ObservationItemDetailController controller,
  ) {
    final statusLower = item.status.toLowerCase().replaceAll(' ', '_');
    final isInProgress = statusLower == 'in_progress' ||
        statusLower == 'inprogress' ||
        statusLower == 'rejected' ||
        statusLower == 'rework' ||
        statusLower == 'resubmit';
    final isPendingOrOpen = statusLower == 'pending' ||
        statusLower == 'open' ||
        statusLower == 'assigned';
    final isResolvedForReview = statusLower.contains('resolved') ||
        statusLower.contains('review') ||
        statusLower.contains('submitted') ||
        statusLower.contains('maker_completed');

    final statusColor =
        Color(int.parse(controller.getStatusColor(item.status)));

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Item Card Header ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: const Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: ColorConstant.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.label_important_outline,
                          size: 15, color: ColorConstant.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Item #$itemNumber',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: ColorConstant.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (item.gapTypeName != null)
                  Expanded(
                    child: Text(
                      item.gapTypeName!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    item.status.capitalize ?? item.status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Item Details Content ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gap Type & Actor Row
                if (item.gapTypeName != null)
                  _tagRow('Gap Type', item.gapTypeName!, Colors.deepOrange),

                // Observation Remark
                if (item.observationRemark != null &&
                    item.observationRemark!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Observation Remark',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            item.observationRemark!,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF1E293B),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Action Taken
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Action Taken',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item.actionTaken != null &&
                                  item.actionTaken!.isNotEmpty
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: item.actionTaken != null &&
                                    item.actionTaken!.isNotEmpty
                                ? const Color(0xFFA7F3D0)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          item.actionTaken != null &&
                                  item.actionTaken!.isNotEmpty
                              ? item.actionTaken!
                              : 'Not yet taken',
                          style: TextStyle(
                            fontSize: 13,
                            color: item.actionTaken != null &&
                                    item.actionTaken!.isNotEmpty
                                ? const Color(0xFF065F46)
                                : Colors.grey[500],
                            fontStyle: item.actionTaken != null &&
                                    item.actionTaken!.isNotEmpty
                                ? FontStyle.normal
                                : FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Meta Info
                _detailRow(
                    'Current Actor',
                    item.currentActorName != null
                        ? '${item.currentActorName} (${item.currentActorRoleName ?? '-'})'
                        : 'N/A'),
                _detailRow(
                    'Created At', controller.formatDateTime(item.createdAt)),
                _detailRow(
                    'Last Updated', controller.formatDateTime(item.updatedAt)),

                // ── Photos & Attachments Grid ──────────────────────────────
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.photo_library_outlined,
                        size: 16, color: Color(0xFF1E293B)),
                    const SizedBox(width: 6),
                    Text(
                      'Photos & Attachments (${item.attachments.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (item.attachments.isNotEmpty) ...[
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.15,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: item.attachments.length,
                    itemBuilder: (context, attIdx) {
                      final att = item.attachments[attIdx];
                      return _attachmentGridItem(context, att, controller);
                    },
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Center(
                      child: Text(
                        'No photos or attachments uploaded for this item.',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic),
                      ),
                    ),
                  ),
                ],

                // ── Assignments ───────────────────────────────────────────
                if (item.assignments.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.people_outline,
                          size: 16, color: Color(0xFF1E293B)),
                      const SizedBox(width: 6),
                      Text(
                        'Assignments (${item.assignments.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: item.assignments
                        .map((a) => _assignmentTile(a, controller))
                        .toList(),
                  ),
                ],

                // ── Action Logs ───────────────────────────────────────────
                if (item.actionLogs.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.history,
                          size: 16, color: Color(0xFF1E293B)),
                      const SizedBox(width: 6),
                      Text(
                        'Action Logs (${item.actionLogs.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: item.actionLogs
                        .map((log) => _actionLogTile(log, controller))
                        .toList(),
                  ),
                ],

                // ── Status History ────────────────────────────────────────
                if (item.statusHistory.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.timeline,
                          size: 16, color: Color(0xFF1E293B)),
                      const SizedBox(width: 6),
                      Text(
                        'Status History (${item.statusHistory.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: item.statusHistory
                        .map((sh) => _statusHistoryTile(sh, controller))
                        .toList(),
                  ),
                ],

                // ── Take Action Box (per item) ────────────────────────────
                Obx(() {
                  // Maker Action Box
                  if (controller.isMaker.value &&
                      (isPendingOrOpen || isInProgress)) {
                    return Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isInProgress
                              ? const Color(0xFF86EFAC)
                              : const Color(0xFFFDE68A),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isInProgress
                                    ? Icons.check_circle_outline
                                    : Icons.play_circle_outline,
                                size: 18,
                                color: isInProgress
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isInProgress
                                    ? 'Resolve Item #$itemNumber'
                                    : 'Start Work on Item #$itemNumber',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isInProgress
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFFD97706),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (isPendingOrOpen) ...[
                            // Remarks before starting
                            TextField(
                              controller: controller.remarkController,
                              maxLines: 2,
                              decoration: InputDecoration(
                                hintText: 'Optional remarks before starting...',
                                hintStyle: TextStyle(
                                    fontSize: 12.5, color: Colors.grey[400]),
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: controller.isSubmitting.value
                                    ? null
                                    : () => controller.startWork(
                                        targetItemId: item.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD97706),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: controller.isSubmitting.value
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Start Work on Item #$itemNumber',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ] else if (isInProgress) ...[
                            // Describe fix
                            const Text(
                              'Action Taken *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: controller.actionTakenController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                hintText:
                                    'Describe the fix for Item #$itemNumber...',
                                hintStyle: TextStyle(
                                    fontSize: 12.5, color: Colors.grey[400]),
                                contentPadding: const EdgeInsets.all(10),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide:
                                      BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Action Plan Photos',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ...controller.actionFiles
                                    .asMap()
                                    .entries
                                    .map((e) => Stack(
                                          children: [
                                            GestureDetector(
                                              onTap: () async {
                                                final markedFile =
                                                    await Get.to<File?>(
                                                  () => MarkImageScreen(
                                                      imageFile: e.value),
                                                );
                                                if (markedFile != null) {
                                                  controller
                                                          .actionFiles[e.key] =
                                                      markedFile;
                                                }
                                              },
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.file(
                                                  e.value,
                                                  width: 60,
                                                  height: 60,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: -2,
                                              right: -2,
                                              child: GestureDetector(
                                                onTap: () => controller
                                                    .removeActionFile(e.key),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(2),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.close,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        )),
                                GestureDetector(
                                  onTap: () => _showImageSourceDialog(
                                      context, controller),
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: Colors.grey.shade300),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo_outlined,
                                          size: 18,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Add",
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: controller.isSubmitting.value
                                    ? null
                                    : () => controller.resolveObservation(
                                        targetItemId: item.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                child: controller.isSubmitting.value
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'Resolve Item #$itemNumber',
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  // Checker Action Box
                  if (controller.isChecker.value && isResolvedForReview) {
                    return Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF93C5FD),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.rate_review_outlined,
                                  size: 18, color: Color(0xFF1D4ED8)),
                              const SizedBox(width: 6),
                              Text(
                                'Review Item #$itemNumber',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Remarks
                          const Text(
                            'Review Remarks',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: controller.reviewRemarkController,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'Add any review remarks...',
                              hintStyle: TextStyle(
                                fontSize: 12.5,
                                color: Colors.grey[400],
                              ),
                              contentPadding: const EdgeInsets.all(10),
                              filled: true,
                              fillColor: Colors.white,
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
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Compliance Photos
                          const Text(
                            'Compliance Photos (Optional)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              InkWell(
                                onTap: () => controller
                                    .pickCompliancePhoto(ImageSource.gallery),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF7ED),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: const Color(0xFFFED7AA)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.cloud_upload_outlined,
                                        size: 15,
                                        color: Color(0xFFC2410C),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Gallery',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFC2410C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => controller
                                    .pickCompliancePhoto(ImageSource.camera),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEA580C),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.photo_camera_outlined,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Camera',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Thumbnails
                          if (controller.complianceFiles.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: controller.complianceFiles
                                    .asMap()
                                    .entries
                                    .map((e) => Stack(
                                          children: [
                                            GestureDetector(
                                              onTap: () async {
                                                final markedFile =
                                                    await Get.to<File?>(
                                                  () => MarkImageScreen(
                                                      imageFile: e.value),
                                                );
                                                if (markedFile != null) {
                                                  controller.complianceFiles[
                                                      e.key] = markedFile;
                                                }
                                              },
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.file(
                                                  e.value,
                                                  width: 56,
                                                  height: 56,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: -2,
                                              right: -2,
                                              child: GestureDetector(
                                                onTap: () => controller
                                                    .removeComplianceFile(
                                                        e.key),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(2),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const Icon(
                                                    Icons.close,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ))
                                    .toList(),
                              ),
                            ),

                          const SizedBox(height: 14),

                          // Buttons Row
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: controller.isSubmitting.value
                                        ? null
                                        : () => controller.reviewObservation(
                                            isApproved: true,
                                            targetItemId: item.id),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2E7D4E),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: controller.isApproving.value
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            'Approve & Close',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: ElevatedButton(
                                    onPressed: controller.isSubmitting.value
                                        ? null
                                        : () => controller.reviewObservation(
                                            isApproved: false,
                                            targetItemId: item.id),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFC0392B),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: controller.isRejecting.value
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Text(
                                            'Reject (Rework)',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Attachment Grid Item ──────────────────────────────────────────────
  Widget _attachmentGridItem(BuildContext context, ObservationAttachment att,
      ObservationItemDetailController controller) {
    final fileName = att.file.split('/').last;
    final lowerFile = att.file.toLowerCase();
    final isImage = lowerFile.endsWith('.png') ||
        lowerFile.endsWith('.jpg') ||
        lowerFile.endsWith('.jpeg') ||
        lowerFile.endsWith('.gif') ||
        lowerFile.endsWith('.webp') ||
        att.type.toLowerCase().contains('image') ||
        att.type.toLowerCase().contains('photo') ||
        att.type.toLowerCase().contains('observation') ||
        att.type.toLowerCase().contains('action') ||
        att.type.toLowerCase().contains('compliance') ||
        att.file.contains('media') ||
        att.file.contains('upload');

    final typeColor = att.type.toLowerCase().contains('compliance')
        ? const Color(0xFF16A34A)
        : att.type.toLowerCase().contains('action')
            ? const Color(0xFF2563EB)
            : const Color(0xFFD97706);

    return InkWell(
      onTap: () {
        if (isImage) {
          _viewImage(context, att.file);
        } else {
          _openAttachment(att.file);
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            isImage
                ? CachedNetworkImage(
                    imageUrl: _getCompleteUrl(att.file),
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.grey,
                        size: 28,
                      ),
                    ),
                  )
                : const Center(
                    child: Icon(Icons.insert_drive_file_outlined,
                        color: Colors.blue, size: 36),
                  ),

            // Top Type Badge
            Positioned(
              top: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  att.type.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            // Bottom Gradient Overlay with metadata
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fileName,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (att.uploadedByName != null &&
                        att.uploadedByName!.isNotEmpty)
                      Text(
                        'By ${att.uploadedByName}',
                        style: const TextStyle(
                          fontSize: 8.5,
                          color: Colors.white70,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),

            // Fullscreen Zoom Icon Overlay
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fullscreen,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section card wrapper ───────────────────────────────────────────────
  Widget _sectionCard({
    required IconData icon,
    required String title,
    Widget? badge,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.07),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: ColorConstant.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: TText(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ColorConstant.primary,
                    ),
                  ),
                ),
                if (badge != null) badge,
              ],
            ),
          ),
          // Section body
          Padding(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        ],
      ),
    );
  }

  // ── Key-value detail row ───────────────────────────────────────────────
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: TText(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TText(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Coloured tag row ──────────────────────────────────────────────────
  Widget _tagRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: TText(
              label,
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: TText(
              value,
              style: TextStyle(
                  fontSize: 11, color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  String _getCompleteUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) return '';
    String url = rawUrl.trim();

    // If it already has https://konstruct.world/checklists/
    if (url.startsWith('https://konstruct.world/checklists/') ||
        url.startsWith('http://konstruct.world/checklists/')) {
      return url.replaceFirst('http://', 'https://');
    }

    // If it starts with https://konstruct.world/media/ -> rewrite to https://konstruct.world/checklists/media/
    if (url.startsWith('https://konstruct.world/media/') ||
        url.startsWith('http://konstruct.world/media/')) {
      return url.replaceFirst('http://', 'https://').replaceFirst(
          'konstruct.world/media/', 'konstruct.world/checklists/media/');
    }

    // If it's an external full URL
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }

    // Clean relative path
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
                minScale: 0.5,
                maxScale: 4.0,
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

  void _openAttachment(String fileUrl) async {
    final String fullUrl = _getCompleteUrl(fileUrl);
    final Uri url = Uri.parse(fullUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Cannot open attachment',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ── Assignment tile ───────────────────────────────────────────────────
  Widget _assignmentTile(
      ObservationAssignment a, ObservationItemDetailController controller) {
    Color statusColor;
    String statusLabel;

    if (a.isActive) {
      statusColor = Colors.green;
      statusLabel = 'Active';
    } else if (a.isSkipped) {
      statusColor = Colors.orange;
      statusLabel = 'Skipped';
    } else {
      statusColor = Colors.grey;
      statusLabel = 'Inactive';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: ColorConstant.primary.withValues(alpha: 0.15),
            child: TText(
              (a.userName ?? '?').isNotEmpty
                  ? (a.userName!)[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                  color: ColorConstant.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TText(
                  a.userName ?? 'N/A',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                TText(
                  '${a.roleName ?? '-'} · Assigned by ${a.assignedByName ?? 'N/A'}',
                  style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
                ),
                if (a.assignedAt != null) ...[
                  const SizedBox(height: 2),
                  TText(
                    controller.formatDateTime(a.assignedAt),
                    style: TextStyle(fontSize: 9.5, color: Colors.grey[400]),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withValues(alpha: 0.4)),
            ),
            child: TText(
              statusLabel,
              style: TextStyle(
                  fontSize: 9.5,
                  color: statusColor,
                  fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action log tile ───────────────────────────────────────────────────
  Widget _actionLogTile(
      ObservationActionLog log, ObservationItemDetailController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: ColorConstant.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _actionIcon(log.action),
              size: 13,
              color: ColorConstant.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TText(
                        log.action.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: ColorConstant.primary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      TText(
                        controller.formatDateTime(log.createdAt),
                        style:
                            TextStyle(fontSize: 9.5, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                  if (log.remark != null && log.remark!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    TText(
                      log.remark!,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black87),
                    ),
                  ],
                  const SizedBox(height: 4),
                  TText(
                    '${log.performedByName ?? 'N/A'} (${log.performedByRoleName ?? '-'})',
                    style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Status history tile ───────────────────────────────────────────────
  Widget _statusHistoryTile(
      ObservationStatusHistory sh, ObservationItemDetailController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.swap_horiz, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (sh.fromStatus != null && sh.fromStatus!.isNotEmpty) ...[
                      _statusPill(sh.fromStatus!),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.arrow_forward,
                            size: 11, color: Colors.grey),
                      ),
                    ],
                    _statusPill(sh.toStatus ?? ''),
                  ],
                ),
                const SizedBox(height: 4),
                TText(
                  '${sh.changedByName ?? 'N/A'} (${sh.changedByRoleName ?? '-'})',
                  style: TextStyle(fontSize: 10.5, color: Colors.grey[500]),
                ),
                if (sh.remark != null && sh.remark!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  TText(
                    sh.remark!,
                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                ],
              ],
            ),
          ),
          TText(
            controller.formatDate(sh.createdAt),
            style: TextStyle(fontSize: 9.5, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blueGrey.withValues(alpha: 0.3)),
      ),
      child: TText(
        status.isEmpty ? 'N/A' : status.capitalize ?? status,
        style: const TextStyle(
            fontSize: 9.5, fontWeight: FontWeight.w600, color: Colors.blueGrey),
      ),
    );
  }

  IconData _actionIcon(String action) {
    switch (action.toLowerCase()) {
      case 'created':
        return Icons.add_circle_outline;
      case 'assigned':
        return Icons.person_add_outlined;
      case 'forwarded':
        return Icons.forward_outlined;
      case 'completed':
      case 'resolved':
        return Icons.check_circle_outline;
      case 'rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  void _showImageSourceDialog(
      BuildContext context, ObservationItemDetailController controller) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined,
                  color: ColorConstant.primary),
              title: const TText('Take Photo (Camera)'),
              onTap: () {
                Navigator.pop(context);
                controller.pickActionPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined,
                  color: ColorConstant.primary),
              title: const TText('Choose from Gallery (Multiple)'),
              onTap: () {
                Navigator.pop(context);
                controller.pickActionPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
